#import "/lib/report.typ": *
#import "/lib/returns.typ": *
#import "/lib/chart.typ": return-chart, allocation-chart
#import "/lib/disclosure.typ": extra-indicator-rows, indicator-note
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let (household, accounts, return-policy) = yaml("../profile.yaml")
#let (period, filing, pl, other-comprehensive, bs, cf, history, segment, securities-detail, borrowings, details, equipment, equipment-plans) = data

#let y = period.year

#let (income, expense, surplus, assets, liabilities, equity, savings-rate, role, account, has, oci, comprehensive, cash-flow-groups, net-cash-change, return-node, returned, payout) = book(accounts)

#let cur = pl.current
#let prev = pl.previous
#let ocs = other-comprehensive
#let cash-node = role("cash")
#let living-node = role("living-cost")
#let liquidity(cash, living) = share(cash, living / 12)

#show: report.with(
  footer: [#household.name（#household.code）　#(y)年 有価証券報告書],
  margin: (x: 18mm, top: 15mm, bottom: 15mm),
  justify: true,
)

#align(center, text(size: 20pt, weight: "bold")[有価証券報告書])
#v(6mm)
#table(
  columns: (45mm, 125mm), stroke: none, inset: (x: 0pt, y: 2pt),
  ..(
    ("提出書類", "有価証券報告書"),
    ("根拠条文", filing.basis),
    ("提出先", household.meeting + "　御中"),
    ("提出日", period.submitted),
    ("事業年度", str(y) + "年（自　" + str(y) + "年1月1日　至　" + date-ja(y, 12, 31) + "）"),
    ("世帯名", household.name + "（" + household.kind + "）"),
    ("英訳名", household.english-name),
    ("代表者の役職氏名", household.representative-title + "　" + household.representative-name),
    ("本拠の所在の場所", household.address),
    ("電話番号", tel-paren(household.tel)),
    ("事務連絡者氏名", household.contact),
    ("縦覧に供する場所", filing.inspection-place),
  ).map(((k, v)) => (text(size: 11pt, strong("【" + k + "】")), text(size: 11pt, v))).flatten(),
)
#v(6mm)
#text(size: 14pt, weight: "bold")[第一部【家計情報】]

#h1[第1【家計の概況】]

#h2[1【主要な経営指標等の推移】]
#align(right, text(size: 9.5pt)[（単位：円）])
#let hy = history
#let hn = hy.years.len()
#let hcol(f) = range(hn).map(f)
#grid-table((52mm, ..hy.years.map(_ => 23.6mm)), size: 8.5pt,
  ("決算年月", ..hy.years.map(year => str(year) + "年12月")),
  ("収入", ..hy.income),
  ("剰余", ..hy.surplus),
  ("包括収支", ..hcol(i => hy.surplus.at(i) + hy.other-comprehensive.at(i))),
  ("純資産額", ..hy.net-assets),
  ("総資産額", ..hy.total-assets),
  ("純資産比率（％）", ..hcol(i => rate(share(hy.net-assets.at(i), hy.total-assets.at(i))))),
  ("貯蓄率（％）", ..hcol(i => rate(share(hy.surplus.at(i), hy.income.at(i))))),
  ..extra-indicator-rows(hy),
  ("生活費", ..hy.living-cost),
  ("家族還元額", ..return-totals(return-node, hy.return-by)),
  ("還元性向（％）", ..return-ratios(return-node, hy.return-by, hy.surplus).map(rate)),
  ("積立額", ..hy.saving),
  ..accounts.cash-flow.map(g => (g.label, ..hy.cash-flow.at(g.key))),
  ("現金及び預金等の期末残高", ..hy.cash-end),
  ("流動性（生活費の月数）", ..hcol(i => num(liquidity(hy.cash-end.at(i), hy.living-cost.at(i)), digits: 1))),
  ("世帯員数（名）", ..hy.members),
)
#text(size: 9pt)[（注）1．当家計は連結財務諸表に相当するものを作成しておりませんので、上記は世帯単体の指標であります。\
　　　2．貯蓄率は、剰余を収入で除して算出しております。\
　　　3．流動性は、現金及び預金等の期末残高を生活費の月平均で除して算出しております。#if has("vehicle") [\
　　　4．純資産額及び総資産額には、車両の見積時価を含めております。]]

