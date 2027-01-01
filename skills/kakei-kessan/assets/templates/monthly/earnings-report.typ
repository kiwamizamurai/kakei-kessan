#import "/lib/report.typ": *
#import "/lib/returns.typ": *
#import "/lib/disclosure.typ": one-off-note
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let profile = yaml("../profile.yaml")
#let (household, accounts) = profile
#let return-policy = profile.at("return-policy", default: none)
#let has-policy = return-policy != none and "payout-floor" in return-policy and "liquidity-floor" in return-policy
#let (period, pl, other-comprehensive, bs, cf, saving, forecast, last-fiscal-year, basics, segment, history) = data

#let y = period.year
#let m = period.month
#let recorded = period.at("months", default: m)
#let pm = shift-month(y, m, -1)
#let ym(year, month) = str(year) + "年 " + str(month) + "月"

#let (income, expense, surplus, assets, liabilities, equity, savings-rate, account, has, of-role, net-cash-change, comprehensive, return-node, returned, payout) = book(accounts)
#let has-returns = return-node != none and "children" in return-node
#let returns = data.at("returns", default: (:))

#let cur = pl.current
#let prev = pl.previous
#let ytd = pl.ytd
#let ytd-ly = pl.ytd-last-year
#let ly = pl.last-year
#let budget = pl.budget

#show: report.with(footer: [#household.name（#household.code）　#(y)年#(m)月度 月次決算短信])

#align(center, text(size: 15pt, weight: "bold")[#(y)年 #(m)月度　月次決算短信〔家計基準〕])
#align(right)[#period.published]
*世　帯　名*　#household.name（#household.kind）#h(18mm)*コード番号*　#household.code\
*代　表　者*　（役職名）#household.representative-title　（氏名）#household.representative-name#h(8mm)*問合せ先責任者*　#household.contact　TEL #household.tel\
*年次報告書提出予定日*　#period.annual-report-due#h(18mm)*積立実行日*　#household.saving-day\
#if has-returns [*特別配当支払開始予定日*　〔日付〕（〔旅行・帰省などの内容〕）#if has-policy [#h(8mm)*還元方針*　還元性向#pct(return-policy.payout-floor, digits: 0)以上]#linebreak()]
決算補足説明資料作成の有無　：　有\
決算説明会開催の有無　　　：　有　（#(household.meeting)向け）
#align(right, text(size: 9.5pt)[（単位：円）])

#v(2mm)
#text(size: 11.5pt, weight: "bold")[1．#(y)年#(m)月度の業績]

#text(weight: "bold")[（1）経営成績（当月）#h(1fr)（％表示は、対前年同月増減率）]
#grid-table((34mm, 24mm, 14mm, 24mm, 14mm, 24mm, 14mm),
  ("", "収入", "％", "支出", "％", "剰余（収入−支出）", "％"),
  (ym(y, m), income(cur), rate(growth(income(cur), income(ly))), expense(cur), rate(growth(expense(cur), expense(ly))), surplus(cur), rate(growth(surplus(cur), surplus(ly)))),
  (ym(y - 1, m), income(ly), NA, expense(ly), NA, surplus(ly), NA),
)
#text(size: 9.5pt)[（注）当月予算：収入#yen(income(budget))円、支出#yen(expense(budget))円、剰余#yen(surplus(budget))円（剰余の予算比#pct(share(surplus(cur), surplus(budget)))）。包括収支（当月）　#yen(comprehensive(cur, other-comprehensive.current))円]
#one-off-note(data.at("one-offs", default: ()), surplus(cur))
#grid-table((34mm, 38mm, 38mm, 38mm),
  ("", "当月", "前月", "前年同月"),
  ("貯蓄率（剰余÷収入）", pct(savings-rate(cur)), pct(savings-rate(prev)), pct(savings-rate(ly))),
)

