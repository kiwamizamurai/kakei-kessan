#import "/lib/report.typ": *
#import "/lib/returns.typ": *
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let (household, accounts, return-policy) = yaml("../profile.yaml")
#let (period, pl, other-comprehensive, bs, cf, saving, forecast, last-fiscal-year, basics, segment, history, monthly, returns) = data

#let y = period.year
#let q = period.quarter
#let (qm0, qm1) = quarter-months(q)
#let qn = quarter-name(q)
#let qy(year) = str(year) + "年 " + qn
#let ytd-span(year) = "自" + date-ja(year, 1, 1) + " 至" + date-ja(year, qm1, month-end(year, qm1))
#let q-span(year) = "自" + date-ja(year, qm0, 1) + " 至" + date-ja(year, qm1, month-end(year, qm1))

#let (income, expense, surplus, assets, liabilities, equity, savings-rate, account, of-role, net-cash-change, comprehensive, return-node, returned, payout) = book(accounts)

#let ytd = pl.ytd
#let ytd-ly = pl.ytd-last-year
#let fys = bs.fiscal-year-start

#show: report.with(footer: [#household.name（#household.code）　#(y)年 #(qn)決算短信])

#align(center, text(size: 15pt, weight: "bold")[#(y)年　#(qn)　決算短信〔家計基準〕])
#align(right)[#period.published]
*世　帯　名*　#household.name（#household.kind）#h(18mm)*コード番号*　#household.code\
*代　表　者*　（役職名）#household.representative-title　（氏名）#household.representative-name#h(8mm)*問合せ先責任者*　#household.contact　TEL #household.tel\
*年次報告書提出予定日*　#period.annual-report-due#h(18mm)*積立実行日*　#household.saving-day\
*特別配当支払開始予定日*　2026年12月28日（帰省）#h(8mm)*還元方針*　還元性向#pct(return-policy.payout-floor, digits: 0)以上\
決算補足説明資料作成の有無　：　有\
決算説明会開催の有無　　　：　有　（#(household.meeting)向け）
#align(right, text(size: 9.5pt)[（単位：円）])

#v(2mm)
#text(size: 11.5pt, weight: "bold")[1．#qy(y)の業績（#date-ja(y, 1, 1)〜#date-ja(y, qm1, month-end(y, qm1))）]

#text(weight: "bold")[（1）経営成績（累計）#h(1fr)（％表示は、対前年同期増減率）]
#grid-table((34mm, 24mm, 14mm, 24mm, 14mm, 24mm, 14mm),
  ("", "収入", "％", "支出", "％", "剰余（収入−支出）", "％"),
  (qy(y), income(ytd), rate(growth(income(ytd), income(ytd-ly))), expense(ytd), rate(growth(expense(ytd), expense(ytd-ly))), surplus(ytd), rate(growth(surplus(ytd), surplus(ytd-ly)))),
  (qy(y - 1), income(ytd-ly), NA, expense(ytd-ly), NA, surplus(ytd-ly), NA),
)
#let ci = comprehensive(ytd, other-comprehensive.ytd)
#let ci-ly = comprehensive(ytd-ly, other-comprehensive.ytd-last-year)
#text(size: 9.5pt)[（注）包括収支　#qy(y)　#yen(ci)円（#change(growth(ci, ci-ly))）　　#qy(y - 1)　#yen(ci-ly)円]
#grid-table((34mm, 55mm, 55mm),
  ("", "貯蓄率（剰余÷収入）", "1ヶ月当たり平均剰余"),
  (qy(y), pct(savings-rate(ytd)), yen(surplus(ytd) / qm1) + "円"),
  (qy(y - 1), pct(savings-rate(ytd-ly)), yen(surplus(ytd-ly) / qm1) + "円"),
)

#v(1mm)
#text(weight: "bold")[（2）財政状態]
#grid-table((34mm, 38mm, 38mm, 30mm),
  ("", "総資産", "純資産", "純資産比率"),
  (qy(y) + "末", assets(bs.current), equity(bs.current), pct(share(equity(bs.current), assets(bs.current)))),
  (str(y - 1) + "年 年度末", assets(fys), equity(fys), pct(share(equity(fys), assets(fys)))),
)
#text(size: 9.5pt)[（参考）現金及び預金等　#qy(y)末　#yen(of-role(bs.current, "cash"))円　　#(y - 1)年 年度末　#yen(of-role(fys, "cash"))円]