#text(size: 9pt)[#indicator-note(hy)]

#h2[2【沿革】]

当家計は、個人事業主として独立したことを契機に、家計の財務状況を上場企業の開示水準で管理する体制の構築を目指し、月次決算の実施を開始しました。当家計設立以降の経緯は、次のとおりであります。

20○○年○月　個人事業主として開業。家計と事業の口座を分離\
20○○年○月　月次決算（短信様式）の運用を開始\
20○○年○月　NISA口座を開設し、積立（月額80,000円）を開始\
2025年○月　積立を月額100,000円へ増額。保有銘柄の入替を実施\
2026年○月　四半期決算（短信・説明資料）の運用を開始\
2027年○月　本有価証券報告書の提出を開始（当事業年度分より）

#h2[3【事業の内容】]

当家計は、世帯主によるソフトウェア開発受託を主たる事業としております。当家計の収入は、顧問・保守等の継続契約に基づく収入、開発案件ごとのスポット収入、及び保有する投資有価証券からの配当・利子等により構成されております。なお、当家計の報告セグメントは、収入源に基づく「継続契約」「スポット開発」「配当・利子等」の区分としております（詳細は第5【経理の状況】のセグメント情報をご参照ください）。

当事業年度の収入の構成は、次のとおりであります。

#let segs = leaves(accounts.income)
#grid-table((60mm, 30mm, 22mm, 30mm, 22mm),
  ("収入源", "前事業年度", "構成比", "当事業年度", "構成比"),
  ..segs.map(n => (n.label, amount(prev, n), pct(share(amount(prev, n), income(prev))), amount(cur, n), pct(share(amount(cur, n), income(cur))))),
  ("合計", income(prev), pct(1), income(cur), pct(1)),
)

支出は、住居費・食費・光熱・通信費等からなる生活費、外食・贈り物・旅行からなる家族還元、国民年金・国民健康保険・住民税等の税金・社会保険料、並びに外注費・ソフトウェア費等の事業経費により構成されております。余剰資金は、NISA口座における投資信託の積立により運用しております。

#h2[4【関係先の状況】]
#grid-table(numeric: false, (42mm, 42mm, 42mm, 44mm),
  ("区分", "名称", "関係の内容", "取引の状況"),
  ("主要な取引先", "A社", "顧問契約（SaaS運用支援）", "月額205,000円、当期収入2,415,000円"),
  ("主要な取引先", "B社", "保守契約（従量要素あり）", "月額85,000〜95,000円、当期収入1,075,000円"),
  ("金融機関", "○○銀行ほか", "預金・振込・カード決済", "利用口座数8口座"),
  ("証券会社", "○○証券", "NISA口座・投資信託の積立", "月額100,000円"),
)

#h2[5【世帯員の状況】]

当事業年度末における世帯員は1名であります。世帯主は、ソフトウェア開発受託事業に従事するとともに、家計の財務管理（月次決算の作成を含む）を兼務しております。なお、当家計においては、世帯員数の変動が収入及び支出の構造に重要な影響を与えるため、変動があった場合には注記することとしております。

#v(4mm)
#h1[第2【事業の状況】]

#h2[1【経営方針、経営環境及び対処すべき課題等】]

当家計の経営方針は、「継続契約による安定した収入基盤の上に、剰余を着実に積み上げ、純資産の拡大と生活の持続可能性を両立させること」であります。中期的な数値目標として、3ヶ年計画（2026年〜2028年）において、収入6,900,000円（2027年）・7,200,000円（2028年）、純資産5,600,000円（2027年末）・6,800,000円（2028年末）を掲げております。

経営環境につきましては、企業のIT投資需要は堅調である一方、食料品・エネルギーを中心とする物価上昇が継続しております。対処すべき課題として、（1）収入の契約集中度の低減、（2）単価改定の継続的な実現、（3）物価上昇に対する支出管理の高度化、（4）税金・社会保険料の増加への備え、を認識しております。各課題への対応は、本報告書「3【事業等のリスク】」及び四半期決算説明資料に記載の重点施策のとおりであります。

#h2[2【サステナビリティに関する考え方及び取組】]