#text(weight: "bold")[（2）経営成績（年累計：1月〜#(m)月）#h(1fr)（％表示は、対前年同期増減率）]
#grid-table((34mm, 24mm, 14mm, 24mm, 14mm, 24mm, 14mm),
  ("", "収入", "％", "支出", "％", "剰余", "％"),
  (str(y) + "年 累計", income(ytd), rate(growth(income(ytd), income(ytd-ly))), expense(ytd), rate(growth(expense(ytd), expense(ytd-ly))), surplus(ytd), rate(growth(surplus(ytd), surplus(ytd-ly)))),
  (str(y - 1) + "年 累計", income(ytd-ly), NA, expense(ytd-ly), NA, surplus(ytd-ly), NA),
)
#text(size: 9.5pt)[（注）包括収支（年累計）　#(y)年　#yen(comprehensive(ytd, other-comprehensive.ytd))円　　#(y - 1)年　#yen(comprehensive(ytd-ly, other-comprehensive.ytd-last-year))円]

#text(weight: "bold")[（3）財政状態]
#grid-table((34mm, 38mm, 38mm, 30mm),
  ("", "総資産", "純資産", "純資産比率"),
  (ym(y, m) + "末", assets(bs.current), equity(bs.current), pct(share(equity(bs.current), assets(bs.current)))),
  (ym(pm.year, pm.month) + "末", assets(bs.previous), equity(bs.previous), pct(share(equity(bs.previous), assets(bs.previous)))),
  (str(y - 1) + "年 年度末", assets(bs.fiscal-year-start), equity(bs.fiscal-year-start), pct(share(equity(bs.fiscal-year-start), assets(bs.fiscal-year-start)))),
)
#text(size: 9.5pt)[（参考）現金及び預金等　#ym(y, m)末　#yen(of-role(bs.current, "cash"))円　　#ym(pm.year, pm.month)末　#yen(of-role(bs.previous, "cash"))円]

#v(2mm)
#if has-returns [
  #text(size: 11.5pt, weight: "bold")[2．家族還元の状況]
  #return-table(accounts, (cur, prev, ytd), (str(m) + "月", str(pm.month) + "月", str(y) + "年 累計"))
  #text(size: 9.5pt)[（注）#if "plan" in returns [年間の家族還元（予想）#yen(returns.plan)円#if "last-year-total" in returns [（前年 #yen(returns.last-year-total)円）]。]直近に公表されている還元方針からの修正の有無　：　無]

  #v(2mm)
  #text(weight: "bold")[（参考）内部留保（積立）の状況]
] else [
  #text(size: 11.5pt, weight: "bold")[2．積立の状況]
]
#grid-table((30mm, 28mm, 28mm, 28mm, 28mm),
  ("", "月額", "当月実行額", "年累計", "年間（予想）"),
  (str(y) + "年", saving.this-year.monthly, saving.this-year.current, saving.this-year.ytd, saving.this-year.plan),
  (str(y - 1) + "年", saving.last-year.monthly, saving.last-year.current, saving.last-year.ytd, saving.last-year.plan),
)
#text(size: 9.5pt)[（注）直近に公表されている積立計画からの修正の有無　：　無]

#let fc-surplus = forecast.income - forecast.expense
#let lfy-surplus = last-fiscal-year.income - last-fiscal-year.expense
#v(2mm)
#block(breakable: false)[
#text(size: 11.5pt, weight: "bold")[3．#(y)年の年間見通し（#(y)年1月1日〜#(y)年12月31日）]
#align(right, text(size: 9.5pt)[（％表示は、対前年増減率。年累計の進捗率：収入#pct(share(income(ytd), forecast.income))、剰余#pct(share(surplus(ytd), fc-surplus))）])
#grid-table((16mm, 22mm, 12mm, 22mm, 12mm, 22mm, 12mm, 22mm, 14mm),
  ("", "収入", "％", "支出", "％", "剰余", "％", "貯蓄率", ""),
  ("通期", forecast.income, rate(growth(forecast.income, last-fiscal-year.income)), forecast.expense, rate(growth(forecast.expense, last-fiscal-year.expense)), fc-surplus, rate(growth(fc-surplus, lfy-surplus)), pct(share(fc-surplus, forecast.income)), ""),
)
#text(size: 9.5pt)[（注）直近に公表されている年間見通しからの修正の有無　：　無]
]