#let quarter-row(label, actual, total) = {
  let cells = range(4).map(i => actual.at(i, default: none))
  (label, ..cells, total)
}
#let ly-saving = saving.last-year.quarters
#let ty-saving = saving.this-year.quarters
#let rest = saving.this-year.plan - ty-saving.sum()
#v(2mm)
#text(size: 11.5pt, weight: "bold")[2．家族還元の状況]
#let this-quarters = returns.quarters.this-year
#let last-totals = return-totals(return-node, returns.quarters.last-year)
#let this-totals = return-totals(return-node, this-quarters)
#let this-rest = returns.plan - this-totals.sum()
#grid-table((36mm, 23mm, 23mm, 23mm, 23mm, 23mm),
  ("", ..range(1, 5).map(i => "第" + str(i) + "四半期"), "合計"),
  (str(y - 1) + "年", ..last-totals, last-totals.sum()),
  ..return-node.children.map(c => ("　" + short-label(c), ..range(4).map(i => this-quarters.at(c.key).at(i, default: "")), this-quarters.at(c.key).sum())),
  (str(y) + "年", ..range(4).map(i => this-totals.at(i, default: "")), this-totals.sum()),
  (str(y) + "年（予想）", ..range(4).map(i => if i < this-totals.len() { "" } else { this-rest / (4 - this-totals.len()) }), returns.plan),
)
#text(size: 9.5pt)[（注）累計の還元性向　#pct(payout(ytd))（前年同期 #pct(payout(ytd-ly))）。直近に公表されている還元方針からの修正の有無　：　無]

#let benefits = data.at("benefits", default: ())
#if benefits.len() > 0 [
  #v(2mm)
  #text(weight: "bold")[（参考）#benefit-name(return-node)（ふるさと納税の返礼品）の予定]
  #benefit-table(benefits)
  #text(size: 9.5pt)[（注）寄附額は支出に含めております。返礼品は現金ではないため、収入、還元額及び還元性向には含めておりません。]
]

#v(2mm)
#text(weight: "bold")[（参考）内部留保（積立）の状況]
#grid-table((30mm, 23mm, 23mm, 23mm, 23mm, 23mm),
  ("", ..range(1, 5).map(i => "第" + str(i) + "四半期"), "合計"),
  quarter-row(str(y - 1) + "年（月" + man(saving.last-year.monthly, digits: 0) + "万円）", ly-saving, ly-saving.sum()),
  quarter-row(str(y) + "年（月" + man(saving.this-year.monthly, digits: 0) + "万円）", ty-saving, none),
  (str(y) + "年（予想）", ..range(4).map(i => if i < ty-saving.len() { "" } else { rest / (4 - ty-saving.len()) }), saving.this-year.plan),
)
#text(size: 9.5pt)[（注）直近に公表されている積立計画からの修正の有無　：　無]

#let fc-surplus = forecast.income - forecast.expense
#let lfy-surplus = last-fiscal-year.income - last-fiscal-year.expense
#v(2mm)
#text(size: 11.5pt, weight: "bold")[3．#(y)年の年間見通し（#(y)年1月1日〜#(y)年12月31日）]
#align(right, text(size: 9.5pt)[（％表示は、対前年増減率）])
#grid-table((16mm, 22mm, 12mm, 22mm, 12mm, 22mm, 12mm, 22mm, 14mm),
  ("", "収入", "％", "支出", "％", "剰余", "％", "貯蓄率", ""),
  ("通期", forecast.income, rate(growth(forecast.income, last-fiscal-year.income)), forecast.expense, rate(growth(forecast.expense, last-fiscal-year.expense)), fc-surplus, rate(growth(fc-surplus, lfy-surplus)), pct(share(fc-surplus, forecast.income)), ""),
)
#text(size: 9.5pt)[（注）直近に公表されている年間見通しからの修正の有無　：　有]