当家計は、事業の継続が世帯主の健康と稼働に全面的に依存する構造であることを踏まえ、持続可能性の最重要要素を「健康の維持」と位置付けております。健康診断の年次受診、運動習慣の確保、過重な稼働の抑制を基本方針とし、医療・健康関連支出（当事業年度180,000円）を必要な投資として位置付けております。また、稼働不能時に備える流動性の確保（目標：生活費の6ヶ月分）及び保険の付保を進めております。環境面では、在宅勤務を基本とし、通勤に伴う排出の抑制に努めております。

#h2[3【事業等のリスク】]

当家計の財政状態、経営成績等に重要な影響を与える可能性があると認識している主要なリスクは、以下のとおりであります。発生可能性と影響は、当家計が当事業年度末現在において判断したものであります。

#grid-table(numeric: false, (34mm, 16mm, 56mm, 68mm), size: 8.5pt,
  ("リスク", "可能性", "影響", "主な対応"),
  ("収入の契約集中", "中", "上位2契約（A社・B社）が収入の53％。終了時は月額30万円程度の減収", "新規の継続契約の開拓、スポット案件の受注残の確保"),
  ("世帯主の健康", "低〜中", "稼働停止で事業収入がほぼゼロ。生活費は月26.2万円", "生活費6か月分の流動性、就業不能保険、年1回の健康診断"),
  ("物価上昇", "高", "食費は前年比5.9％増。生活費全体で年数万円の増加", "費目ごとの上限管理、固定費の年次見直し"),
  ("税金・社会保険料の増加", "高", "前年の収入増に連動し、翌年は月額8,000円程度の増加", "翌年の月次予算に織り込み"),
  ("投資有価証券の価格変動", "中", "当事業年度の評価差額等は△340,000円", "長期の積立を継続し、短期の売買判断は行わない"),
  ("車両の事故・故障・価値下落", "中", "修理・買替で数十万円の臨時支出。時価は年18万円程度下落", "車両保険の付保、買替資金の計画的な確保"),
  ("住居（賃貸）の更新・家賃改定", "中", "2027年8月に更新料85,000円。家賃改定で固定費が増加", "更新時期の予算化、近隣相場の確認"),
  ("自然災害", "低", "住居・車両・事業用機材の損壊、稼働停止", "家財・車両保険、データのクラウド保管、非常用資金"),
)

#h2[4【経営者による財政状態、経営成績及びキャッシュ・フローの状況の分析】]

#h3[（1）経営成績の分析]

当事業年度の収入は#yen(income(cur))円（前年比#change(growth(income(cur), income(prev)))）となりました。継続契約につきましては、A社（4月）及びB社（7月）の単価改定が寄与し、4,065,000円（同5.3％増）となりました。スポット開発につきましては、基幹システム改修等の検収が進み、2,449,000円（同10.1％増）となりました。支出は#yen(expense(cur))円（同#change(growth(expense(cur), expense(prev)))）となりました。生活費は3,146,000円（同1.5％減）、家族還元は660,000円（同18.9％増）となりました。事業経費は外注費の見直し等により865,000円（同9.9％減）となり、支出全体では減少しました。この結果、剰余は#yen(surplus(cur))円（同#change(growth(surplus(cur), surplus(prev)))）、貯蓄率は#pct(savings-rate(cur))（前事業年度#pct(savings-rate(prev))）となりました。

#let exp-leaves = leaves(accounts.expense).filter(n => amount(prev, n) != none or amount(cur, n) != none)
支出の費目別の増減は、次のとおりであります。

#grid-table((50mm, 30mm, 30mm, 30mm, 22mm), size: 9pt,
  ("費目", "前事業年度", "当事業年度", "増減", "増減率"),
  ..exp-leaves.map(n => (n.label, amount(prev, n), amount(cur, n), signed(diff(amount(cur, n), amount(prev, n))), signed-pct(growth(amount(cur, n), amount(prev, n))))),
  ("支出合計", expense(prev), expense(cur), signed(diff(expense(cur), expense(prev))), signed-pct(growth(expense(cur), expense(prev)))),
)

#h3[（2）財政状態の分析]

