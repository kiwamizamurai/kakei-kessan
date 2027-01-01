#import "/lib/theme.typ": *
#import "/lib/format.typ": *
#import "/lib/ledger.typ": *
#import "/lib/report.typ": report, grid-table, h1, h2
#import "/lib/slides.typ": slides, slide-header, kpi, data-table, bullets, cover-slide
#import "/lib/chart.typ": column-chart, line-chart, hbar-chart
#import "/lib/disclosure.typ": one-off-note

#let _model(profile, data, comments) = {
  let accounts = profile.accounts
  let current = data.pl.current
  let previous = data.pl.at("previous", default: none)
  let position = data.bs.current
  let before = data.bs.at("previous", default: none)
  let total(nodes, values) = if values == none { none } else { sum-of(values, nodes) }
  let figures(flow, stock) = {
    if flow == none or stock == none { return none }
    let income = total(accounts.income, flow)
    let expense = total(accounts.expense, flow)
    let assets = total(accounts.assets, stock)
    let liabilities = total(accounts.liabilities, stock)
    let liabilities = if liabilities == none { 0 } else { liabilities }
    (income: income, expense: expense, surplus: income - expense, assets: assets, liabilities: liabilities, net: assets - liabilities)
  }
  let now = figures(current, position)
  let past = figures(previous, before)
  let used(nodes, values) = leaves(nodes).filter(n => {
    let a = amount(values, n)
    let b = if previous == none { none } else { amount(if values == current { previous } else { before }, n) }
    (a != none and a != 0) or (b != none and b != 0)
  })
  let period = data.period
  let name = if "month" in period { str(period.year) + "年" + str(period.month) + "月度" } else { str(period.year) + "年 第" + str(period.quarter) + "四半期" }
  let unit = if "month" in period { "月" } else { "四半期" }
  let living = find-role(accounts, "living-cost")
  let cash = find-role(accounts, "cash")
  let living-amount = if living == none { none } else { amount(current, living) }
  let months = if "month" in period { 1 } else { 3 }
  let cushion = if cash == none or living-amount == none or living-amount == 0 { none } else { amount(position, cash) / (living-amount / months) }
  let unknown = leaves(accounts.assets + accounts.liabilities).filter(n => n.key in position and position.at(n.key) == none).map(n => n.label)
  (
    unknown: unknown,
    budget: data.pl.at("budget", default: none),
    forecast: data.at("forecast", default: none),
    fixed: data.at("fixed-costs", default: ()).filter(x => x.current > 0).map(x => (name: x.name, amount: x.current)),
    one-offs: data.at("one-offs", default: ()),
    household: profile.household,
    accounts: accounts,
    current: current,
    previous: previous,
    position: position,
    before: before,
    now: now,
    past: past,
    used: used,
    name: name,
    unit: unit,
    period: period,
    cushion: cushion,
    history: data.at("history", default: ()) + ((label: if "month" in period { str(period.month) + "月" } else { str(period.quarter) + "Q" }, income: now.income, expense: now.expense, net: now.net),),
    comments: if comments == none { (:) } else { comments },
  )
}

#let _comment(m, key) = {
  let t = m.comments.at(key, default: none)
  if t == none or t == "" { none } else { t }
}

#let _rate(now, past) = signed-pct(growth(now, past))

#let _columns(m, suffix) = if m.past == none { ((m.now, "当" + m.unit + suffix),) } else { ((m.past, "前" + m.unit + suffix), (m.now, "当" + m.unit + suffix)) }

#let _note(m) = "残高を確認していない科目：" + m.unknown.join("、") + "。資産・負債・純資産はこれらを含みません。"

#let _lines(m, nodes, values, before) = (m.used)(nodes, values).map(n => (
  n.label,
  ..if m.past == none { () } else { (yen(amount(before, n)),) },
  yen(amount(values, n)),
))

#let _sheet(m, header, lines, totals, suffix: "") = {
  let width = if m.past == none { (1fr, 40mm) } else { (1fr, 36mm, 36mm) }
  grid-table(width, (header, .._columns(m, suffix).map(c => c.at(1))), ..lines, ..totals)
}