#v(2mm)
#text(weight: "bold")[※　注記事項]
#pad(left: 4mm, text(size: 10pt)[
（1）当月における世帯構成の重要な変更　：　無\
（2）月次財務諸表の作成に特有の会計処理の適用　：　有
])
#pad(left: 4mm, text(size: 9pt)[（注）詳細は、添付資料「2．月次財務諸表及び主な注記（4）注記事項」をご覧ください。])
#pad(left: 4mm, text(size: 10pt)[
（3）会計方針の変更・会計上の見積りの変更・修正再表示\
　① 会計基準等の改正に伴う会計方針の変更　：　無　　② ①以外の会計方針の変更　：　無\
　③ 会計上の見積りの変更　：　無　　④ 修正再表示　：　無\
（4）世帯の基礎数値\
　① 世帯員数　#ym(y, m)末　#(basics.members.current)名（#(y - 1)年 年度末　#(basics.members.fiscal-year-start)名）\
　② 利用口座数（金融機関・証券）　#ym(y, m)末　#(basics.bank-accounts.current)口座（#(y - 1)年 年度末　#(basics.bank-accounts.fiscal-year-start)口座）\
　③ 1ヶ月当たり平均収入（年累計）　#(y)年　#yen(income(ytd) / recorded)円　　#(y - 1)年　#yen(income(ytd-ly) / recorded)円
])
#text(size: 9.5pt)[※ 月次決算短信は、第三者によるレビューの対象外です。]
#text(size: 9.5pt, weight: "bold")[※ 業績予想の適切な利用に関する説明、その他特記事項]
#text(size: 9.5pt)[本資料に記載されている年間見通し等の将来に関する記述は、現時点で入手可能な情報に基づき作成したものであります。実際の結果は、今後様々な要因によって異なる結果となる場合があります。なお、見通しに関する事項につきましては、添付資料「1．経営成績等の概況（3）年間見通しなどの将来予測情報に関する説明」をご覧ください。]
#text(size: 9.5pt)[（決算補足説明資料の入手方法について）決算補足説明資料（決算説明資料）は、本短信と同時に開示しております。]

#pagebreak()
#set par(justify: true)
#let page-of(target) = context locate(target).page()

#text(size: 12pt, weight: "bold")[添付資料の目次]

1．経営成績等の概況 ……………………………………… #page-of(<sec-overview>)\
　（1）当月の経営成績の概況 ……………………………… #page-of(<sec-results>)\
　（2）当月の財政状態の概況 ……………………………… #page-of(<sec-position>)\
　（3）年間見通しなどの将来予測情報に関する説明 ……… #page-of(<sec-forecast>)\
2．月次財務諸表及び主な注記 ……………………………… #page-of(<sec-statements>)\
　（1）月次貸借対照表 ……………………………………… #page-of(<sec-bs>)\
　（2）月次損益計算書及び月次包括収支計算書 …………… #page-of(<sec-pl>)\
　（3）月次キャッシュ・フロー計算書 ……………………… #page-of(<sec-cf>)\
　（4）月次財務諸表に関する注記事項 ……………………… #page-of(<sec-notes>)\
　（セグメント情報等） ……………………………………… #page-of(<sec-segment>)

#v(6mm)
#text(size: 12.5pt, weight: "bold")[1．経営成績等の概況] <sec-overview>

#text(size: 11.5pt, weight: "bold")[（1）当月の経営成績の概況] <sec-results>

〔当月の家計を取り巻く状況（物価や収入環境など、収支に影響した事情）を書きます。〕

この結果、当月の収入は#yen(income(cur))円、支出は#yen(expense(cur))円、剰余は#yen(surplus(cur))円、貯蓄率は#pct(savings-rate(cur))となりました。〔前年同月比・予算比と、増減の主な要因を記載します。〕