当事業年度末の総資産は#yen(assets(bs.current))円（前事業年度末比#yen(diff(assets(bs.current), assets(bs.previous)))円増）となりました。流動資産は1,876,300円となり、未収金の回収が進んだ一方で現金及び預金等が増加しました。投資有価証券は2,860,000円となり、積立による取得1,200,000円を主因として増加しました。#if has("vehicle") [車両は見積時価#yen(amount(bs.current, account("vehicle")))円（前事業年度末比#signed(diff(amount(bs.current, account("vehicle")), amount(bs.previous, account("vehicle"))))円）となりました。]負債は#yen(liabilities(bs.current))円と前事業年度末と同水準でありました。純資産は#yen(equity(bs.current))円（同#yen(diff(equity(bs.current), equity(bs.previous)))円増）となり、内訳は剰余の計上による増加#yen(surplus(cur))円と、#join-ja(oci-nodes(accounts).map(n => n.label + signed(ocs.current.at(n.key, default: 0)) + "円"))であります。純資産比率は#pct(share(equity(bs.current), assets(bs.current)))（前事業年度末#pct(share(equity(bs.previous), assets(bs.previous)))）となりました。

主要な指標は、次のとおりであります。

#grid-table((70mm, 40mm, 40mm),
  ("指標", "前事業年度", "当事業年度"),
  ("貯蓄率（剰余÷収入）", pct(savings-rate(prev)), pct(savings-rate(cur))),
  ("純資産比率（純資産÷総資産）", pct(share(equity(bs.previous), assets(bs.previous))), pct(share(equity(bs.current), assets(bs.current)))),
  ("流動性（生活費の月数）", num(liquidity(amount(bs.previous, cash-node), amount(prev, living-node)), digits: 1) + "ヶ月", num(liquidity(amount(bs.current, cash-node), amount(cur, living-node)), digits: 1) + "ヶ月"),
  ("積立額", hy.saving.at(-2), hy.saving.last()),
  ("積立の剰余に対する割合", pct(share(hy.saving.at(-2), surplus(prev))), pct(share(hy.saving.last(), surplus(cur)))),
)

#let cf-cols = (cf.previous, cf.current)
#let cf-surplus = (surplus(prev), surplus(cur))
#let cf-change = cf-cols.zip(cf-surplus).map(((v, s)) => net-cash-change(v, s))
#let cf-end = cf-cols.zip(cf-change).map(((v, c)) => v.opening + c)
#h3[（3）キャッシュ・フローの状況の分析]

当事業年度の生活活動によるキャッシュ・フローは#yen(cash-flow-groups(cf.current, surplus(cur)).at(0))円の資金増加となりました。剰余#yen(surplus(cur))円に加え、未収金の減少400,000円が寄与しました。投資活動によるキャッシュ・フローは、積立による投資有価証券の取得1,200,000円により、#yen(calc.abs(cash-flow-groups(cf.current, 0).at(1)))円の資金減少となりました。財務活動によるキャッシュ・フローは、借入金の返済により#yen(calc.abs(cash-flow-groups(cf.current, 0).at(2)))円の資金減少となりました。この結果、現金及び預金等の期末残高は#yen(cf-end.last())円（期首比#yen(cf-change.last())円増）となりました。流動性につきましては、生活費の月平均に対する現金及び預金等の割合は#num(liquidity(amount(bs.current, cash-node), amount(cur, living-node)), digits: 1)ヶ月分であり、目標とする6ヶ月分を上回り、特別配当の実施条件を充足しております。

#let cfg = cash-flow-groups(cf.current, surplus(cur))
生活活動により得た資金の使途は、次のとおりであります。

#grid-table((70mm, 40mm, 40mm),
  ("区分", "金額", "生活活動CFに対する割合"),
  (accounts.cash-flow.at(0).label, cfg.at(0), pct(1)),
  ..range(1, cfg.len()).map(i => (accounts.cash-flow.at(i).label, cfg.at(i), pct(share(-cfg.at(i), cfg.at(0))))),
  ("手元資金の増加", cfg.sum(), pct(share(cfg.sum(), cfg.at(0)))),
)

当事業年度の資金の源泉と使途は、次の図のとおりであります。

#let alloc = allocation(cash-flow-groups(cf.current, surplus(cur)), returned(cur))
#block(breakable: false, align(center, text(font: SANS, allocation-chart(160mm, 70mm, alloc.sources, alloc.uses))))