#let _summary-table(m) = {
  let keys = (("収入", "income"), ("支出", "expense"), ("剰余（収入−支出）", "surplus"), ("月末の総資産", "assets"), ("月末の負債", "liabilities"), ("月末の純資産", "net"))
  if m.past == none {
    grid-table((1fr, 50mm), ("", "当" + m.unit), ..keys.map(((l, k)) => (l, yen(m.now.at(k)))))
  } else {
    grid-table((1fr, 34mm, 34mm, 24mm), ("", "前" + m.unit, "当" + m.unit, "増減率"), ..keys.map(((l, k)) => (l, yen(m.past.at(k)), yen(m.now.at(k)), _rate(m.now.at(k), m.past.at(k)))))
  }
}

#let _breakdown(m, nodes) = {
  let rows = (m.used)(nodes, m.current).map(n => (label: n.label, value: amount(m.current, n)))
  rows.filter(x => x.value != none and x.value > 0).sorted(key: x => -x.value)
}

#let _groups(m) = {
  let rows = m.accounts.expense.map(n => (label: n.label, value: amount(m.current, n)))
  rows.filter(x => x.value != none and x.value > 0)
}

#let _metrics(m) = {
  let living = find-role(m.accounts, "living-cost")
  let returns = find-role(m.accounts, "family-return")
  let living-amount = if living == none { none } else { amount(m.current, living) }
  let returned = if returns == none { none } else { amount(m.current, returns) }
  let rows = (
    ("貯蓄率", pct(share(m.now.surplus, m.now.income)), "剰余÷収入"),
    ("生活費の収入比", pct(share(living-amount, m.now.income)), "生活費÷収入"),
    ("現金の余裕", if m.cushion == none { NA } else { num(m.cushion, digits: 1) + "か月" }, "現金÷ひと月の生活費"),
    ("純資産比率", pct(share(m.now.net, m.now.assets)), "純資産÷総資産"),
    ("負債比率", pct(share(m.now.liabilities, m.now.assets)), "負債÷総資産"),
  )
  if returned != none and returned > 0 { rows.insert(2, (returns.label + "の収入比", pct(share(returned, m.now.income)), returns.label + "÷収入")) }
  rows
}

#let _returns(m) = {
  let node = find-role(m.accounts, "family-return")
  if node == none { return none }
  let total = amount(m.current, node)
  if total == none or total == 0 { return none }
  (label: node.label, total: total, items: _breakdown(m, (node,)))
}

#let _method = (
  "自分の口座どうしの振替と、積立・投資信託の購入は、収支に含めない方針です。",
  "カードの支出は利用した月に数え、引き落としは支出に含めません。",
  "借入金の返済は支出に含めません。",
)

#let _budget-rows(m) = {
  let total(nodes, key) = if key in m.budget { m.budget.at(key) } else { sum-of(m.budget, nodes) }
  let income = total(m.accounts.income, "income")
  let expense = total(m.accounts.expense, "expense")
  (("収入", income, m.now.income), ("支出", expense, m.now.expense), ("剰余", if income == none or expense == none { none } else { income - expense }, m.now.surplus))
    .map(((label, plan, actual)) => (label, yen(plan), yen(actual), if plan == none { NA } else { signed(actual - plan) }))
}

#let _forecast-rows(m) = (
  ("収入", yen(m.forecast.income)),
  ("支出", yen(m.forecast.expense)),
  ("剰余", yen(m.forecast.income - m.forecast.expense)),
  ("貯蓄率", pct(share(m.forecast.income - m.forecast.expense, m.forecast.income))),
)

#let _fixed-total(m) = m.fixed.map(x => x.amount).sum(default: 0)

