#import "theme.typ": *
#import "format.typ": *
#import "ledger.typ": *
#import "report.typ": grid-table
#import "slides.typ": data-table, plain-lines
#import "chart.typ": bridge-chart

#let _month-rates(cur, base) = cur.zip(base).map(((c, b)) => if b == none or b == 0 or c == none { NA } else { num(c / b * 100, digits: 1) })

#let _totals(by, nodes, n) = range(n).map(i => nodes.map(c => by.at(c.key, default: ()).at(i, default: 0)).sum(default: 0))

#let monthly-rate-table(accounts, history, counts: ()) = {
  let months = history.labels
  let n = months.len()
  let last = history.last-year
  let nodes = accounts.expense.filter(c => c.key in history.expense-by)
  let expense = _totals(history.expense-by, nodes, n)
  let last-expense = _totals(last.expense-by, nodes, n)
  let blank(label) = (table.cell(colspan: n + 1, fill: HEADER-FILL, align(left, text(size: 10pt, strong(label)))),)
  let line(label, values) = (align(left, text(size: 10pt, label)), ..values.map(v => align(right, text(size: 10pt, v))))
  let cells = (table.cell(fill: HEADER-FILL, text(size: 10pt, strong("項目"))), ..months.map(m => table.cell(fill: HEADER-FILL, align(center, text(size: 10pt, strong(m))))))
  cells += blank("収支（前年同月比 ％）")
  cells += line("収入", _month-rates(history.income, last.income))
  cells += line("支出", _month-rates(expense, last-expense))
  for c in nodes { cells += line("　" + short-label(c), _month-rates(history.expense-by.at(c.key), last.expense-by.at(c.key))) }
  cells += blank("貯蓄率（％）")
  cells += line("当年", history.income.zip(expense).map(((i, e)) => rate(share(i - e, i))))
  cells += line("前年", last.income.zip(last-expense).map(((i, e)) => rate(share(i - e, i))))
  for c in counts {
    let unit-price(amounts, times) = amounts.zip(times).map(((a, t)) => if t == 0 { none } else { a / t })
    cells += blank(c.label + "の内訳（前年同月比 ％）")
    cells += line("金額", _month-rates(c.amount, c.amount-last-year))
    cells += line("回数", _month-rates(c.count, c.count-last-year))
    cells += line("1" + c.unit + "当たり単価", _month-rates(unit-price(c.amount, c.count), unit-price(c.amount-last-year, c.count-last-year)))
    cells += line("（参考）回数（" + c.unit + "）", c.count.map(v => str(v)))
  }
  table(columns: (52mm, ..months.map(_ => 1fr)), stroke: 0.5pt + RULE, inset: (x: 2.5pt, y: 4.6pt), ..cells)
}

#let fixed-cost-kind(item) = {
  if item.year-start == 0 and item.current > 0 { "新規" } else if item.current == 0 and item.year-start > 0 { "解約" } else if item.current > item.year-start { "値上げ" } else if item.current < item.year-start { "値下げ" } else { "据置" }
}

#let fixed-cost-summary(items) = {
  let kinds = ("新規", "解約", "値上げ", "値下げ")
  let delta(kind) = items.filter(i => fixed-cost-kind(i) == kind).map(i => i.current - i.year-start).sum(default: 0)
  let start = items.map(i => i.year-start).sum(default: 0)
  let end = items.map(i => i.current).sum(default: 0)
  (
    start: start,
    end: end,
    annual-change: (end - start) * 12,
    count-start: items.filter(i => i.year-start > 0).len(),
    count-end: items.filter(i => i.current > 0).len(),
    bridge: (("年初の月額", start, "start"), ..kinds.map(k => (k, delta(k), "delta")), ("当月の月額", end, "end")),
  )
}