#v(2mm)
#text(weight: "bold")[※　注記事項]
#pad(left: 4mm, text(size: 10pt)[
（1）当四半期における世帯構成の重要な変更　：　無\
（2）四半期財務諸表の作成に特有の会計処理の適用　：　有
])
#pad(left: 4mm, text(size: 9pt)[（注）詳細は、添付資料「2．四半期財務諸表及び主な注記（4）注記事項」をご覧ください。])
#pad(left: 4mm, text(size: 10pt)[
（3）会計方針の変更・会計上の見積りの変更・修正再表示\
　① 会計基準等の改正に伴う会計方針の変更　：　無　　② ①以外の会計方針の変更　：　無\
　③ 会計上の見積りの変更　：　無　　④ 修正再表示　：　無\
（4）世帯の基礎数値\
　① 世帯員数　#qy(y)末　#(basics.members.current)名（#(y - 1)年 年度末　#(basics.members.fiscal-year-start)名）\
　② 利用口座数（金融機関・証券）　#qy(y)末　#(basics.bank-accounts.current)口座（#(y - 1)年 年度末　#(basics.bank-accounts.fiscal-year-start)口座）\
　③ 1ヶ月当たり平均収入（累計）　#qy(y)　#yen(income(ytd) / qm1)円　　#qy(y - 1)　#yen(income(ytd-ly) / qm1)円
])
#text(size: 9.5pt)[※ #(qn)決算短信は、第三者によるレビューの対象外です。]
#text(size: 9.5pt, weight: "bold")[※ 業績予想の適切な利用に関する説明、その他特記事項]
#text(size: 9.5pt)[本資料に記載されている年間見通し等の将来に関する記述は、現時点で入手可能な情報に基づき作成したものであります。実際の結果は、今後様々な要因によって異なる結果となる場合があります。なお、見通しに関する事項につきましては、添付資料「1．経営成績等の概況（3）年間見通しなどの将来予測情報に関する説明」をご覧ください。]
#text(size: 9.5pt)[（決算補足説明資料の入手方法について）決算補足説明資料（決算説明資料）は、本短信と同時に開示しております。]

#pagebreak()
#set par(justify: true)

#text(size: 12pt, weight: "bold")[添付資料の目次]

1．経営成績等の概況 ……………………………………………………………………………………… 3\
　（1）当四半期の経営成績の概況 …………………………………………………………………… 3\
　（2）当四半期の財政状態の概況 …………………………………………………………………… 3\
　（3）年間見通しなどの将来予測情報に関する説明 ………………………………………………… 4\
2．四半期財務諸表及び主な注記 ……………………………………………………………………… 4\
　（1）四半期貸借対照表 ……………………………………………………………………………… 4\
　（2）四半期損益計算書及び四半期包括収支計算書 ……………………………………………… 4\
　（3）四半期キャッシュ・フロー計算書 …………………………………………………………… 5\
　（4）四半期財務諸表に関する注記事項 …………………………………………………………… 5\
　（セグメント情報等） ………………………………………………………………………………… 6\

#v(6mm)
#text(size: 12.5pt, weight: "bold")[1．経営成績等の概況]

#text(size: 11.5pt, weight: "bold")[（1）当四半期の経営成績の概況]

当#(qn)累計期間（#date-ja(y, 1, 1)〜#date-ja(y, qm1, month-end(y, qm1))）において、世帯主の給与は安定して推移し、6月に賞与を計上しました。物価の上昇が続くなか、子の教育費及び食費の増加により、生活費は前年同期を上回りました。児童手当は子2名分を各月計上しております。片働きのため、収入は世帯主の就業に集中する構造が続いております。

この結果、当#(qn)累計期間の収入は#yen(income(ytd))円、支出は#yen(expense(ytd))円、剰余（収入−支出）は#yen(surplus(ytd))円、貯蓄率は#pct(savings-rate(ytd))となりました。前年同期比では、収入は+2.6％、支出は+3.8％となり、支出の伸びが収入を上回ったため、剰余は△14.2％の減少であります。教育費と光熱・通信費の増加が主な要因であります。貯蓄率は5.4％と低い水準にあり、固定費の負担が大きい片働き世帯の家計構造を反映しております。

収入源別の内訳は、#join-ja(leaves(accounts.income).map(n => short-label(n) + yen(amount(ytd, n)) + "円"))であります。給与収入3,780,000円が収入の大半を占め、世帯主の給与に依存する構造であります。賞与750,000円は6月に計上し、児童手当180,000円は子2名分の給付であります。受取配当・利子等5,400円は投資有価証券（NISA）からのものであります。