#let _report-body(m) = {
  let h = m.household
  let accounts = m.accounts
  align(center, text(size: 15pt, weight: "bold")[#m.name　決算短信〔家計基準〕])
  align(right)[#m.period.at("published", default: "")]
  [*世帯名*　#h.name（#h.kind）　　*コード番号*　#h.code]
  v(3mm)
  h1[1．#m.name の業績]
  align(right, text(size: 9pt)[（単位：円）])
  _summary-table(m)
  text(size: 9.5pt)[貯蓄率（剰余÷収入）　#pct(share(m.now.surplus, m.now.income))]
  if m.cushion != none { text(size: 9.5pt)[　　生活費で何か月分の現金　#num(m.cushion, digits: 1)か月] }
  if m.one-offs.len() > 0 {
    parbreak()
    one-off-note(m.one-offs, m.now.surplus)
  }
  v(3mm)
  h2[主要な指標]
  grid-table((1fr, 34mm, 70mm), ("指標", "当" + m.unit, "計算方法"), .._metrics(m), aligns: (left, right, left))
  if m.budget != none {
    v(3mm)
    h2[予算との比較]
    grid-table((1fr, 34mm, 34mm, 30mm), ("", "予算", "実績", "差"), .._budget-rows(m))
  }
  if m.forecast != none {
    v(3mm)
    h2[#(m.period.year)年の年間見通し]
    grid-table((1fr, 50mm), ("", "年間"), .._forecast-rows(m))
  }
  if m.fixed.len() > 0 {
    v(3mm)
    h2[固定費の内訳]
    grid-table((1fr, 40mm, 40mm), ("契約", "月額", "年間換算"), ..m.fixed.map(x => (x.name, yen(x.amount), yen(x.amount * 12))), ("合計", yen(_fixed-total(m)), yen(_fixed-total(m) * 12)))
  }
  let returns = _returns(m)
  if returns != none {
    v(3mm)
    h2[#returns.label の状況]
    grid-table((1fr, 40mm, 30mm), ("区分", "金額（円）", "収入比"), ..returns.items.map(i => (i.label, yen(i.value), pct(share(i.value, m.now.income)))), ("合計", yen(returns.total), pct(share(returns.total, m.now.income))))
  }
  let notes = (("summary", "（1）概況"), ("income", "（2）収入の状況"), ("expense", "（3）支出の状況"), ("balance", "（4）財政状態"), ("next", "（5）今後の予定"))
    .filter(((k, _)) => _comment(m, k) != none)
  if notes.len() > 0 {
    v(3mm)
    h1[2．経営成績等の概況]
    for (k, title) in notes {
      v(1mm)
      h2(title)
      parbreak()
      _comment(m, k)
      parbreak()
    }
  }
  pagebreak(weak: true)
  h1[添付資料　財務諸表]
  align(right, text(size: 9pt)[（単位：円）])
  _sheet(m, "収入",
    _lines(m, accounts.income, m.current, m.previous),
    (("収入合計", ..if m.past == none { () } else { (yen(m.past.income),) }, yen(m.now.income)),))
  v(2mm)
  _sheet(m, "支出",
    _lines(m, accounts.expense, m.current, m.previous),
    (("支出合計", ..if m.past == none { () } else { (yen(m.past.expense),) }, yen(m.now.expense)),))
  v(2mm)
  _sheet(m, "資産", suffix: "末",
    _lines(m, accounts.assets, m.position, m.before),
    (("資産合計", ..if m.past == none { () } else { (yen(m.past.assets),) }, yen(m.now.assets)),))
  v(2mm)
  _sheet(m, "負債・純資産", suffix: "末",
    _lines(m, accounts.liabilities, m.position, m.before),
    (
      ("負債合計", ..if m.past == none { () } else { (yen(m.past.liabilities),) }, yen(m.now.liabilities)),
      ("純資産（資産−負債）", ..if m.past == none { () } else { (yen(m.past.net),) }, yen(m.now.net)),
    ))
  v(3mm)
  h2[集計の方法]
  for line in _method {
    parbreak()
    text(size: 9.5pt, line)
  }
  v(2mm)
  if m.unknown.len() > 0 {
    text(size: 9pt)[（注）#_note(m)]
    parbreak()
  }
  text(size: 8.5pt)[（注）本資料は開示書類の体裁をまねた家計のまとめであり、法定の様式ではありません。]
}

#let starter-report(profile, data, comments) = {
  let m = _model(profile, data, comments)
  show: report.with(footer: [#m.household.name（#m.household.code）　#m.name 決算短信])
  _report-body(m)
}

#let _header(m, title, subtitle: none) = slide-header(m.name + " 決算説明資料", title, subtitle: subtitle, owner: m.household.name)

#let _amount-table(x, y, w, header, items, total) = data-table(x, y, (w * 0.5, w * 0.3, w * 0.2), (
  (header, "金額（円）", "構成比"),
  ..items.map(i => (i.label, yen(i.value), pct(share(i.value, total)))),
  ("合計", yen(total), ""),
))

#let _slide-body(m) = {
  let accounts = m.accounts
  let income = _breakdown(m, accounts.income)
  let expense = _breakdown(m, accounts.expense)
  cover-slide(str(m.period.year), "Household Financial Results", m.name + "　決算説明資料", m.period.at("published", default: ""), "本資料は開示書類の体裁をまねた家計のまとめです。", org: m.household.name + "（" + m.household.kind + "）")
  pagebreak()
  _header(m, "目次")
  let sections = ("ハイライト", "収入の内訳", "支出の内訳", "収入の使い道", "財政状態", "主要な指標")
  if _returns(m) != none { sections.push(_returns(m).label + "の状況") }
  if m.budget != none { sections.push("予算との比較") }
  if m.fixed.len() > 0 { sections.push("固定費の内訳") }
  if m.history.len() > 1 { sections.push("推移") }
  if m.forecast != none { sections.push("年間見通し") }
  if _comment(m, "next") != none { sections.push("今後の予定") }
  sections.push("集計の方法")
  place(dx: 24mm, dy: 46mm, block(width: 280mm, sections.enumerate().map(((i, t)) => text(size: 15pt, fill: INK)[#(i + 1).　#t]).join(v(4.2mm))))
  pagebreak()
  _header(m, "ハイライト：剰余は" + man(m.now.surplus) + "万円")
  let change(k) = if m.past == none { "" } else { "前" + m.unit + "比 " + signed(m.now.at(k) - m.past.at(k)) + "円" }
  kpi(15.24mm, 46mm, 74mm, "収入", man(m.now.income), "万円", change("income"))
  kpi(93.24mm, 46mm, 74mm, "支出", man(m.now.expense), "万円", change("expense"))
  kpi(171.24mm, 46mm, 74mm, "貯蓄率", num(if m.now.income == 0 { none } else { m.now.surplus / m.now.income * 100 }, digits: 1), "％", "剰余 " + yen(m.now.surplus) + "円")
  kpi(249.24mm, 46mm, 74mm, "純資産", man(m.now.net), "万円", change("net"))
  let points = (("summary", "概況"), ("next", "今後の予定"))
    .filter(((k, _)) => _comment(m, k) != none)
    .map(((k, t)) => (t, _comment(m, k)))
  if points.len() > 0 { bullets(17mm, 100mm, 305mm, points) }
  if income.len() > 0 {
    pagebreak()
    _header(m, "収入の内訳：" + income.first().label + "が" + pct(share(income.first().value, m.now.income)))
    place(dx: 15.24mm, dy: 46mm, hbar-chart(165mm, calc.min(110, 26 + 18 * income.len()) * 1mm, income.map(x => x.label), ((name: "収入", color: ACCENT, values: income.map(x => x.value)),), digits: 1, x-label: "万円", ml: 62mm, legend: none))
    _amount-table(188mm, 48mm, 135mm, "収入", income, m.now.income)
    if _comment(m, "income") != none { bullets(17mm, 160mm, 305mm, ((_comment(m, "income"), ""),), size: 12.5pt) }
  }
  if expense.len() > 0 {
    let top = expense.slice(0, calc.min(8, expense.len()))
    let rest = expense.slice(top.len()).map(x => x.value).sum(default: 0)
    let shown = if rest > 0 { top + ((label: "その他の科目", value: rest),) } else { top }
    pagebreak()
    _header(m, "支出の内訳：最大は" + expense.first().label + "の" + man(expense.first().value) + "万円")
    place(dx: 15.24mm, dy: 46mm, hbar-chart(165mm, calc.min(110, 26 + 12 * shown.len()) * 1mm, shown.map(x => x.label), ((name: "支出", color: ACCENT, values: shown.map(x => x.value)),), digits: 1, x-label: "万円", ml: 62mm, legend: none))
    _amount-table(188mm, 48mm, 135mm, "支出", shown, m.now.expense)
    if _comment(m, "expense") != none { bullets(17mm, 162mm, 305mm, ((_comment(m, "expense"), ""),), size: 12.5pt) }
  }
  let uses = _groups(m)
  if m.now.surplus > 0 { uses.push((label: "剰余", value: m.now.surplus)) }
  if uses.len() > 0 and m.now.income > 0 {
    pagebreak()
    _header(m, "収入の使い道：" + if m.now.surplus >= 0 { "収入の" + pct(share(m.now.surplus, m.now.income)) + "が剰余" } else { "支出が収入を" + yen(-m.now.surplus) + "円超過" })
    place(dx: 15.24mm, dy: 46mm, hbar-chart(165mm, calc.min(110, 26 + 15 * uses.len()) * 1mm, uses.map(x => x.label), ((name: "使い道", color: ACCENT, values: uses.map(x => x.value)),), digits: 1, x-label: "万円", ml: 62mm, legend: none))
    data-table(188mm, 48mm, (67mm, 40mm, 28mm), (("使い道", "金額（円）", "収入比"), ..uses.map(x => (x.label, yen(x.value), pct(share(x.value, m.now.income))))))
  }
  pagebreak()
  _header(m, "財政状態：純資産は" + man(m.now.net) + "万円")
  _amount-table(15.24mm, 48mm, 148mm, "資産", _breakdown((..m, current: m.position, used: (nodes, values) => leaves(nodes)), accounts.assets), m.now.assets)
  _amount-table(175mm, 48mm, 148mm, "負債", _breakdown((..m, current: m.position, used: (nodes, values) => leaves(nodes)), accounts.liabilities), m.now.liabilities)
  let foot = ()
  if m.unknown.len() > 0 { foot.push((_note(m), "")) }
  if m.cushion != none { foot.push(("現金は生活費の" + num(m.cushion, digits: 1) + "か月分", "")) }
  if _comment(m, "balance") != none { foot.push((_comment(m, "balance"), "")) }
  if foot.len() > 0 { bullets(17mm, 145mm, 305mm, foot) }
  pagebreak()
  _header(m, "主要な指標：貯蓄率は" + pct(share(m.now.surplus, m.now.income)))
  data-table(15.24mm, 46mm, (90mm, 50mm, 168mm), (("指標", "当" + m.unit, "計算方法"), .._metrics(m)), font: 13pt, text-columns: (0, 2))
  let returns = _returns(m)
  if returns != none {
    pagebreak()
    _header(m, returns.label + "の状況：" + yen(returns.total) + "円、収入の" + pct(share(returns.total, m.now.income)))
    place(dx: 15.24mm, dy: 46mm, hbar-chart(165mm, calc.min(100, 30 + 18 * returns.items.len()) * 1mm, returns.items.map(x => x.label), ((name: returns.label, color: ACCENT, values: returns.items.map(x => x.value)),), digits: 1, x-label: "万円", ml: 62mm, legend: none))
    _amount-table(188mm, 48mm, 135mm, "区分", returns.items, returns.total)
  }
  if m.budget != none {
    pagebreak()
    _header(m, "予算との比較：支出は" + yen(m.now.expense) + "円")
    data-table(15.24mm, 48mm, (110mm, 66mm, 66mm, 66mm), (("", "予算（円）", "実績（円）", "差（円）"), .._budget-rows(m)), font: 14pt)
  }
  if m.fixed.len() > 0 {
    pagebreak()
    _header(m, "固定費の内訳：月" + yen(_fixed-total(m)) + "円、収入の" + pct(share(_fixed-total(m), m.now.income)))
    data-table(15.24mm, 46mm, (150mm, 79mm, 79mm), (("契約", "月額（円）", "年間換算（円）"), ..m.fixed.map(x => (x.name, yen(x.amount), yen(x.amount * 12))), ("合計", yen(_fixed-total(m)), yen(_fixed-total(m) * 12))), font: 13pt)
  }
  if m.history.len() > 1 {
    pagebreak()
    _header(m, "推移：収入・支出と純資産", subtitle: "記録を始めてからの" + str(m.history.len()) + "期分")
    let past = m.history.slice(calc.max(0, m.history.len() - 12))
    place(dx: 15.24mm, dy: 46mm, column-chart(150mm, 110mm, past.map(x => x.label), ((name: "収入", color: ACCENT, values: past.map(x => x.income)), (name: "支出", color: CHART-BASE, values: past.map(x => x.expense))), digits: 0, y-label: "万円"))
    place(dx: 173mm, dy: 46mm, line-chart(150mm, 110mm, past.map(x => x.label), past.map(x => x.net), y-label: "純資産（万円）", marks: (0, past.len() - 1)))
  }
}

#let _closing(m) = {
  if m.forecast != none {
    pagebreak()
    _header(m, str(m.period.year) + "年の年間見通し：剰余" + man(m.forecast.income - m.forecast.expense) + "万円")
    data-table(15.24mm, 48mm, (150mm, 80mm), (("", "年間"), .._forecast-rows(m)), font: 14pt)
  }
  if _comment(m, "next") != none {
    pagebreak()
    _header(m, "今後の予定")
    bullets(17mm, 50mm, 305mm, ((_comment(m, "next"), ""),), size: 15pt)
  }
  pagebreak()
  _header(m, "集計の方法")
  let lines = _method.map(t => (t, ""))
  if m.unknown.len() > 0 { lines.push((_note(m), "")) }
  bullets(17mm, 50mm, 305mm, lines, size: 14pt)
}

#let starter-slides(profile, data, comments) = {
  let m = _model(profile, data, comments)
  show: slides
  _slide-body(m)
  _closing(m)
}