#h3[（4）資本の財源及び資金の流動性に係る情報]

当家計の資金需要は、生活費、税金・社会保険料及び事業経費の運転資金、家族還元、並びに積立による投資であります。これらは原則として事業収入により賄っており、借入金は150,000円と限定的であります。翌事業年度の積立は月額110,000円を計画しており、生活活動によるキャッシュ・フローの範囲内で実行可能と判断しております。

#h2[5【重要な契約等】]
#grid-table(numeric: false, (42mm, 42mm, 42mm, 44mm),
  ("契約先", "契約の内容", "月額", "契約期間・更新"),
  ("A社", "顧問契約（SaaS運用支援）", "205,000円", "1年・自動更新（次回改定交渉2027年4月）"),
  ("B社", "保守契約", "85,000〜95,000円", "1年・自動更新"),
  ("C社", "保守契約", "40,000円", "1年・自動更新"),
)

#h2[6【研究開発活動】]

当家計においては、研究開発活動に該当する活動はありません。なお、事業に関連する学習活動（書籍・セミナー等、当事業年度60,000円）を事業経費として計上しております。

#v(4mm)
#h1[第3【設備の状況】]

#h2[1【設備投資等の概要】]

#let acquired-now = equipment.filter(e => e.acquired.starts-with(str(y)))
当事業年度の設備投資は、#join-ja(acquired-now.map(e => e.name + yen(e.cost) + "円"))であり、いずれも自己資金により賄っております。当家計の会計処理においては、10万円以上で長期に使用する車両は見積時価により資産に計上し、事業用機材・家電・家具は取得時に費用処理しております。

#h2[2【主要な設備の状況】]
#align(right, text(size: 9.5pt)[（#date-ja(y, 12, 31)現在、単位：円）])
#grid-table((18mm, 41mm, 21mm, 22mm, 22mm, 13mm, 37mm), size: 8.5pt, aligns: (left, left, left, right, right, left, left),
  ("区分", "設備の内容", "取得年月", "取得価額", "期末評価額", "形態", "備考"),
  ..equipment.map(e => (
    e.category, e.name, e.acquired,
    if e.cost == none { NA } else { e.cost },
    if e.account == none { NA } else { amount(bs.current, account(e.account)) },
    e.form, e.note,
  )),
)
#text(size: 9pt)[（注）期末評価額は、貸借対照表に計上している設備の見積時価であります。「―」の設備は賃借又は取得時に費用処理したもので、貸借対照表には計上しておりません。]

#block(breakable: false)[
  #h2[3【設備の新設、除却等の計画】]
  #grid-table(numeric: false, (36mm, 22mm, 22mm, 40mm, 54mm), size: 8.5pt,
    ("計画", "予定時期", "予算", "資金", "備考"),
    ..equipment-plans.map(p => (p.name, p.timing, yen(p.budget) + "円", p.funding, p.note)),
  )
]

重要な設備の除却等の計画はありません。

#v(4mm)
#h1[第4【世帯の状況】]

#h2[1【家計元本の状況】]

当事業年度末の家計元本は2,000,000円であり、当事業年度中の増減はありません。家計元本は、家計の基礎となる元手として区分した金額であり、剰余の蓄積は繰越剰余金として区分しております。

#h2[2【家族還元政策】]

当家計は、世帯員への利益還元を剰余の使途の一つと位置付け、還元性向#pct(return-policy.payout-floor, digits: 0)以上を基本方針としております。還元性向は、家族還元額を還元前の剰余（剰余に家族還元額を加えた額）で除して算出しております。還元は、外食及びこづかいの普通配当、誕生日等の贈り物の記念配当、旅行及び帰省の特別配当により行います。普通配当と記念配当は毎月の予算の範囲内で実施し、特別配当は流動性が生活費の#num(return-policy.liquidity-floor, trim: true)ヶ月分以上であることを実施の条件としております。また、還元額は原則として前事業年度を下回らないこととしております（累進配当）。

当事業年度の還元額は#yen(returned(cur))円（前事業年度#yen(returned(prev))円）、還元性向は#pct(payout(cur))でありました。

