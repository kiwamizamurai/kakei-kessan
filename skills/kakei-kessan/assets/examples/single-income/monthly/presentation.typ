#import "/lib/slides.typ": *
#import "/lib/returns.typ": *
#import "/lib/disclosure.typ": *
#import "/lib/disclosure.typ": volume-price-slide
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let (household, accounts, return-policy) = yaml("../profile.yaml")
#let fixed-costs = data.at("fixed-costs", default: ())
#let (period, pl, other-comprehensive, bs, cf, saving, forecast, last-fiscal-year, basics, segment, history, returns) = data

#show: slides

#let y = period.year
#let m = period.month
#let nm = shift-month(y, m, 1)
#let SEC = str(y) + "年" + str(m) + "月度 月次決算説明会"
#let header(title, subtitle: none) = slide-header(SEC, title, subtitle: subtitle, owner: household.name)

#let (income, expense, surplus, assets, liabilities, equity, savings-rate, role, cash-flow-groups, return-node, returned, payout) = book(accounts)

#let cur = pl.current
#let prev = pl.previous
#let budget = pl.budget
#let next-budget = pl.next-budget
#let ytd = pl.ytd

#let living = role("living-cost")
#let living-avg = amount(ytd, living) / m
#let cash = role("cash")
#let liquidity = share(amount(bs.current, cash), living-avg)
#let recurring = role("stable-income")

#cover-slide(
  str(y) + "." + (if m < 10 { "0" }) + str(m),
  "Monthly Presentation Material",
  str(y) + "年 " + str(m) + "月度　月次決算説明資料",
  period.published,
  "※ 本資料の将来見通しに関する記述は、現時点の想定に基づくものであり、実際の結果と異なる場合があります。",
  org: household.name + "（" + household.kind + "）　コード番号：" + household.code,
)
#pagebreak()
#header("目次")
#plain-lines(22.86mm, 43.18mm, 292.1mm, (
  "1.　ハイライト",
  "2.　収支サマリーと増減要因",
  "3.　収入の内訳",
  "4.　支出の明細と固定費の指標",
  "5.　家族還元の状況",
  "6.　回数と単価の分解",
  "7.　月次推移",
  "8.　財政状態・キャッシュ・フロー",
  "9.　年間計画の進捗",
  "10.　" + str(nm.month) + "月の計画",
  "11.　参考資料",
), size: 16pt, gap: 3.2mm)
#pagebreak()
#header("ハイライト")
#kpi(15.24mm, 40.64mm, 99.06mm, "当月剰余", yen(surplus(cur)), "円",
  "前月比 " + signed-pct(growth(surplus(cur), surplus(prev))) + "　予算比 " + pct(share(surplus(cur), surplus(budget))))
#kpi(119.89mm, 40.64mm, 99.06mm, "貯蓄率", rate(savings-rate(cur)), "％",
  "前月 " + pct(savings-rate(prev)) + "　予算 " + pct(savings-rate(budget)))
#kpi(224.54mm, 40.64mm, 99.06mm, "純資産", yen(equity(bs.current)), "円",
  "前月比 " + signed(diff(equity(bs.current), equity(bs.previous))) + "円")