#let fixed-cost-panel(items, limit: 10) = {
  let s = fixed-cost-summary(items)
  place(dx: 15.24mm, dy: 45mm, bridge-chart(140mm, 100mm, s.bridge, div: 1000, y-label: "千円／月", cat-size: 9pt, invert: true))
  let rows = items.sorted(key: i => (if fixed-cost-kind(i) == "据置" { 1 } else { 0 }, -calc.max(i.current, i.year-start)))
  let shown = rows.slice(0, calc.min(limit, rows.len()))
  let rest = rows.slice(shown.len())
  let row(i) = (i.name, yen(i.year-start), yen(i.current), signed(i.current - i.year-start), fixed-cost-kind(i))
  let body = shown.map(row)
  if rest.len() > 0 {
    let a = rest.map(i => i.year-start).sum()
    let b = rest.map(i => i.current).sum()
    body.push(("その他" + str(rest.len()) + "件", yen(a), yen(b), signed(b - a), NA))
  }
  data-table(165mm, 45mm, (62mm, 26mm, 26mm, 24mm, 20mm), (("契約（月額・円）", "年初", "当月", "増減", "区分"), ..body, ("合計", yen(s.start), yen(s.end), signed(s.end - s.start), NA)), font: 10pt)
  plain-lines(15.24mm, 157mm, 308mm, (
    "・契約件数は" + str(s.count-start) + "件から" + str(s.count-end) + "件。月額は" + yen(s.start) + "円から" + yen(s.end) + "円となり、年間換算で" + signed(s.annual-change) + "円。",
  ), size: 12.5pt)
}

#let sensitivity-rows(accounts, items, ytd, months, bs) = items.map(item => {
  let within(nodes) = walk(nodes).map(e => e.node).filter(n => n.key == item.account)
  let income = within(accounts.income)
  let expense = within(accounts.expense)
  let asset = within(accounts.assets)
  if income.len() + expense.len() > 0 {
    let node = (income + expense).first()
    let base = amount(ytd, node)
    let annual = if base == none { none } else { base * 12 / months }
    let effect = if annual == none { none } else { calc.round(annual * item.rate) * if income.len() > 0 { 1 } else { -1 } }
    (item.label, signed-pct(item.rate, digits: 0), yen(if annual == none { none } else { int(calc.round(annual)) }), signed(effect), NA)
  } else {
    let node = asset.first()
    let base = amount(bs, node)
    let effect = if base == none { none } else { calc.round(base * item.rate) }
    (item.label, signed-pct(item.rate, digits: 0), yen(base), NA, signed(effect))
  }
})

#let sensitivity-panel(accounts, assumptions, items, ytd, months, bs) = {
  data-table(15.24mm, 49.5mm, (46mm, 56mm), (("予想の前提", "想定"), ..assumptions.map(a => (a.label, a.value))), font: 11pt)
  data-table(128mm, 49.5mm, (66mm, 20mm, 38mm, 35mm, 35mm), (("変化の内容", "変化率", "基準額（円）", "剰余への影響", "純資産への影響"), ..sensitivity-rows(accounts, items, ytd, months, bs)), font: 11pt)
}