#return-table(accounts, (prev, cur), ("前事業年度", "当事業年度"), equities: (equity(bs.previous), equity(bs.current)))

#block(breakable: false, align(center, text(font: SANS, return-chart(170mm, 75mm, hy.years.map(year => str(year) + "年"), return-series(return-node, hy.return-by), return-ratios(return-node, hy.return-by, hy.surplus)))))

#let benefits = data.at("benefits", default: ())
#if benefits.len() > 0 [
  #block(breakable: false)[
  （#benefit-name(return-node)）　当家計はふるさと納税を利用しており、当事業年度の寄附に対する返礼品は次のとおりであります。寄附額は支出に含めております。返礼品は現金ではないため、収入、還元額及び還元性向には含めておりません。
  #align(right, text(size: 9.5pt)[（単位：円）])
  #benefit-table(benefits)
  ]
]

（内部留保）　還元後の剰余は内部留保とし、その一部を月次の積立によりNISA口座で運用しております。当事業年度の積立は月額100,000円（年間1,200,000円）であり、翌事業年度は月額110,000円を計画しております。積立の実行にあたっては、生活活動によるキャッシュ・フローの範囲内であることを条件としております。最近5事業年度の積立の推移は、次のとおりであります。

#grid-table((40mm, ..hy.years.map(_ => 26mm)), size: 9pt,
  ("", ..hy.years.map(year => str(year) + "年")),
  ("積立額", ..hy.saving),
  ("剰余", ..hy.surplus),
  ("剰余に対する割合", ..hcol(i => pct(share(hy.saving.at(i), hy.surplus.at(i))))),
)

#h2[3【ガバナンスの状況等】]

当家計の意思決定は、世帯主が月次で開催する世帯会議（自己確認の場）において行っております。財務報告に係る内部統制として、（1）収入・支出は口座及びカードの明細と月次で照合すること、（2）月次決算は翌月10日までに締めること、（3）四半期ごとに短信及び説明資料を作成し、計画との差異を分析すること、（4）年次で本報告書を作成すること、を手続として定めております。

#grid-table(numeric: false, (50mm, 22mm, 102mm), size: 9pt,
  ("手続", "頻度", "内容"),
  ("口座・カード明細との照合", "毎月", "全口座とカードの明細を家計の記録と突き合わせる"),
  ("月次決算", "毎月10日まで", "月次決算短信と説明資料を作成し、予算との差異を確認する"),
  ("四半期レビュー", "四半期", "計画との差異を分析し、翌四半期の重点施策を決める"),
  ("資産の評価", "四半期", "投資有価証券の時価と、車両の中古車相場を確認する"),
  ("保険・契約の見直し", "年1回", "保険、通信、サブスクリプション、賃貸契約を見直す"),
  ("年次報告", "年1回", "本報告書を作成し、翌年の予算と積立計画を決める"),
)

なお、当家計は単一の意思決定者による運営であり、相互牽制が働きにくい構造であることを認識し、記録の保存と定期的な振り返りにより補完しております。

#v(4mm)
#pagebreak(weak: true)
#h1[第5【経理の状況】]

#h2[1【財務諸表等】]

#text(size: 11.5pt, weight: "bold")[（1）【貸借対照表】]
#align(right, text(size: 9.5pt)[（単位：円）])
#let bs-cols = (bs.previous, bs.current)
#let valuation = role("valuation")
#let retained = role("retained-earnings")
#let oci-keys = oci-nodes(accounts).map(n => n.key)
#let earned = accounts.equity.filter(n => n.key not in oci-keys)
#statement(
  section-row("", "前事業年度（" + date-ja(y - 1, 12, 31) + "）", "当事業年度（" + date-ja(y, 12, 31) + "）"),
  section-row("資産の部", "", ""),
  ..grouped-lines(accounts.assets, bs-cols),
  total-row("資産合計", ..bs-cols.map(assets)),
  section-row("負債の部", "", ""),
  ..account-lines(accounts.liabilities, bs-cols),
  subtotal-row("　負債合計", ..bs-cols.map(liabilities)),
  section-row("純資産の部", "", ""),
  ..account-lines(earned, bs-cols),
  subtotal-row("　純資産合計（剰余部分）", ..bs-cols.map(v => sum-of(v, earned))),
  ..account-lines(oci-nodes(accounts), bs-cols),
  subtotal-row("　純資産合計", ..bs-cols.map(equity)),
  total-row("負債純資産合計", ..bs-cols.map(v => liabilities(v) + equity(v))),
)