収入源別の内訳は、#join-ja(leaves(accounts.income).map(n => short-label(n) + yen(amount(cur, n)) + "円"))であります。〔区分ごとの状況を記載します。〕

支出の内訳は、#join-ja(accounts.expense.map(n => n.label + yen(amount(cur, n)) + "円"))となりました。〔予算差や増減の理由を記載します。〕

#text(size: 11.5pt, weight: "bold")[（2）当月の財政状態の概況] <sec-position>

#text(weight: "bold")[① 資産、負債及び純資産の状況]

#let bc = bs.current
#let bp = bs.previous
#let bs-change(n) = diff(amount(bc, n), amount(bp, n))
当月末における総資産は#yen(assets(bc))円となり、前月末（#yen(assets(bp))円）と比較して#movement(diff(assets(bc), assets(bp)))となりました。負債は#yen(liabilities(bc))円、純資産は#yen(equity(bc))円（前月末比#movement(diff(equity(bc), equity(bp)))）となり、純資産比率は#pct(share(equity(bc), assets(bc)))であります。〔現金・投資有価証券・借入など、資産・負債・純資産の増減要因を記載します。〕

#text(weight: "bold")[② キャッシュ・フローの状況]

当月末における現金及び預金等の残高は#yen(of-role(bc, "cash"))円となりました。〔生活活動・投資活動・財務活動の各キャッシュ・フローの金額とその要因を記載します。〕

#text(size: 11.5pt, weight: "bold")[（3）年間見通しなどの将来予測情報に関する説明] <sec-forecast>

#(y)年の年間見通しにつきましては、〔期初に公表した内容からの修正の有無と、残る月の前提を記載します。〕年累計剰余の通期予想に対する進捗率は#pct(share(surplus(ytd), fc-surplus))であります。通期の収入は#yen(forecast.income)円、剰余は#yen(fc-surplus)円を見込んでおります。

#v(4mm)
#text(size: 12.5pt, weight: "bold")[2．月次財務諸表及び主な注記] <sec-statements>

#text(size: 11.5pt, weight: "bold")[（1）月次貸借対照表] <sec-bs>
#align(right, text(size: 9.5pt)[（単位：円）])
#let bs-cols = (bs.previous, bs.current)
#statement(
  section-row("", "前月末（" + str(pm.year) + "年" + str(pm.month) + "月" + str(month-end(pm.year, pm.month)) + "日）", "当月末（" + str(y) + "年" + str(m) + "月" + str(month-end(y, m)) + "日）"),
  section-row("資産の部", "", ""),
  ..grouped-lines(accounts.assets, bs-cols),
  total-row("資産合計", ..bs-cols.map(assets)),
  section-row("負債の部", "", ""),
  ..account-lines(accounts.liabilities, bs-cols),
  subtotal-row("　負債合計", ..bs-cols.map(liabilities)),
  section-row("純資産の部", "", ""),
  ..account-lines(accounts.equity, bs-cols),
  subtotal-row("　純資産合計", ..bs-cols.map(equity)),
  total-row("負債純資産合計", ..bs-cols.map(v => liabilities(v) + equity(v))),
)

#v(4mm)
#text(size: 11.5pt, weight: "bold")[（2）月次損益計算書及び月次包括収支計算書] <sec-pl>

#text(size: 11pt, weight: "bold")[月次損益計算書]

#text(weight: "bold")[① 当月　（単位：円）]
#let pl-cols = (prev, cur)
#statement(
  section-row("", "前月（" + str(pm.year) + "年" + str(pm.month) + "月）", "当月（" + str(y) + "年" + str(m) + "月）"),
  section-row("収入の部", "", ""),
  ..account-lines(accounts.income, pl-cols),
  subtotal-row("　収入合計", ..pl-cols.map(income)),
  section-row("支出の部", "", ""),
  ..account-lines(accounts.expense, pl-cols),
  subtotal-row("　支出合計", ..pl-cols.map(expense)),
  total-row("剰余", ..pl-cols.map(surplus)),
)