#bullets(17.78mm, 91.44mm, 304.8mm, (
  ("収入の状況", "収入441,000円は前月とほぼ同水準。世帯主の給与420,000円が大半を占め、賞与月（6月・12月）以外は横ばい。児童手当20,000円を計上。"),
  ("支出の状況", "支出418,000円は前月比2,000円減（うち家族還元30,000円）。家賃95,000円・教育費45,000円の固定費が中心で、冬季の光熱・通信費の増加を食費とその他生活費の見直しで吸収。"),
  ("トピック", "貯蓄率5.2％は低水準。片働きで教育費・住居費の負担が大きい構造。12月は賞与計上の一方、年末の一時支出も想定。"),
), size: 13.5pt)
#pagebreak()
#header("前回の宿題への回答：2件達成、光熱・通信費は未達")
#data-table(15.24mm, 45.72mm, (91.4mm, 60.9mm, 101.6mm, 54.1mm), (
  ("10月度で掲げた宿題", "目標", "11月度の結果", "判定"),
  ("食費を抑える（外食を除く）", "月6.5万円以内", yen(amount(cur, role("living-cost").children.at(1))) + "円", "達成"),
  ("積立を計画どおり実行する", "月" + yen(saving.this-year.monthly) + "円", yen(saving.this-year.current) + "円を実行", "達成"),
  ("光熱・通信費を予算内に収める", yen(amount(budget, role("living-cost").children.at(2))) + "円以内", yen(amount(cur, role("living-cost").children.at(2))) + "円", "未達"),
), font: 12pt)
#pagebreak()
#let summary-cols = (prev, budget, cur)
#let summary-row(label, f) = {
  let vs = summary-cols.map(f)
  (
    label,
    ..summary-cols.zip(vs).map(((c, v)) => (yen(v), pct(share(v, income(c))))).flatten(),
    signed-pct(growth(vs.at(2), vs.at(0))),
    signed-pct(growth(vs.at(2), vs.at(1))),
  )
}
#let expense-ratio(v) = share(expense(v), income(v))
#header("収支サマリー", subtitle: "単位：円、収入比は収入を100とした割合。" + one-off-text(data.at("one-offs", default: ()), surplus(cur)))
#data-table(15.24mm, 50.8mm, (39.4mm, 38.1mm, 24.1mm, 38.1mm, 24.1mm, 38.1mm, 24.1mm, 26.7mm, 26.7mm), (
  ("科目", "前月 実績", "収入比", "当月 予算", "収入比", "当月 実績", "収入比", "前月比", "予算比"),
  summary-row("収入", income),
  summary-row("支出", expense),
  summary-row("　うち" + return-node.label, returned),
  summary-row("剰余", surplus),
), font: 11.5pt, highlight: 5)
#bullets(17.78mm, 106.68mm, 304.8mm, (
  ("支出の収入比は" + pct(expense-ratio(cur)),
    "前月" + pct(expense-ratio(prev)) + "から" + num((expense-ratio(prev) - expense-ratio(cur)) * 100, digits: 1) + "pt低下し、剰余率はわずかに改善。固定費の比重が高く変動費の抑制余地は限られるため、剰余の拡大は収入の増加に依存します。"),
), size: 13pt)
#pagebreak()
#let d-income = diff(income(cur), income(prev))
#let d-expense = diff(expense(prev), expense(cur))
#let income-step = if d-income >= 0 { "収入の増加" } else { "収入の減少" }
#let expense-step = if d-expense >= 0 { "支出の減少" } else { "支出の増加" }
#header("剰余の増減要因（前月比）")
#place(dx: 17.78mm, dy: 44.45mm, bridge-chart(193.04mm, 100mm, bridge-items(accounts, prev, cur, "前月剰余", "当月剰余"), cat-size: 9pt))
#bullets(218.44mm, 46.99mm, 106.68mm, (
  (income-step + " " + signed(d-income) + "円", "受取配当・利子等が前月比500円増加。給与・児童手当は前月と同額。"),
  (expense-step + " " + signed(d-expense) + "円", "生活費△1,000円（食費△1,000円、その他生活費△2,000円、光熱・通信費+2,000円）、家族還元△1,000円（記念配当△6,000円、普通配当+5,000円）。"),
), size: 12pt, title: "増減の内訳")
#pagebreak()
#let clients = (:)
#let income-rows = {
  let rows = ()
  for n in leaves(accounts.income) {
    let items = clients.at(n.key, default: none)
    if items == none {
      rows.push((short-label(n), "", yen(amount(prev, n)), yen(amount(cur, n)), ""))
    } else {
      for (i, (name, p, c, note)) in items.enumerate() {
        rows.push((if i == 0 { short-label(n) } else { "" }, name, cell(p), cell(c), note))
      }
    }
  }
  rows.push(("収入合計", "", yen(income(prev)), yen(income(cur)), ""))
  rows
}
#header("収入の内訳", subtitle: "単位：円")
#data-table(15.24mm, 49.53mm, (38.1mm, 61.0mm, 35.6mm, 35.6mm, 137.9mm), (
  ("区分", "内訳", "前月", "当月", "コメント"),
  ..income-rows,
), font: 11pt)
#place(dx: 17.78mm, dy: 135.89mm, column-chart(193.04mm, 45.72mm, history.labels,
  leaves(accounts.income).enumerate().map(((i, n)) => (name: short-label(n), color: SERIES.at(calc.rem(i, SERIES.len())), values: history.income-by.at(n.key))),
  stacked: true, y-label: "万円", cat-size: 9pt, faded: range(history.labels.len() - 1)))