#v(3mm)
#text(size: 11.5pt, weight: "bold")[（2）【損益計算書】]
#align(right, text(size: 9.5pt)[（単位：円）])
#let pl-cols = (prev, cur)
#statement(
  section-row("", "前事業年度（" + str(y - 1) + "年）", "当事業年度（" + str(y) + "年）"),
  section-row("収入の部", "", ""),
  ..account-lines(accounts.income, pl-cols),
  subtotal-row("　収入合計", ..pl-cols.map(income)),
  section-row("支出の部", "", ""),
  ..account-lines(accounts.expense, pl-cols),
  subtotal-row("　支出合計", ..pl-cols.map(expense)),
  total-row("剰余", ..pl-cols.map(surplus)),
)

#v(3mm)
#text(size: 11.5pt, weight: "bold")[（3）【包括収支計算書】]
#align(right, text(size: 9.5pt)[（単位：円）])
#let oci-cols = (ocs.previous, ocs.current)
#statement(
  section-row("", "前事業年度", "当事業年度"),
  ..comprehensive-rows(accounts, pl-cols, oci-cols),
)

#v(3mm)
#text(size: 11.5pt, weight: "bold")[（4）【純資産変動計算書】]

#let eq-nodes = accounts.equity
#let eq-movement(n) = if n.key == retained.key { surplus(cur) } else { NA }

#text(size: 10pt, weight: "bold")[当事業年度（#(y)年）　（単位：円）]
#grid-table((34mm, ..eq-nodes.map(_ => 1fr), 26mm), size: 8.5pt,
  ("", ..eq-nodes.map(n => n.label), "純資産合計"),
  ("当期首残高", ..eq-nodes.map(n => amount(bs.previous, n)), equity(bs.previous)),
  ("当期変動額", ..eq-nodes.map(_ => ""), ""),
  ("　剰余", ..eq-nodes.map(eq-movement), surplus(cur)),
  ..oci-nodes(accounts).map(o => ("　" + o.label + "の変動", ..eq-nodes.map(n => if n.key == o.key { ocs.current.at(o.key, default: 0) } else { NA }), ocs.current.at(o.key, default: 0))),
  ("　当期変動額合計", ..eq-nodes.map(n => dash-if-zero(diff(amount(bs.current, n), amount(bs.previous, n)))), diff(equity(bs.current), equity(bs.previous))),
  ("当期末残高", ..eq-nodes.map(n => amount(bs.current, n)), equity(bs.current)),
)

#v(3mm)
#text(size: 11.5pt, weight: "bold")[（5）【キャッシュ・フロー計算書】]
#align(right, text(size: 9.5pt)[（単位：円）])
#statement(
  section-row("", "前事業年度（" + str(y - 1) + "年）", "当事業年度（" + str(y) + "年）"),
  ..cash-flow-rows(accounts, cf-cols, cf-surplus),
  line-item("現金及び預金等の増減額（△は減少）", ..cf-change),
  line-item("現金及び預金等の期首残高", ..cf-cols.map(v => v.opening)),
  total-row("現金及び預金等の期末残高", ..cf-end),
)
#text(size: 9pt)[（注）前事業年度の投資活動には、保有銘柄の入替に伴う売却400,000円が含まれております。]

#h2[【注記事項】]

#h3[（重要な会計方針）]

1．有価証券の評価基準及び評価方法　投資有価証券は時価により評価し、評価差額は全部純資産直入法により処理しております。

2．収入の計上基準　事業収入は、役務の提供及び検収の完了した時点で計上しております。継続契約については、契約期間に応じて計上しております。

3．支出の計上基準　生活費及び事業経費は、発生主義により計上しております。カード決済による支出は、利用日に計上し、未払分をカード未払金として負債に計上しております。

4．固定資産の評価　車両は、中古車相場等に基づく見積時価により評価し、評価差額は固定資産評価差額として純資産に直接計上しております。事業用機材・家電・家具は、取得時に費用として処理しております。

