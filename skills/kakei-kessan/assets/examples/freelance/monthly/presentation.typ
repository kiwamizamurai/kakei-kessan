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
  "3.　収入の内訳（契約別・案件別）",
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
#header("ハイライト：剰余19.6万円、受注残115万円を確保")
#kpi(15.24mm, 40.64mm, 99.06mm, "当月剰余", yen(surplus(cur)), "円",
  "前月比 " + signed-pct(growth(surplus(cur), surplus(prev))) + "　予算比 " + pct(share(surplus(cur), surplus(budget))))
#kpi(119.89mm, 40.64mm, 99.06mm, "貯蓄率", rate(savings-rate(cur)), "％",
  "前月 " + pct(savings-rate(prev)) + "　予算 " + pct(savings-rate(budget)))
#kpi(224.54mm, 40.64mm, 99.06mm, "純資産", yen(equity(bs.current)), "円",
  "前月比 " + signed(diff(equity(bs.current), equity(bs.previous))) + "円")
#bullets(17.78mm, 91.44mm, 304.8mm, (
  ("収入は継続契約が安定", "A社20.5万円・B社9.5万円・C社4万円の月額が土台。スポットは基幹改修の追加作業7万円と小口2件15万円。"),
  ("支出は家族還元と生活費の抑制が効いた", "記念配当のない月で、家族還元は前月比△10,000円。食費も自炊比率の上昇で△4,000円。"),
  ("受注残は115万円", "基幹改修の残70万円（1月検収）と予約管理システム45万円（12月着手）。翌期の収入基盤は確保できている。"),
), size: 13.5pt)
#pagebreak()
#header("前回の宿題への回答：3件とも達成")
#data-table(15.24mm, 45.72mm, (91.4mm, 60.9mm, 101.6mm, 54.1mm), (
  ("10月度で掲げた宿題", "目標", "11月度の結果", "判定"),
  ("食費を抑える（外食を除く）", "月5万円以内", yen(amount(cur, role("living-cost").children.at(1))) + "円", "達成"),
  ("基幹改修の追加作業を検収する", "11月中", "70,000円を検収", "達成"),
  ("流動性を積み増す", "生活費の6ヶ月分", num(liquidity, digits: 1) + "ヶ月分", "達成"),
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
  ("支出の収入比は" + pct(expense-ratio(cur)) + "へ低下",
    "前月" + pct(expense-ratio(prev)) + "から" + num((expense-ratio(prev) - expense-ratio(cur)) * 100, digits: 1) + "pt改善。固定費は計画どおりで、変動費の抑制がそのまま剰余に効いた。"),
), size: 13pt)
#pagebreak()
#let d-income = diff(income(cur), income(prev))
#let d-expense = diff(expense(prev), expense(cur))
#let income-step = if d-income >= 0 { "収入の増加" } else { "収入の減少" }
#let expense-step = if d-expense >= 0 { "支出の減少" } else { "支出の増加" }
#header("剰余の増減要因（前月比）")
#place(dx: 17.78mm, dy: 44.45mm, bridge-chart(193.04mm, 100mm, bridge-items(accounts, prev, cur, "前月剰余", "当月剰余"), cat-size: 9pt))
#bullets(218.44mm, 46.99mm, 106.68mm, (
  (income-step + " " + signed(d-income) + "円", "継続+5,000円（B社の従量分）、スポット△2,000円、配当・利子等+200円。ほぼ横ばい。"),
  (expense-step + " " + signed(d-expense) + "円", "家族還元△10,000円（記念配当△8,000円、普通配当△2,000円）、生活費△9,000円（食費△4,000円、その他生活費△3,000円、光熱・通信△2,000円）、事業経費△5,000円（外注の時期ずれ）、税社保+900円。"),
), size: 12pt, title: "増減の内訳")
#pagebreak()
#let clients = (
  recurring: (
    ("A社（顧問）", 205000, 205000, "月額固定。次回改定交渉は2027年4月"),
    ("B社（保守・従量）", 90000, 95000, "チケット数に応じ±5,000の変動"),
    ("C社（保守）", 40000, 40000, "10月に範囲見直し済み"),
  ),
  spot: (
    ("基幹改修・追加作業", none, 70000, "本体の残検収70万円は2027年1月"),
    ("小口案件", 222000, 150000, "当月は2件を検収"),
  ),
)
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
#header("収入の内訳：契約別・案件別", subtitle: "単位：円")
#data-table(15.24mm, 49.53mm, (38.1mm, 61.0mm, 35.6mm, 35.6mm, 137.9mm), (
  ("区分", "内訳", "前月", "当月", "コメント"),
  ..income-rows,
), font: 11pt)
#place(dx: 17.78mm, dy: 135.89mm, column-chart(193.04mm, 45.72mm, history.labels,
  leaves(accounts.income).enumerate().map(((i, n)) => (name: short-label(n), color: SERIES.at(calc.rem(i, SERIES.len())), values: history.income-by.at(n.key))),
  stacked: true, y-label: "万円", cat-size: 9pt, faded: range(history.labels.len() - 1)))