支出の内訳は、#join-ja(accounts.expense.map(n => n.label + yen(amount(ytd, n)) + "円"))となりました。生活費2,707,400円のうち、家賃と教育費が固定的な負担の中心であります。家族還元487,000円は、外食及びこづかい、子の誕生日等の贈り物、並びに大型連休と夏季の帰省によるものであります。教育費は子の学習塾・習い事等で、前年同期から増加しました。税金・社会保険料は給与天引き分を含み、賞与月に増加しております。

#text(size: 11.5pt, weight: "bold")[（2）当四半期の財政状態の概況]

#text(weight: "bold")[① 資産、負債及び純資産の状況]

#let bc = bs.current
当#(qn)会計期間末における総資産は#yen(assets(bc))円となり、前年度末（#yen(assets(fys))円）と比較して#movement(diff(assets(bc), assets(fys)))となりました。負債は#yen(liabilities(bc))円、純資産は#yen(equity(bc))円（前年度末比#movement(diff(equity(bc), equity(fys)))）となり、純資産比率は#pct(share(equity(bc), assets(bc)))であります。資産は現金及び預金等1,826,500円と投資有価証券（NISA）1,056,000円から成り、負債は自動車ローン930,000円とカード未払金90,000円であります。純資産の増加269,000円は、累計剰余253,000円の計上と、投資有価証券の評価差額等の増加16,000円によるものであります。自動車ローンは毎月15,000円を返済しており、自宅は賃貸であります。

#text(weight: "bold")[② キャッシュ・フローの状況]

当#(qn)累計期間末における現金及び預金等の残高は#yen(of-role(bs.current, "cash"))円となりました。累計で、生活活動により228,000円の資金増加、投資活動により180,000円の資金減少（投資有価証券（NISA）への積立）、財務活動により135,000円の資金減少（自動車ローンの返済）となり、現金及び預金等は前年度末から87,000円減少しました。剰余の多くを積立と借入の返済に充てているためであります。

#text(size: 11.5pt, weight: "bold")[（3）年間見通しなどの将来予測情報に関する説明]

#(y)年の年間見通しにつきましては、期初に公表した内容を下方修正しております。第4四半期は12月の賞与の計上を見込む一方、冬期講習等の教育費と年末の帰省等の支出が期初の想定を上回る見込みであります。累計剰余の通期予想に対する進捗率は#pct(share(surplus(ytd), fc-surplus))であります。通期の収入は#yen(forecast.income)円、剰余は#yen(fc-surplus)円を見込んでおります。

#v(4mm)
#text(size: 12.5pt, weight: "bold")[2．四半期財務諸表及び主な注記]

#text(size: 11.5pt, weight: "bold")[（1）四半期貸借対照表]
#align(right, text(size: 9.5pt)[（単位：円）])
#let bs-cols = (fys, bs.current)
#statement(
  section-row("", "前年度末（" + date-ja(y - 1, 12, 31) + "）", "当四半期末（" + date-ja(y, qm1, month-end(y, qm1)) + "）"),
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
#text(size: 11.5pt, weight: "bold")[（2）四半期損益計算書及び四半期包括収支計算書]

#text(size: 11pt, weight: "bold")[四半期損益計算書]

#text(weight: "bold")[① #(qn)累計期間]
#align(right, text(size: 9.5pt)[（単位：円）])
#let pl-cols = (ytd-ly, ytd)
#statement(
  section-row("", "前年同期（" + ytd-span(y - 1) + "）", "当期（" + ytd-span(y) + "）"),
  section-row("収入の部", "", ""),
  ..account-lines(accounts.income, pl-cols),
  subtotal-row("　収入合計", ..pl-cols.map(income)),
  section-row("支出の部", "", ""),
  ..account-lines(accounts.expense, pl-cols),
  subtotal-row("　支出合計", ..pl-cols.map(expense)),
  total-row("剰余", ..pl-cols.map(surplus)),
)

#v(3mm)
#block(breakable: false)[
#text(weight: "bold")[② #(qn)会計期間]
#align(right, text(size: 9.5pt)[（単位：円）])
#let q-cols = (pl.quarter-last-year, pl.quarter)
#statement(
  section-row("", "前年同期（" + q-span(y - 1) + "）", "当期（" + q-span(y) + "）"),
  ..account-lines(accounts.income, q-cols, max-depth: 1),
  subtotal-row("　収入合計", ..q-cols.map(income)),
  ..account-lines(accounts.expense, q-cols, max-depth: 1),
  subtotal-row("　支出合計", ..q-cols.map(expense)),
  total-row("剰余", ..q-cols.map(surplus)),
)
]