5．税金・社会保険料の処理　税金費用については、当事業年度の剰余に対する実効税率を合理的に見積り計上する方法を採用しております。

#h3[（会計方針の変更）]

該当事項はありません。

#h3[（未適用の会計処理）]

該当事項はありません。

#h3[（貸借対照表関係）]

#if has("vehicle") [車両の見積時価は#yen(amount(bs.current, account("vehicle")))円であり、同額を固定資産評価差額として計上しております。]投資有価証券の内訳は、投資信託（国内外株式インデックス等）2,860,000円であります。取得原価は3,335,000円であり、評価差額等△475,000円との差額が貸借対照表計上額となっております。

#h3[（金融商品関係）]

金融商品の時価等に関する事項　現金及び預金等、未収金、カード未払金及び借入金は短期間で決済されるため、時価は帳簿価額と近似しております。投資有価証券の時価は、取引金融機関から提示された価格によっております。

#h3[（セグメント情報等）]

#let seg = segment-figures(accounts, segment, cur, "current")
#text(size: 10pt)[当事業年度（#(y)年）　報告セグメントごとの収入及び剰余の金額に関する情報　（単位：円）]
#segment-table(accounts, cur, seg)
#text(size: 9pt)[（注）調整額#yen(seg.adjust)円は、セグメントに配分していない共通費（#join-ja(seg.common.map(n => n.label + yen(amount(cur, n)) + "円"))）であります。#if seg.allocated.len() > 0 [直接費は#join-ja(seg.allocated.map(n => n.label))を案件の稼働時間に基づき配分したものであります。]]

#h3[（後発事象）]

該当事項はありません。

#text(size: 11.5pt, weight: "bold")[（6）【附属明細表】]

#text(weight: "bold")[【有価証券明細表】　（単位：円）]
#grid-table((50mm, 40mm, 40mm, 40mm),
  ("区分", "取得原価", "評価差額等", "貸借対照表計上額"),
  ..securities-detail.map(s => (s.name, s.cost, s.valuation, s.cost + s.valuation)),
)

#text(weight: "bold")[【有形固定資産等明細表】　（単位：円）]
#let revalued = equipment.filter(e => e.account != none).map(e => account(e.account))
#grid-table((40mm, 26mm, 26mm, 26mm, 26mm, 26mm), size: 9pt,
  ("資産の種類", "当期首残高", "当期増加額", "当期減少額", "評価差額", "当期末残高"),
  ..revalued.map(n => (n.label, amount(bs.previous, n), 0, 0, signed(diff(amount(bs.current, n), amount(bs.previous, n))), amount(bs.current, n))),
)

#text(weight: "bold")[【借入金等明細表】　（単位：円）]
#grid-table((34mm, 34mm, 34mm, 34mm, 34mm),
  ("区分", "当期首残高", "当期末残高", "平均利率", "返済期限"),
  ..borrowings.map(b => (b.name, b.opening, b.closing, if b.rate == none { NA } else { pct(b.rate, digits: 2) }, b.due)),
)

#v(3mm)
#text(size: 11.5pt, weight: "bold")[（7）【主な資産及び負債の内容】]

#for (key, rows) in details [
  #let node = account(key)
  #let total = rows.map(r => r.amount).sum()
  #if total != amount(bs.current, node) { panic(node.label + "の明細の合計 " + str(total) + " が貸借対照表の " + str(amount(bs.current, node)) + " と一致しません") }
  #text(weight: "bold")[【#node.label】　（単位：円）]
  #grid-table((110mm, 60mm), size: 9pt,
    ("内訳", "金額"),
    ..rows.map(r => (r.name, r.amount)),
    ("合計", total),
  )
]

#v(4mm)
#pagebreak()
#h1[第6【世帯の事務の概要】]

月次決算は翌月10日までに締め、四半期決算短信及び説明資料を作成しております。年次決算については、本報告書を翌年2月に世帯会議へ提出しております。記録は電子データにより保存しております。

#h1[第7【世帯の参考情報】]

1【親族等の情報】　該当事項はありません。

2【その他の参考情報】　当事業年度の開始日から本報告書提出日までの間に提出した月次・四半期決算短信及び説明資料は、別途保存しております。

#h1[第二部【保証等の情報】]

該当事項はありません。
