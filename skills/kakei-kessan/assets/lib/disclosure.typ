#import "theme.typ": *
#import "format.typ": *
#import "ledger.typ": *
#import "report.typ": grid-table
#import "slides.typ": data-table, plain-lines, bullets
#import "chart.typ": bridge-chart

#let _month-rates(cur, base) = cur.zip(base).map(((c, b)) => if b == none or b == 0 or c == none { NA } else { num(c / b * 100, digits: 1) })

#let _totals(by, nodes, n) = range(n).map(i => nodes.map(c => by.at(c.key, default: ()).at(i, default: 0)).sum(default: 0))

#let _sum(values) = values.filter(v => v != none).sum(default: 0)

#let _ratio(cur, base) = if base == none or base == 0 or cur == none { NA } else { num(cur / base * 100, digits: 1) }

#let _thousand(v) = if v == none { NA } else { yen(calc.round(v / 1000)) }

#let _unit-price(amount, count) = if count == 0 { none } else { amount / count }

#let _volume-price(c, i) = {
  let now-price = _unit-price(c.amount.at(i), c.count.at(i))
  let past-price = _unit-price(c.amount-last-year.at(i), c.count-last-year.at(i))
  if now-price == none or past-price == none { return (none, none) }
  let volume = calc.round((c.count.at(i) - c.count-last-year.at(i)) * past-price)
  (volume, c.amount.at(i) - c.amount-last-year.at(i) - volume)
}

#let volume-price-slide(c) = {
  let i = c.amount.len() - 1
  let (volume, price) = _volume-price(c, i)
  if volume == none { return }
  let items = (("前年同月", c.amount-last-year.at(i), "start"), ("回数", volume, "delta"), ("単価", price, "delta"), ("当月", c.amount.at(i), "end"))
  place(dx: 17.78mm, dy: 47mm, bridge-chart(190mm, 100mm, items, div: 1000, y-label: "千円", invert: true))
  bullets(218mm, 55mm, 105mm, (
    ("回数 " + str(c.count-last-year.at(i)) + " → " + str(c.count.at(i)) + " " + c.unit, "前年の単価で測った影響は " + signed(volume) + "円。"),
    ("1" + c.unit + "当たり " + yen(calc.round(c.amount-last-year.at(i) / c.count-last-year.at(i))) + " → " + yen(calc.round(c.amount.at(i) / c.count.at(i))) + "円", "単価の影響は " + signed(price) + "円。"),
  ), size: 13pt)
}

#let monthly-rate-table(accounts, history, counts: ()) = {
  let months = history.labels
  let n = months.len()
  let size = 9.5pt
  let ytd = range(n - history.at("this-year", default: n), n)
  let last = history.at("last-year", default: none)
  let nodes = accounts.expense.filter(c => c.key in history.expense-by)
  let expense = _totals(history.expense-by, nodes, n)
  let blank(label) = (table.cell(colspan: n + 2, fill: HEADER-FILL, align(left, text(size: size, strong(label)))),)
  let line(label, values, total) = (align(left, text(size: size, label)), ..values.map(v => align(right, text(size: size, v))), table.cell(fill: HEADER-FILL, align(right, text(size: size, total))))
  let pick(values) = ytd.map(i => values.at(i))
  let versus(label, cur, base) = if base == none {
    line(label, range(n).map(_ => NA), NA)
  } else {
    line(label, _month-rates(cur, base), _ratio(_sum(pick(cur)), _sum(pick(base))))
  }
  let header = months.enumerate().map(((i, m)) => m + if history.at("preliminary", default: ()).at(i, default: false) { "P" } else { "" })
  let cells = (table.cell(fill: HEADER-FILL, text(size: size, strong("項目"))), ..header.map(m => table.cell(fill: HEADER-FILL, align(center, text(size: size, strong(m))))), table.cell(fill: HEADER-FILL, align(center, text(size: size, strong("当年累計")))))
  cells += blank("収支（前年同月比 ％）")
  cells += versus("収入", history.income, if last == none { none } else { last.income })
  cells += versus("支出", expense, if last == none { none } else { _totals(last.expense-by, nodes, n) })
  for c in nodes { cells += versus("　" + short-label(c), history.expense-by.at(c.key), if last == none { none } else { last.expense-by.at(c.key) }) }
  cells += blank("貯蓄率（％、前年差は pt）")
  let rate-of(i, e) = share(i - e, i)
  let now = history.income.zip(expense).map(((i, e)) => rate-of(i, e))
  let now-total = rate-of(_sum(pick(history.income)), _sum(pick(expense)))
  cells += line("当年", now.map(rate), rate(now-total))
  if last != none {
    let last-expense = _totals(last.expense-by, nodes, n)
    let past = last.income.zip(last-expense).map(((i, e)) => rate-of(i, e))
    let past-total = rate-of(_sum(pick(last.income)), _sum(pick(last-expense)))
    let point(a, b) = if a == none or b == none { NA } else { num((a - b) * 100, digits: 1, sign: true) }
    cells += line("前年", past.map(rate), rate(past-total))
    cells += line("前年差", now.zip(past).map(((a, b)) => point(a, b)), point(now-total, past-total))
  }
  if "cash" in history {
    cells += blank("月末残高（千円）")
    cells += line("純資産", history.net-assets.map(_thousand), _thousand(history.net-assets.last()))
    cells += line("現金及び預金等", history.cash.map(_thousand), _thousand(history.cash.last()))
  }
  if history.at("one-off", default: ()).any(v => v != 0) {
    let core = history.surplus.zip(history.one-off).map(((s, o)) => s - o)
    cells += blank("剰余の内訳（千円）")
    cells += line("剰余", history.surplus.map(_thousand), _thousand(_sum(pick(history.surplus))))
    cells += line("　うち一過性・期ずれ", history.one-off.map(_thousand), _thousand(_sum(pick(history.one-off))))
    cells += line("巡航剰余", core.map(_thousand), _thousand(_sum(pick(core))))
  }
  for c in counts {
    let split = range(n).map(i => _volume-price(c, i))
    cells += blank(c.label + "の内訳（前年同月比 ％）")
    cells += versus("金額", c.amount, c.amount-last-year)
    cells += versus("回数", c.count, c.count-last-year)
    cells += versus("1" + c.unit + "当たり単価", c.amount.zip(c.count).map(((a, t)) => _unit-price(a, t)), c.amount-last-year.zip(c.count-last-year).map(((a, t)) => _unit-price(a, t)))
    cells += line("回数による増減（千円）", split.map(x => _thousand(x.at(0))), _thousand(_sum(pick(split.map(x => x.at(0))))))
    cells += line("単価による増減（千円）", split.map(x => _thousand(x.at(1))), _thousand(_sum(pick(split.map(x => x.at(1))))))
    cells += line("（参考）回数（" + c.unit + "）", c.count.map(v => str(v)), str(_sum(pick(c.count))))
  }
  table(columns: (46mm, ..months.map(_ => 1fr), 18mm), stroke: 0.5pt + RULE, inset: (x: 2.5pt, y: 2.6pt), ..cells)
}