#v(3mm)
#text(weight: "bold")[② 年累計（1月〜#(m)月）　（単位：円）]
#let ytd-cols = (ytd-ly, ytd)
#statement(
  section-row("", "前年同期", "当期"),
  ..account-lines(accounts.income, ytd-cols),
  subtotal-row("　収入合計", ..ytd-cols.map(income)),
  ..account-lines(accounts.expense, ytd-cols),
  subtotal-row("　支出合計", ..ytd-cols.map(expense)),
  total-row("剰余", ..ytd-cols.map(surplus)),
)

#v(3mm)
#text(size: 11pt, weight: "bold")[月次包括収支計算書]

#text(size: 10pt, weight: "bold")[当月　（単位：円）]
#let oci = (other-comprehensive.previous, other-comprehensive.current)
#statement(
  section-row("", "前月", "当月"),
  ..comprehensive-rows(accounts, pl-cols, oci),
)

#v(4mm)
#text(size: 11.5pt, weight: "bold")[（3）月次キャッシュ・フロー計算書] <sec-cf>

#text(size: 10pt, weight: "bold")[当月　（単位：円）]
#let cf-cols = (cf.previous, cf.current)
#let cf-surplus = pl-cols.map(surplus)
#let cf-change = cf-cols.zip(cf-surplus).map(((v, s)) => net-cash-change(v, s))
#statement(
  section-row("", "前月（" + str(pm.year) + "年" + str(pm.month) + "月）", "当月（" + str(y) + "年" + str(m) + "月）"),
  ..cash-flow-rows(accounts, cf-cols, cf-surplus),
  line-item("現金及び預金等の増減額（△は減少）", ..cf-change),
  line-item("現金及び預金等の月初残高", ..cf-cols.map(v => v.opening)),
  total-row("現金及び預金等の月末残高", ..cf-cols.zip(cf-change).map(((v, c)) => v.opening + c)),
)

#v(4mm)
#text(size: 11.5pt, weight: "bold")[（4）月次財務諸表に関する注記事項] <sec-notes>

#text(weight: "bold")[（継続企業の前提に関する注記）]

該当事項はありません。

#text(weight: "bold")[（純資産の金額に著しい変動があった場合の注記）]

該当事項はありません。

#text(weight: "bold")[（月次財務諸表の作成に特有の会計処理の適用）]

（税金費用の計算）　税金費用については、当年度の剰余に対する実効税率を合理的に見積り、各月の剰余に当該見積実効税率を乗じて計算する方法を採用しております。なお、納付済みの源泉所得税及び予定納税額は、未収金又は未払金として処理しております。

#text(weight: "bold")[（世帯構成の変更）]

該当事項はありません。

#v(3mm)
#text(size: 11.5pt, weight: "bold")[（セグメント情報等）] <sec-segment>

#text(weight: "bold")[【セグメント情報】]

#let seg = segment-figures(accounts, segment, cur, "current")
#let seg-prev = segment-figures(accounts, segment, prev, "previous")
#text(size: 10pt)[当月（#(y)年#(m)月）　報告セグメントごとの収入及び剰余の金額に関する情報　（単位：円）]
#segment-table(accounts, cur, seg)
#text(size: 9pt)[（注）調整額#yen(seg.adjust)円は、セグメントに配分していない共通費（#join-ja(seg.common.map(n => n.label + yen(amount(cur, n)) + "円"))）であります。セグメント剰余の合計#yen(seg.profit-total)円に調整額を加えた額が、月次損益計算書の剰余#yen(surplus(cur))円と一致しております。#if seg.allocated.len() > 0 [直接費は#join-ja(seg.allocated.map(n => n.label))を案件の稼働時間に基づき配分したものであります。]前月（#(pm.month)月）のセグメント剰余は、#seg-prev.segments.zip(seg-prev.profit).map(((s, p)) => short-label(s) + yen(p) + "円").join("、")、計#yen(seg-prev.profit-total)円であり、共通費#yen(seg-prev.adjust)円を調整した剰余は#yen(surplus(prev))円であります。]