#side-note(218.44mm, 139.7mm, 106.68mm, "受注残（11月末）", ("・基幹改修の残り 700,000円（1月検収）", "・予約管理システム 450,000円（12月着手）"), size: 12pt)
#pagebreak()
#let expense-cols = (prev, budget, cur)
#let expense-notes = (
  housing: "家賃85,000円＋共益費5,000円",
  food: "自炊・食材のみ。外食は家族還元に計上",
  utilities: "電気9,800／ガス4,200／水道3,600／携帯2,980／光回線5,480／端末分割8,000／サブスク等6,940",
  other-living: "日用品18,000／衣料12,000／医療9,000／交通11,000",
  family-return: "外食19,000／こづかい・娯楽17,000",
  tax: "国民年金17,510／国保18,390／住民税10,000",
  business-expense: "外注20,000（デザイン）／SaaS等25,000／その他10,000",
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
#header("支出の明細：生活費23.0万円と家族還元3.6万円", subtitle: "単位：円")
#data-table(15.24mm, 49.53mm, (43.2mm, 30.5mm, 30.5mm, 30.5mm, 173.5mm), (
  ("費目", "前月", "予算", "当月", "明細・コメント"),
  ..expense-rows,
), font: 10.5pt, highlight: 3)
#pagebreak()
#header("家族還元の状況：年累計" + man(returned(ytd)) + "万円、流動性の条件を充足", subtitle: "直近12ヶ月")
#return-panel(return-node, history.labels, history.return-by, history.surplus, return-policy, payout(ytd), liquidity, cat-size: 9pt, ratio-labels: false)
#bullets(216mm, 88mm, 108mm, (
  ("年累計の還元性向は" + pct(payout(ytd)), "月次は旅行の有無で振れるため、判定は年累計で行う。年間の予定は" + yen(returns.plan) + "円。"),
  ("年末の特別配当を実施", "流動性が6ヶ月分に届いたため、12月の帰省・年末旅行は予定どおり。"),
  ("当月は" + man(returned(cur)) + "万円", "外食とこづかいの普通配当のみ。"),
), size: 11.5pt)
#pagebreak()
#header("固定費の指標：月額は" + man(fixed-cost-summary(fixed-costs).end) + "万円、年初から" + man(fixed-cost-summary(fixed-costs).start - fixed-cost-summary(fixed-costs).end) + "万円減", subtitle: "毎月定額で支払う契約。グラフは月額の増減の内訳")
#fixed-cost-panel(fixed-costs)
#pagebreak()
#for c in data.at("counts", default: ()) [
  #header(c.label + "：増減を回数と単価に分ける", subtitle: "当月と前年同月の比較")
  #volume-price-slide(c)
  #pagebreak()
]
#header("月次推移：収入は微増基調、剰余は下期に拡大")
#place(dx: 17.78mm, dy: 45.72mm, combo-chart(193.04mm, 86.11mm, history.labels,
  (name: "収入（左軸）", color: ACCENT, values: history.income),
  (name: "剰余（右軸）", color: INK, values: history.surplus),
  y-label: "収入（万円）", y2-label: "剰余（万円）", faded: range(history.labels.len() - 1)))