#let one-off-total(items) = items.map(x => x.amount).sum(default: 0)

#let one-off-text(items, surplus) = if items.len() == 0 { "" } else {
  "一過性・期ずれ（" + items.map(x => x.label + " " + signed(x.amount) + "円").join("、") + "）を除く剰余は " + yen(surplus - one-off-total(items)) + "円です。"
}

#let one-off-note(items, surplus) = if items.len() > 0 { text(size: 9.5pt)[（注）#one-off-text(items, surplus)] }

#let assumption-table(items) = if items.any(a => "previous" in a) {
  grid-table((60mm, 55mm, 55mm), ("前提", "前回", "今回"), ..items.map(a => (a.label, a.at("previous", default: NA), a.value)), numeric: false)
}

#let allocation-plan-rows(items) = items.map(x => (
  x.label,
  yen(x.original),
  yen(x.latest),
  yen(x.actual),
  pct(share(x.actual, x.latest)),
  x.at("note", default: ""),
))

#let ebitda(history, i) = {
  let tax = history.tax.at(i)
  if tax == none { return none }
  let interest = history.interest.at(i)
  history.surplus.at(i) + tax + if interest == none { 0 } else { interest }
}

#let extra-indicator-rows(history) = {
  let n = history.years.len()
  let row(label, f) = (label, ..range(n).map(i => { let v = f(i); if v == none { NA } else { v } }))
  let ratio(top, bottom, digits: 1) = if top == none or bottom == none or bottom <= 0 { none } else { num(top / bottom, digits: digits) }
  let percent(top, bottom) = if top == none or bottom == none or bottom <= 0 { none } else { rate(top / bottom) }
  let flows = history.cash-flow.values()
  let net-debt(i) = if history.debt.at(i) == none { none } else { history.debt.at(i) - history.cash-end.at(i) }
  let rows = (
    row("1 人当たり純資産", i => calc.round(history.net-assets.at(i) / history.members.at(i))),
    row("純資産成長率（％）", i => if i == 0 { none } else { percent(history.surplus.at(i), history.net-assets.at(i - 1)) }),
    row("総資産剰余率 ROA（％）", i => percent(history.surplus.at(i), history.total-assets.at(i))),
  )
  if history.tax.any(v => v != none) {
    rows.push(row("EBITDA（税引・利払前剰余）", i => ebitda(history, i)))
    rows.push(row("EBITDA マージン（％）", i => percent(ebitda(history, i), history.income.at(i))))
  }
  if flows.len() > 1 { rows.push(row("フリー・キャッシュ・フロー", i => flows.at(0).at(i) + flows.at(1).at(i))) }
  if history.debt.any(v => v != none) {
    rows.push(row("有利子負債", i => history.debt.at(i)))
    rows.push(row("ネット有利子負債", net-debt))
    rows.push(row("D/E レシオ（倍）", i => ratio(history.debt.at(i), history.net-assets.at(i), digits: 2)))
    if history.tax.any(v => v != none) {
      rows.push(row("ネット有利子負債／EBITDA（倍）", i => if net-debt(i) == none or net-debt(i) <= 0 { none } else { ratio(net-debt(i), ebitda(history, i)) }))
    }
  }
  rows
}