#side-note(218.44mm, 139.7mm, 106.68mm, "メモ", ("受取配当・利子等はNISAの分配金で、入金は不定期。", "児童手当は子2名分の2万円を毎月計上している。", "収入は世帯主の給与に集中している。"), size: 12pt)
#pagebreak()
#let expense-cols = (prev, budget, cur)
#let expense-notes = (
  food: "自炊・食材のみ。外食は家族還元に計上",
  other-living: "日用品・衣料・医療・交通など",
  family-return: "外食13,000／こづかい・娯楽17,000",
)
#let budget-note(n) = "予算比 " + pct(share(amount(cur, n), amount(budget, n)))
#let expense-line(label, n, note) = (label, ..expense-cols.map(v => yen(amount(v, n))), note)
#let expense-rows = {
  let rows = ()
  for g in accounts.expense {
    let kids = g.at("children", default: ())
    if kids.len() > 0 and kids.all(c => expense-cols.all(v => amount(v, c) != none)) {
      for c in kids { rows.push(expense-line(c.label, c, expense-notes.at(c.key, default: ""))) }
      rows.push(expense-line(g.label + " 合計", g, budget-note(g)))
    } else {
      rows.push(expense-line(g.label, g, expense-notes.at(g.key, default: "")))
    }
  }
  rows.push(("支出合計", ..expense-cols.map(v => yen(expense(v))), "予算比 " + pct(share(expense(cur), expense(budget)))))
  rows
}
#header("支出の明細：" + living.label + man(amount(cur, living)) + "万円と" + return-node.label + man(returned(cur)) + "万円", subtitle: "単位：円")
#data-table(15.24mm, 49.53mm, (43.2mm, 30.5mm, 30.5mm, 30.5mm, 173.5mm), (
  ("費目", "前月", "予算", "当月", "明細・コメント"),
  ..expense-rows,
), font: 10.5pt, highlight: 3)
#pagebreak()
#let fc = fixed-cost-summary(fixed-costs)
#header("固定費の指標：月額は" + man(fc.end) + "万円、塾の月謝改定などで年初から" + yen(fc.end - fc.start) + "円増", subtitle: "毎月定額で支払う契約。グラフは月額の増減の内訳")
#fixed-cost-panel(fixed-costs)
#pagebreak()
#header("家族還元の状況：年累計" + man(returned(ytd)) + "万円、流動性の条件を充足", subtitle: "直近12ヶ月")
#return-panel(return-node, history.labels, history.return-by, history.surplus, return-policy, payout(ytd), liquidity, cat-size: 9pt, ratio-labels: false)
#bullets(216mm, 88mm, 108mm, (
  ("年累計の還元性向は" + pct(payout(ytd)), "月次は帰省の有無で振れるため、判定は年累計で行う。年間の予定は" + yen(returns.plan) + "円。"),
  ("年末の帰省は予定どおり", "流動性が6ヶ月分を上回るため、12月の特別配当を実施する。"),
  ("当月は" + man(returned(cur)) + "万円", "外食とこづかいの普通配当のみ。"),
), size: 11.5pt)
#pagebreak()
#for c in data.at("counts", default: ()) [
  #header(c.label + "：増減を回数と単価に分ける", subtitle: "当月と前年同月の比較")
  #volume-price-slide(c)
  #pagebreak()
]
#header("月次推移")
#place(dx: 17.78mm, dy: 45.72mm, combo-chart(193.04mm, 86.11mm, history.labels,
  (name: "収入（左軸）", color: ACCENT, values: history.income),
  (name: "剰余（右軸）", color: INK, values: history.surplus),
  y-label: "収入（万円）", y2-label: "剰余（万円）", faded: range(history.labels.len() - 1)))