#let ratio-tree(accounts, cur, base, actions: (:)) = {
  let income = income-of(accounts, cur)
  let last-income = income-of(accounts, base)
  let living = by-role(accounts, "living-cost")
  let nodes = accounts.expense.filter(n => amount(cur, n) != none)
  let leaves-of = living.at("children", default: ()).filter(n => amount(cur, n) != none)
  let box-of(x, y, w, h, label, now, before, strong-box: false) = {
    let delta = if now == none or before == none { NA } else { num((now - before) * 100, digits: 1, sign: true) + "pt" }
    place(dx: x, dy: y, rect(width: w, height: h, radius: 1.2mm, fill: if strong-box { INK } else { SURFACE }))
    place(dx: x + 2.5mm, dy: y + 1.6mm, text(size: 9.5pt, fill: if strong-box { PAPER } else { MUTED }, label))
    place(dx: x + 2.5mm, dy: y + h - 7mm, text(size: 13pt, weight: "bold", fill: if strong-box { PAPER } else { INK }, pct(now)))
    place(dx: x, dy: y + h - 6.3mm, box(width: w - 2.5mm, align(right, text(size: 9pt, fill: if strong-box { PAPER } else { MUTED }, delta))))
  }
  let link(x1, y1, x2, y2) = {
    let mid = (x1 + x2) / 2
    for (a, b) in (((x1, y1), (mid, y1)), ((mid, y1), (mid, y2)), ((mid, y2), (x2, y2))) {
      place(dx: 0mm, dy: 0mm, line(start: a, end: b, stroke: 0.7pt + CHART-AXIS))
    }
  }
  let top = 48mm
  let total = 124mm
  let h = 14mm
  let slot(n) = total / calc.max(n, 1)
  let mid(i, n) = top + slot(n) * i + slot(n) / 2
  let living-index = nodes.position(n => n.key == living.key)
  let root-y = top + total / 2
  box-of(15.24mm, root-y - 10mm, 46mm, 20mm, "貯蓄率（剰余÷収入）", share(surplus-of(accounts, cur), income), share(surplus-of(accounts, base), last-income), strong-box: true)
  for (i, n) in nodes.enumerate() {
    let y = mid(i, nodes.len())
    link(61.24mm, root-y, 76mm, y)
    box-of(76mm, y - h / 2, 50mm, h, short-label(n) + "の収入比", share(amount(cur, n), income), share(amount(base, n), last-income))
    if n.key in actions and (living-index != i or leaves-of.len() == 0) {
      place(dx: 76mm, dy: y + h / 2 + 1.4mm, box(width: 60mm, text(size: 9.5pt, fill: MUTED, actions.at(n.key))))
    }
  }
  if living-index != none and leaves-of.len() > 0 {
    let from = mid(living-index, nodes.len())
    let leaf-h = calc.min(13mm, slot(leaves-of.len()) - 2mm)
    for (i, n) in leaves-of.enumerate() {
      let y = mid(i, leaves-of.len())
      link(126mm, from, 148mm, y)
      box-of(148mm, y - leaf-h / 2, 50mm, leaf-h, short-label(n), share(amount(cur, n), income), share(amount(base, n), last-income))
      if n.key in actions { place(dx: 205mm, dy: y - 3mm, box(width: 118mm, text(size: 11pt, fill: INK, actions.at(n.key)))) }
    }
  }
}

#let revision-table(previous, revised, last) = {
  let figures(f) = (f.income, f.expense, f.income - f.expense, share(f.income - f.expense, f.income))
  let money(label, v) = (label, yen(v.at(0)), yen(v.at(1)), yen(v.at(2)), pct(v.at(3)))
  let a = figures(previous)
  let b = figures(revised)
  grid-table((46mm, 31mm, 31mm, 31mm, 31mm), ("", "収入", "支出", "剰余", "貯蓄率"),
    money("前回発表予想（A）", a),
    money("今回修正予想（B）", b),
    ("増減額（B−A）", ..range(3).map(i => signed(b.at(i) - a.at(i))), NA),
    ("増減率（％）", ..range(3).map(i => rate(growth(b.at(i), a.at(i)))), NA),
    money("（参考）前期実績", figures(last)),
  )
}

#let acquisition-impact(acquisition, cash, monthly-living) = {
  let from-cash = acquisition.funding.filter(f => f.at("from-cash", default: false)).map(f => f.amount).sum(default: 0)
  let annual = acquisition.cost / acquisition.useful-years + acquisition.at("running-change", default: 0)
  (
    from-cash: from-cash,
    cash-after: cash - from-cash,
    liquidity-before: share(cash, monthly-living),
    liquidity-after: share(cash - from-cash, monthly-living),
    annual-cost: int(calc.round(annual)),
    monthly-cost: int(calc.round(annual / 12)),
  )
}