#let indicator-note(history) = [※#if history.tax.any(v => v != none) [EBITDA は剰余に税金・社会保険料と支払利息を足し戻した額であります。減価償却費を計上しないため EBIT と同額であります。]フリー・キャッシュ・フローは生活活動と投資活動のキャッシュ・フローの合計であります。#if history.debt.any(v => v != none) [ネット有利子負債は借入金から現金及び預金等を差し引いた額で、ゼロ以下の期と、分母がゼロ以下の期の倍率は「―」であります。]]

#let indicator-slide(accounts, data) = {
  let role-sum(nodes, role, values) = {
    let found = walk(nodes).map(e => e.node).filter(n => n.at("role", default: none) == role)
    if found.len() == 0 { return none }
    found.map(n => amount(values, n)).filter(v => v != none).sum(default: 0)
  }
  let cash = by-role(accounts, "cash")
  let figures(pl, bs, cf) = {
    let value(x) = if x == none { 0 } else { x }
    let surplus = value(income-of(accounts, pl)) - value(expense-of(accounts, pl))
    let ebitda = surplus + value(role-sum(accounts.expense, "tax", pl)) + value(role-sum(accounts.expense, "interest", pl))
    let flows = cash-flow-groups(accounts, cf, surplus).map(value)
    let debt = role-sum(accounts.liabilities, "borrowing", bs)
    let net-assets = value(assets-of(accounts, bs)) - value(liabilities-of(accounts, bs))
    (
      ebitda: ebitda,
      margin: share(ebitda, value(income-of(accounts, pl))),
      free: if flows.len() > 1 { flows.at(0) + flows.at(1) },
      return-on-assets: share(surplus, value(assets-of(accounts, bs))),
      debt: debt,
      net-debt: if debt != none { debt - value(amount(bs, cash)) },
      ratio: if debt != none and net-assets > 0 { debt / net-assets },
    )
  }
  let last = figures(data.pl.ytd-last-year, data.bs.last-year-quarter-end, data.cf.ytd-last-year)
  let now = figures(data.pl.ytd, data.bs.current, data.cf.ytd)
  let money(label, key) = if now.at(key) != none { ((label, yen(last.at(key)), yen(now.at(key)), signed(now.at(key) - last.at(key))),) } else { () }
  let percent(label, key) = ((label, pct(last.at(key)), pct(now.at(key)), if now.at(key) == none or last.at(key) == none { NA } else { num((now.at(key) - last.at(key)) * 100, digits: 1, sign: true) + "pt" }),)
  let times = if now.debt == none { () } else { (("D/E レシオ（倍）", num(last.ratio, digits: 2), num(now.ratio, digits: 2), if now.ratio == none or last.ratio == none { NA } else { num(now.ratio - last.ratio, digits: 2, sign: true) }),) }
  data-table(15.24mm, 48mm, (110mm, 66mm, 66mm, 66mm), (
    ("指標（単位：円）", "前年同期", "当期", "増減"),
    ..money("EBITDA（税引・利払前剰余）", "ebitda"),
    ..percent("EBITDA マージン", "margin"),
    ..money("フリー・キャッシュ・フロー", "free"),
    ..percent("総資産剰余率 ROA（累計）", "return-on-assets"),
    ..money("有利子負債", "debt"),
    ..money("ネット有利子負債", "net-debt"),
    ..times,
  ), font: 13pt)
  plain-lines(15.24mm, 160mm, 308mm, ("EBITDA は剰余に税金・社会保険料と支払利息を足し戻した額。減価償却費を計上しないため EBIT と同額。ネット有利子負債は借入金から現金及び預金等を引いた額。",), size: 10pt)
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

#let _revision-figures(previous, revised, last) = {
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

#let revision-table(previous, revised, last) = {
  _revision-figures(previous, revised, last)
  if "reasons" in revised {
    v(2mm)
    grid-table((46mm, 31mm, 93mm), ("主な修正項目", "剰余への影響", "内容"), ..revised.reasons.map(r => (r.label, signed(r.amount), r.note)), aligns: (left, right, left))
  }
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