#v(3mm)
#text(size: 11pt, weight: "bold")[四半期包括収支計算書]

#text(size: 10pt, weight: "bold")[#(qn)累計期間　（単位：円）]
#let oci = (other-comprehensive.ytd-last-year, other-comprehensive.ytd)
#statement(
  section-row("", "前年同期", "当期"),
  ..comprehensive-rows(accounts, pl-cols, oci),
)

#v(4mm)
#text(size: 11.5pt, weight: "bold")[（3）四半期キャッシュ・フロー計算書]

#text(size: 10pt, weight: "bold")[#(qn)累計期間　（単位：円）]
#let cf-cols = (cf.ytd-last-year, cf.ytd)
#let cf-surplus = pl-cols.map(surplus)
#let cf-change = cf-cols.zip(cf-surplus).map(((v, s)) => net-cash-change(v, s))
#statement(
  section-row("", "前年同期（" + ytd-span(y - 1) + "）", "当期（" + ytd-span(y) + "）"),
  ..cash-flow-rows(accounts, cf-cols, cf-surplus),
  line-item("現金及び預金等の増減額（△は減少）", ..cf-change),
  line-item("現金及び預金等の期首残高", ..cf-cols.map(v => v.opening)),
  total-row("現金及び預金等の四半期末残高", ..cf-cols.zip(cf-change).map(((v, c)) => v.opening + c)),
)

#v(4mm)
#text(size: 11.5pt, weight: "bold")[（4）四半期財務諸表に関する注記事項]

#text(weight: "bold")[（継続企業の前提に関する注記）]

該当事項はありません。

#text(weight: "bold")[（純資産の金額に著しい変動があった場合の注記）]

該当事項はありません。

#text(weight: "bold")[（四半期財務諸表の作成に特有の会計処理の適用）]

（税金費用の計算）　税金費用については、当年度の剰余に対する税効果適用後の実効税率を合理的に見積り、各四半期の剰余に当該見積実効税率を乗じて計算する方法を採用しております。なお、納付済みの源泉所得税及び予定納税額は、未収金又は未払金として処理しております。

#text(weight: "bold")[（世帯構成の変更）]

該当事項はありません。

#v(3mm)
#block(breakable: false)[
#text(size: 11.5pt, weight: "bold")[（セグメント情報等）]

#text(weight: "bold")[【セグメント情報】]

#let f-ly = segment-figures(accounts, segment, ytd-ly, "ytd-last-year")
#let f-cur = segment-figures(accounts, segment, ytd, "ytd")
#let common-labels = join-ja(f-cur.common.map(n => n.label))

#text(weight: "bold")[Ⅰ 前#(qn)累計期間（#ytd-span(y - 1)）]

#text(size: 10pt)[報告セグメントごとの収入及び剰余の金額に関する情報　（単位：円）]
#segment-table(accounts, ytd-ly, f-ly)
#text(size: 9pt)[（注）調整額は、セグメントに配分していない共通費（#common-labels）であります。前年同期の共通費は#yen(f-ly.adjust)円であり、セグメント剰余の合計#yen(f-ly.profit-total)円に当該調整額を加えた額が、四半期損益計算書の剰余#yen(surplus(ytd-ly))円と一致しております。]

#v(3mm)
#text(weight: "bold")[Ⅱ 当#(qn)累計期間（#ytd-span(y)）]

#text(size: 10pt)[報告セグメントごとの収入及び剰余の金額に関する情報　（単位：円）]
#segment-table(accounts, ytd, f-cur)
#text(size: 9pt)[（注）調整額#yen(f-cur.adjust)円は、セグメントに配分していない共通費（#join-ja(f-cur.common.map(n => n.label + yen(amount(ytd, n)) + "円"))）であります。セグメント剰余の合計#yen(f-cur.profit-total)円に調整額を加えた額が、四半期損益計算書の剰余#yen(surplus(ytd))円と一致しております。#if f-cur.allocated.len() > 0 [直接費は#join-ja(f-cur.allocated.map(n => n.label))を案件の稼働時間に基づき配分したものであります。]]
]
