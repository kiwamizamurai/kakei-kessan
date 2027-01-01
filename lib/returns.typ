#import "theme.typ": *
#import "format.typ": *
#import "ledger.typ": *
#import "report.typ": grid-table
#import "chart.typ": return-chart
#import "slides.typ": data-table

#let return-series(node, by) = node.children.enumerate().map(((i, c)) => (
  name: short-label(c),
  color: (SERIES.at(0), SERIES.at(2), SERIES.at(3), SERIES.at(4)).at(calc.rem(i, 4)),
  values: by.at(c.key),
))

#let fill-returns(node, by) = {
  if node == none or "children" not in node or by == none { return none }
  let n = calc.max(0, ..node.children.map(c => by.at(c.key, default: ()).len()))
  if n == 0 { return none }
  let filled = (:)
  for c in node.children {
    filled.insert(c.key, range(n).map(i => by.at(c.key, default: ()).at(i, default: 0)))
  }
  filled
}

#let return-totals(node, by) = range(by.at(node.children.first().key).len()).map(i => node.children.map(c => by.at(c.key).at(i)).sum())

#let return-ratios(node, by, surplus) = return-totals(node, by).zip(surplus).map(((r, s)) => if r + s <= 0 { none } else { r / (r + s) })

#let policy-rows(policy, payout, liquidity) = {
  let judge(ok) = if ok { "充足" } else { "未充足" }
  let payout-ok = payout != none and payout >= policy.payout-floor
  let liquidity-ok = liquidity != none and liquidity >= policy.liquidity-floor
  (
    ("還元性向", pct(policy.payout-floor, digits: 0) + "以上", pct(payout), judge(payout-ok)),
    ("流動性（特別配当の実施条件）", num(policy.liquidity-floor, trim: true) + "ヶ月以上", if liquidity == none { NA } else { num(liquidity, digits: 1) + "ヶ月" }, judge(liquidity-ok)),
  )
}

#let return-table(accounts, columns, headers, equities: none, widths: auto, size: 9.5pt) = {
  let node = find-role(accounts, "family-return")
  let row(label, f) = (label, ..columns.map(f))
  let rows = node.children.map(c => row(c.label, v => amount(v, c)))
  rows.push(row(node.label + " 合計", v => amount(v, node)))
  rows.push(row("還元前剰余（剰余＋還元）", v => pre-return-surplus(accounts, v)))
  rows.push(row("還元性向", v => pct(payout-of(accounts, v))))
  if equities != none {
    rows.push(("純資産配当率（DOE）", ..columns.zip(equities).map(((v, e)) => if e == none or e <= 0 { NA } else { pct(share(amount(v, node), e)) })))
  }
  let cols = if widths == auto { (62mm, ..columns.map(_ => 1fr)) } else { widths }
  grid-table(cols, ("区分", ..headers), size: size, ..rows)
}

#let return-panel(node, cats, by, surplus, policy, payout, liquidity, faded: (), cat-size: 10pt, ratio-labels: true) = {
  place(dx: 15.24mm, dy: 42mm, return-chart(196mm, 100mm, cats, return-series(node, by), return-ratios(node, by, surplus), faded: faded, cat-size: cat-size, ratio-labels: ratio-labels, y-label: node.label + "（万円）"))
  data-table(216mm, 49.53mm, (48mm, 22mm, 20mm, 18mm), (("還元方針", "基準", "実績", "判定"), ..policy-rows(policy, payout, liquidity)), font: 10pt)
}

#let benefit-name(node) = node.label.replace("還元", "優待")

#let _benefit-rows(items) = (
  ..items.map(b => (b.name, yen(b.donation), yen(b.value), b.arrival)),
  ("合計", yen(items.map(b => b.donation).sum()), yen(items.map(b => b.value).sum()), NA),
)

#let benefit-table(items, size: 9.5pt) = grid-table((62mm, 30mm, 30mm, 40mm), ("返礼品", "寄附額", "返礼品の目安額", "届く時期"), size: size, .._benefit-rows(items))

#let benefit-panel(items) = data-table(15.24mm, 49.53mm, (110mm, 50mm, 50mm, 60mm), (("返礼品（ふるさと納税）", "寄附額（円）", "返礼品の目安額（円）", "届く時期"), .._benefit-rows(items)), font: 12pt)