#bullets(218.44mm, 48.26mm, 106.68mm, (
  ("収入（棒）", "6月・12月の賞与月に収入が大きく増える一方、平常月は横ばい。"),
  ("剰余（折れ線）", "賞与月でも剰余の増加は限定的。賞与は教育費・帰省等の一時支出に充てるため。"),
  ("見方", "月次は入金タイミングで振れるため、評価は3ヶ月移動平均と年累計で行う。"),
), size: 12.5pt, title: "読み方")
#pagebreak()
#let bs-cols = (bs.previous, bs.current)
#let bs-line(label, cols) = (label, ..cols.map(yen), signed(diff(cols.at(1), cols.at(0))))
#let bs-node(label, n) = bs-line(label, bs-cols.map(v => amount(v, n)))
#let asset-rows = {
  let rows = ()
  for g in accounts.assets {
    let kids = g.at("children", default: ()).filter(c => bs-cols.any(v => amount(v, c) != none))
    if kids.len() == 1 {
      rows.push(bs-node(kids.first().label, kids.first()))
    } else {
      rows.push(bs-node(g.label, g))
      if kids.len() > 1 { rows.push(bs-node("　うち" + kids.first().label, kids.first())) }
    }
  }
  rows
}
#let securities = role("investments")
#let valuation = role("valuation")
#header("財政状態：純資産" + man(equity(bs.current)) + "万円", subtitle: "単位：円")
#data-table(15.24mm, 49.53mm, (48.3mm, 38.1mm, 38.1mm, 35.6mm), (
  ("科目", "前月末", "当月末", "増減"),
  ..asset-rows,
  bs-line("資産合計", bs-cols.map(assets)),
  bs-line("負債合計", bs-cols.map(liabilities)),
  bs-line("純資産合計", bs-cols.map(equity)),
), font: 11pt)
#place(dx: 185.42mm, dy: 49.53mm, line-chart(137.16mm, 60.96mm, history.labels, history.net-assets, y-label: "純資産（万円）", marks: (0, 8, history.net-assets.len() - 1), cat-size: 9pt))
#bullets(17.78mm, 127mm, 304.8mm, (
  ("純資産の内訳",
    accounts.equity.map(n => n.label + yen(amount(bs.current, n)) + "円").join("＋")
      + "。当月の増減" + signed(diff(equity(bs.current), equity(bs.previous))) + "円は、剰余" + yen(surplus(cur)) + "円と"
      + join-ja(oci-nodes(accounts).filter(n => n.key in other-comprehensive.current).map(n => n.label + signed(other-comprehensive.current.at(n.key)) + "円")) + "。"),
  (securities.label + "の増減" + signed(diff(amount(bs.current, securities), amount(bs.previous, securities))) + "円",
    "積立" + yen(saving.this-year.current) + "円と評価" + signed(other-comprehensive.current.at(valuation.key, default: 0)) + "円。"),
), size: 12.5pt)
#pagebreak()
#let cf-notes = (:)
#let cf-totals = cash-flow-groups(cf.current, surplus(cur))
#let cash-change = cf-totals.filter(x => x != none).sum(default: 0)
#let cf-rows = {
  let rows = ()
  for (i, g) in accounts.cash-flow.enumerate() {
    let kids = g.children.filter(c => amount(cf.current, c) != none)
    if i == 0 { rows.push(("剰余", yen(surplus(cur)), "")) }
    if i == 0 or kids.len() > 1 {
      for c in kids { rows.push((c.label, yen(amount(cf.current, c)), cf-notes.at(c.key, default: ""))) }
    }
    if cf-totals.at(i) != none {
      rows.push((cash-flow-short(g.label), yen(cf-totals.at(i)), cf-notes.at(g.key, default: "")))
    }
  }
  rows.push(("増減額／期末残高", yen(cash-change), "期末 " + yen(cf.current.opening + cash-change) + "円"))
  rows
}
#header("キャッシュ・フロー（当月）", subtitle: "単位：円")
#data-table(15.24mm, 49.53mm, (58.4mm, 35.6mm, 71.1mm), (
  ("区分", "金額", "内訳"),
  ..cf-rows,
), font: 11pt)
#bullets(189.23mm, 50.8mm, 134.62mm, (
  ("流動性は" + living.label + "の" + num(liquidity, digits: 1) + "ヶ月分",
    cash.label + man(amount(bs.current, cash), digits: 0) + "万円÷" + living.label + "の月平均（年累計）" + man(living-avg) + "万円。目標6ヶ月分を充足。"),
  ("積立は生活CFの範囲内", "投資CF " + man(-cf-totals.at(1), digits: 0) + "万円に対し生活CF " + man(cf-totals.at(0), digits: 0) + "万円。"),
), size: 12.5pt, title: "ポイント")
#pagebreak()
#let progress-of(f) = share(f(ytd), f(forecast))
#let progress-row(label, f) = (label, yen(f(ytd)), yen(f(forecast)), pct(progress-of(f)), yen(f(ytd) + f(next-budget)))
#header("年間計画の進捗", subtitle: "単位：円、累計は1〜" + str(m) + "月")
#data-table(15.24mm, 49.53mm, (55.9mm, 58.4mm, 58.4mm, 45.7mm, 89.7mm), (
  ("", "年累計 実績", "通期予想", "進捗率", "着地見込み（実績+" + str(nm.month) + "月予算）"),
  progress-row("収入", income),
  progress-row("支出", expense),
  progress-row("剰余", surplus),
), font: 12pt)
#progress-bar(17.78mm, 104.14mm, 302.26mm, "収入", progress-of(income) * 100, pct(progress-of(income)))
#progress-bar(17.78mm, 119.38mm, 302.26mm, "支出", progress-of(expense) * 100, pct(progress-of(expense)))
#progress-bar(17.78mm, 134.62mm, 302.26mm, "剰余", progress-of(surplus) * 100, pct(progress-of(surplus)))
#plain-lines(17.78mm, 149.86mm, 304.8mm, (
  "・経過月数（" + pct(m / 12) + "）に対する進捗を確認する。",
  "・年間見通しは第3四半期に下方修正した内容から変更はなく、12月の賞与と年末の一時支出を織り込んでおります。",
), size: 12.5pt)
#pagebreak()
#header(str(nm.month) + "月の計画", subtitle: "単位：円")
#data-table(15.24mm, 49.53mm, (55.9mm, 40.6mm, 66.0mm), (
  ("", str(nm.month) + "月 予算", "備考"),
  ("収入", yen(income(next-budget)), "世帯主の給与・児童手当に加え、12月の賞与を見込む。"),
  ("支出", yen(expense(next-budget)), "年末の帰省・教育費・大型支出を見込み、平常月を上回る。"),
  ("　特別配当（帰省）", yen(70000), "年末年始の帰省"),
  ("　記念配当（クリスマス）", yen(15000), "子2名への贈り物"),
  ("剰余", yen(surplus(next-budget)), "貯蓄率" + pct(savings-rate(next-budget))),
), font: 11pt)
#bullets(189.23mm, 50.8mm, 134.62mm, (
  ("予定事項", "12月は賞与の計上と年末の一時支出。NISAの積立20,000円は継続し、自動車ローンの返済15,000円を予定。"),
), size: 12.5pt, title: "予定事項")
#pagebreak()
#header("参考資料：月次データとKPI")
#data-table(15.24mm, 40.64mm, (33.0mm, 38.1mm, 35.6mm, 33.0mm, 45.7mm), (
  ("月", "収入", "剰余", "貯蓄率", "純資産（月末）"),
  ..range(history.rows.len()).map(i => (
    history.rows.at(i),
    yen(history.income.at(i)),
    yen(history.surplus.at(i)),
    pct(share(history.surplus.at(i), history.income.at(i))),
    yen(history.net-assets.at(i)),
  )),
), font: 10pt)
#bullets(210.82mm, 43.18mm, 114.3mm, (
  ("貯蓄率 " + pct(savings-rate(cur)), "剰余÷収入。月次は入金タイミングで変動するため、3ヶ月平均でも確認する。"),
  ("流動性 " + num(liquidity, digits: 1) + "ヶ月", cash.label + "÷" + living.label + "の月平均（年累計）。"),
  (short-label(recurring) + "比率 " + pct(share(amount(cur, recurring), income(cur))), short-label(recurring) + "÷収入。安定性の指標。"),
  ("積立実行率 " + pct(share(saving.this-year.current, saving.this-year.monthly), digits: 0), "計画に対する実行額の割合。"),
), size: 11.5pt, title: "KPI（当月）")