#bullets(218.44mm, 48.26mm, 106.68mm, (
  ("収入（棒）", "51.5万円→56.3万円へ緩やかに増加。単価改定の効果が下期に出ている。"),
  ("剰余（折れ線）", "上期は月5万円前後。7月以降は検収の集中と支出抑制で拡大し、11月は19.6万円。"),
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
#header("財政状態：純資産" + man(equity(bs.current)) + "万円、剰余の積み上げで増加", subtitle: "単位：円")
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
  (securities.label + "の増加" + yen(diff(amount(bs.current, securities), amount(bs.previous, securities))) + "円",
    "積立" + yen(saving.this-year.current) + "円と評価" + signed(other-comprehensive.current.at(valuation.key, default: 0)) + "円。"),
), size: 12.5pt)
#pagebreak()
#let cf-notes = (
  receivable-change: "月末検収分の未収",
  payable-change: "カード未払金の減少",
  investing: "NISA積立（月額10万円）",
  financing: "その他財務活動",
)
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
#header("年間計画の進捗：着地見込みは通期予想どおり", subtitle: "単位：円、累計は1〜" + str(m) + "月")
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
  "・経過月数（" + pct(m / 12) + "）に対し、収入・支出・剰余はいずれも計画線上で推移。",
), size: 12.5pt)
#place(dx: 17.78mm, dy: 160mm, text(size: 12.5pt, weight: "bold", fill: INK)[・通期予想の修正は行わない。])
#pagebreak()
#header(str(nm.month) + "月の計画：年末支出15万円を織り込み済み", subtitle: "単位：円")
#data-table(15.24mm, 49.53mm, (55.9mm, 40.6mm, 66.0mm), (
  ("", str(nm.month) + "月 予算", "備考"),
  ("収入", yen(income(next-budget)), "継続34万円＋スポット20.7万円＋配当等"),
  ("支出", yen(expense(next-budget)), "年末一時支出を含む"),
  ("　年払い保険料", yen(60000), "12月27日 引落予定"),
  ("　ふるさと納税", yen(50000), "12月20日までに実行"),
  ("　特別配当（帰省）", yen(40000), "12月28日〜1月3日"),
  ("剰余", yen(surplus(next-budget)), "貯蓄率" + pct(savings-rate(next-budget))),
), font: 11pt)
#bullets(189.23mm, 50.8mm, 134.62mm, (
  ("個人向け国債（1月発行分）", "12月7日〜30日の募集期間内に30万円を申込予定。"),
  ("新規案件の着手", "予約管理システム（受注45万円）の開発を開始。基幹改修の残検収（70万円・1月）に向けた準備も進める。"),
  ("NISA年内枠の確認", "成長投資枠の残額を確認し、年内に消化する。"),
  ("年次決算の準備", "年間データの整理と、年次報告書（有報様式）の作成に着手。"),
), size: 12.5pt, title: "予定事項（日付入り）")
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
  ("流動性 " + num(liquidity, digits: 1) + "ヶ月", cash.label + "÷" + living.label + "の月平均（年累計）。目標6ヶ月。"),
  (short-label(recurring) + "比率 " + pct(share(amount(cur, recurring), income(cur))), short-label(recurring) + "÷収入。安定性の指標。"),
  ("積立実行率 " + pct(share(saving.this-year.current, saving.this-year.monthly), digits: 0), "計画どおり月" + man(saving.this-year.monthly, digits: 0) + "万円を実行。"),
), size: 11.5pt, title: "KPI（当月）")
