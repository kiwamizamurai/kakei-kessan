#import "theme.typ": *
#import "format.typ": *
#import "ledger.typ": *
#import "period.typ": *

#let report(footer: none, margin: (x: 20mm, top: 18mm, bottom: 16mm), justify: false, body) = {
  set page(paper: "a4", margin: margin, footer: align(center, text(size: 8pt, footer)))
  set text(font: SERIF, size: 10.5pt, lang: "ja")
  set par(leading: 1.0em, spacing: 0.65em, justify: justify)
  body
}

#let h1(body) = text(size: 13pt, weight: "bold", body)
#let h2(body) = text(size: 12pt, weight: "bold", body)
#let h3(body) = text(size: 11pt, weight: "bold", body)

#let grid-table(columns, header, ..rows, size: 9.5pt, numeric: true, aligns: auto) = {
  let cells = header.map(h => table.cell(fill: HEADER-FILL, text(size: size, align(center, strong(h)))))
  for row in rows.pos() {
    for (j, v) in row.enumerate() {
      let a = if aligns != auto { aligns.at(j) } else if j == 0 or not numeric { left } else { right }
      cells.push(text(size: size, align(a, cell(v))))
    }
  }
  set par(justify: false)
  table(columns: columns, stroke: 0.5pt + RULE, inset: (x: 4pt, y: 2.5pt), ..cells)
}

#let _row(label, values, stroke: none, bold: false) = {
  let style(x) = if bold { strong(x) } else { x }
  let cells = (align(left, style(label)),) + values.map(v => align(right, style(cell(v))))
  if stroke == none { cells } else { cells.map(c => table.cell(stroke: stroke, c)) }
}

#let line-item(label, ..values) = _row(label, values.pos())
#let section-row(label, ..values) = _row(label, values.pos(), bold: true)
#let subtotal-row(label, ..values) = _row(label, values.pos(), bold: true, stroke: (top: 0.5pt))
#let total-row(label, ..values) = _row(label, values.pos(), bold: true, stroke: (top: 0.5pt, bottom: 1.4pt))

#let statement(columns: (86mm, 42mm, 42mm), ..rows) = text(size: 9.5pt, table(
  columns: columns, stroke: none, inset: (x: 3pt, y: 2pt),
  ..rows.pos().flatten(),
))

#let indent(depth) = "　" * depth

#let _present(columns, node) = columns.any(v => amount(v, node) != none)

#let account-lines(nodes, columns, base: 1, max-depth: none) = {
  walk(nodes, max-depth: max-depth)
    .filter(e => _present(columns, e.node))
    .map(e => line-item(indent(base + e.depth) + e.node.label, ..columns.map(v => amount(v, e.node))))
}

#let grouped-lines(nodes, columns) = {
  let rows = ()
  for n in nodes.filter(n => _present(columns, n)) {
    if "children" in n {
      rows.push(section-row(n.label, ..columns.map(_ => "")))
      for c in n.children.filter(c => _present(columns, c)) { rows.push(line-item(indent(1) + c.label, ..columns.map(v => amount(v, c)))) }
      rows.push(subtotal-row(indent(1) + n.label + "合計", ..columns.map(v => amount(v, n))))
    } else {
      rows.push(line-item(indent(1) + n.label, ..columns.map(v => amount(v, n))))
    }
  }
  rows
}

#let cash-flow-rows(accounts, cols, surpluses) = {
  let rows = ()
  for (i, group) in accounts.cash-flow.enumerate() {
    rows.push(section-row(group.label, ..cols.map(_ => "")))
    if i == 0 { rows.push(line-item(indent(1) + "剰余", ..surpluses)) }
    for c in group.children.filter(c => _present(cols, c)) {
      rows.push(line-item(indent(1) + c.label, ..cols.map(v => amount(v, c))))
    }
    rows.push(subtotal-row(indent(1) + group.label, ..cols.zip(surpluses).map(((v, s)) => cash-flow-group(accounts, v, i, s))))
  }
  rows
}

#let segment-figures(accounts, segment, values, column) = {
  let segments = leaves(accounts.income)
  let costs = segment.cost.at(column)
  let inc = segments.map(s => amount(values, s))
  let cost = segments.map(s => costs.at(s.key, default: none))
  let profit = inc.zip(cost).map(((i, c)) => if i == none { none } else { i - if c == none { 0 } else { c } })
  let profit-total = profit.filter(p => p != none).sum(default: 0)
  (
    segments: segments,
    income: inc,
    cost: cost,
    profit: profit,
    cost-total: cost.filter(c => c != none).sum(default: 0),
    profit-total: profit-total,
    adjust: surplus-of(accounts, values) - profit-total,
    allocated: accounts.expense.filter(n => n.key in segment.allocated),
    common: accounts.expense.filter(n => n.key not in segment.allocated and amount(values, n) != none),
  )
}

#let segment-table(accounts, values, f) = grid-table((34mm, ..range(f.segments.len() + 2).map(_ => 1fr)), size: 9pt,
  ("", ..f.segments.map(short-label), "計", "調整額"),
  ("収入", ..f.income, income-of(accounts, values), NA),
  ("直接費", ..f.cost.map(c => if c == none { NA } else { -c }), -f.cost-total, NA),
  ("セグメント剰余", ..f.profit, f.profit-total, f.adjust),
)

#let comprehensive-rows(accounts, pl-cols, oci-cols) = (
  line-item("剰余", ..pl-cols.map(v => surplus-of(accounts, v))),
  section-row("その他の包括収支", ..pl-cols.map(_ => "")),
  ..oci-nodes(accounts)
    .filter(n => oci-cols.any(o => o.at(n.key, default: none) != none))
    .map(n => line-item(indent(1) + n.oci, ..oci-cols.map(o => o.at(n.key, default: none)))),
  subtotal-row(indent(1) + "その他の包括収支合計", ..oci-cols.map(o => oci-of(accounts, o))),
  total-row("包括収支", ..pl-cols.zip(oci-cols).map(((v, o)) => surplus-of(accounts, v) + oci-of(accounts, o))),
)
