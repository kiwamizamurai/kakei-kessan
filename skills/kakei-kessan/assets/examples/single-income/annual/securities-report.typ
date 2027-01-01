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

当家計は、世帯主が結婚し子をもうけたことを機に、一方の収入で世帯を支える家計の状況を点検する目的で、暦年単位の決算の作成を始めたものであります。世帯主の給与を主たる収入とし、児童手当を受けながら、教育費・住居費を賄いつつ、投資有価証券（つみたてNISA）への積立を続けております。

2019年○月　世帯主が結婚し、現在の賃貸住宅で世帯を開始\
2021年○月　第一子が誕生し、配偶者が育児に専念（2024年に第二子が誕生）\
2026年1月　本決算の作成を開始

#h2[3【事業の内容】]

当家計の主たる収入源は、世帯主の勤務先からの給与及び賞与であります。これに加え、子の養育に対する児童手当、並びに投資有価証券（つみたてNISA）からの受取配当・利子等があります。配偶者は家事及び育児に従事しており、収入はありません。報告セグメントは、収入の末端区分である給与、賞与、児童手当、受取配当・利子等としております。詳細は第5【経理の状況】のセグメント情報をご参照ください。

当事業年度の収入の構成は、次のとおりであります。

#let segs = leaves(accounts.income)
#grid-table((60mm, 30mm, 22mm, 30mm, 22mm),
  ("収入源", "前事業年度", "構成比", "当事業年度", "構成比"),
  ..segs.map(n => (n.label, amount(prev, n), pct(share(amount(prev, n), income(prev))), amount(cur, n), pct(share(amount(cur, n), income(cur))))),
  ("合計", income(prev), pct(1), income(cur), pct(1)),
)

当家計の支出は、家賃・食費・水道光熱費・教育費等の生活費、外食・贈り物・帰省等の家族還元、保険料、並びに税金・社会保険料から成ります。生活費が支出の大半を占め、うち家賃及び教育費が固定的な負担の中心であります。余剰資金は、生活防衛資金として現金及び預金等で一定額を確保したうえで、子の教育資金の準備を兼ねて投資有価証券（つみたてNISA）への長期・積立・分散による運用に充てております。

#h2[4【関係先の状況】]
#grid-table(numeric: false, (42mm, 42mm, 42mm, 44mm),
  ("区分", "名称", "関係の内容", "取引の状況"),
  ("主要な取引先", "勤務先（○○株式会社）", "世帯主の給与及び賞与の支払元", "毎月の給与及び年2回の賞与"),
  ("金融機関", "○○銀行ほか", "給与振込・生活資金の預入・自動車ローン", "普通預金・定期預金・自動車ローン"),
  ("証券会社", "○○証券", "投資有価証券の取引", "つみたてNISAによる投資信託の積立"),
)

#h2[5【世帯員の状況】]

当家計の世帯員は、世帯主、配偶者及び子2名の計4名であります。世帯主が唯一の収入の担い手であり、配偶者が家計の財務管理及び育児を担っております。片働きのため、収入は世帯主の就業に全面的に依存しております。なお、当家計においては、世帯員数の変動が収入及び支出の構造に重要な影響を与えるため、変動があった場合には注記することとしております。

#v(4mm)
#h1[第2【事業の状況】]

#h2[1【経営方針、経営環境及び対処すべき課題等】]

当家計の経営方針は、世帯主の給与を安定的な収入基盤とし、支出を収入の範囲内に抑えることで継続的に剰余を計上することにあります。家族との時間に充てる支出は家族還元として生活費と区分し、方針を定めて実施します。計上した剰余は、自動車ローンの計画的な返済と、子の教育資金を兼ねた投資有価証券（つみたてNISA）への積立に配分し、純資産の着実な積み上げを図ります。中期的には、3ヶ年で純資産を一層高めるとともに、生活費の数か月分を上回る流動性を維持することを目標としております。

経営環境としては、世帯主の給与は小幅な上昇にとどまる見込みである一方、食料・エネルギーを中心とする物価の上昇と、子の成長に伴う教育費の増加が続いており、生活費への影響が課題であります。また、収入が世帯主の給与に集中していることも、片働き世帯として対処すべき最大の課題であります。各課題への対応は、本報告書「3【事業等のリスク】」のとおりであります。

#h2[2【サステナビリティに関する考え方及び取組】]

当家計の持続可能性は、唯一の収入の担い手である世帯主の就業の継続に依存しております。そのため、世帯主の健康の維持を最優先とし、稼働不能時に備えて生活費の数か月分を目安とする流動性を現金及び預金等で確保するとともに、医療保険、就業不能保険及び死亡保障に加入しております。投資有価証券は長期保有を前提とし、短期の市況変動による取崩しを行わない方針であります。

#h2[3【事業等のリスク】]

当家計の財政状態、経営成績等に重要な影響を与える可能性があると認識している主要なリスクは、以下のとおりであります。発生可能性と影響は、当家計が当事業年度末現在において判断したものであります。

#grid-table(numeric: false, (34mm, 16mm, 56mm, 68mm), size: 8.5pt,
  ("リスク", "可能性", "影響", "主な対応"),
  ("収入の世帯主への集中", "中", "休職・離職により収入が途絶え、生活費の支弁と返済・積立の継続が困難となる", "生活費の数か月分の流動性確保、就業不能・死亡保障への加入"),
  ("物価上昇・教育費の増加", "高", "生活費が増加し、剰余及び貯蓄率が低下する", "食費・固定費の定期的な見直し、教育資金の計画的な積立"),
  ("投資有価証券の価格変動", "中", "評価差額等が変動し、純資産が減少する", "長期・積立・分散による運用の継続、短期の売買判断を行わない"),
)

#h2[4【経営者による財政状態、経営成績及びキャッシュ・フローの状況の分析】]

#h3[（1）経営成績の分析]

当事業年度の収入は#yen(income(cur))円（前年比#change(growth(income(cur), income(prev)))）、支出は#yen(expense(cur))円（同#change(growth(expense(cur), expense(prev)))）となりました。この結果、剰余は#yen(surplus(cur))円（同#change(growth(surplus(cur), surplus(prev)))）、貯蓄率は#pct(savings-rate(cur))（前事業年度#pct(savings-rate(prev))）となりました。収入は、世帯主の昇給及び賞与の増加により給与が前事業年度から増加したことが主因であります。支出は、物価の上昇と子の教育費の増加を背景に生活費が3,808,900円（同2.4％増）となり、家族還元は665,000円（同5.2％増）、収入の増加に伴い税金・社会保険料も増加しました。

#let exp-leaves = leaves(accounts.expense).filter(n => amount(prev, n) != none or amount(cur, n) != none)
支出の費目別の増減は、次のとおりであります。

#grid-table((50mm, 30mm, 30mm, 30mm, 22mm), size: 9pt,
  ("費目", "前事業年度", "当事業年度", "増減", "増減率"),
  ..exp-leaves.map(n => (n.label, amount(prev, n), amount(cur, n), signed(diff(amount(cur, n), amount(prev, n))), signed-pct(growth(amount(cur, n), amount(prev, n))))),
  ("支出合計", expense(prev), expense(cur), signed(diff(expense(cur), expense(prev))), signed-pct(growth(expense(cur), expense(prev)))),
)

#h3[（2）財政状態の分析]

当事業年度末の総資産は#yen(assets(bs.current))円（前事業年度末比#signed(diff(assets(bs.current), assets(bs.previous)))円）となりました。#if has("vehicle") [車両は見積時価#yen(amount(bs.current, account("vehicle")))円（前事業年度末比#signed(diff(amount(bs.current, account("vehicle")), amount(bs.previous, account("vehicle"))))円）となりました。]負債は#yen(liabilities(bs.current))円、純資産は#yen(equity(bs.current))円（同#signed(diff(equity(bs.current), equity(bs.previous)))円）となり、内訳は剰余の計上による増加#yen(surplus(cur))円と、#join-ja(oci-nodes(accounts).map(n => n.label + signed(ocs.current.at(n.key, default: 0)) + "円"))であります。純資産比率は#pct(share(equity(bs.current), assets(bs.current)))（前事業年度末#pct(share(equity(bs.previous), assets(bs.previous)))）となりました。資産の増加は、剰余の計上に伴う現金及び預金等の増加と、つみたてNISAによる投資有価証券の積立及び評価差額等によるものであります。負債は、自動車ローンの計画的な返済により減少しました。当家計は賃貸住宅に居住しており、見積時価で資産に計上する有形固定資産を保有していないため、純資産は現金及び預金等と投資有価証券を中心に構成されております。この結果、純資産比率は前事業年度末から改善しております。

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

当事業年度の生活活動によるキャッシュ・フローは#yen(cash-flow-groups(cf.current, surplus(cur)).at(0))円、投資活動によるキャッシュ・フローは#yen(cash-flow-groups(cf.current, 0).at(1))円、財務活動によるキャッシュ・フローは#yen(cash-flow-groups(cf.current, 0).at(2))円となりました。この結果、現金及び預金等の期末残高は#yen(cf-end.last())円（期首比#signed(cf-change.last())円）となりました。流動性につきましては、生活費の月平均に対する現金及び預金等の割合は#num(liquidity(amount(bs.current, cash-node), amount(cur, living-node)), digits: 1)ヶ月分であります。生活活動によるキャッシュ・フローは剰余の計上により安定的にプラスを確保しており、その範囲内で投資活動（つみたてNISAへの積立）及び財務活動（自動車ローンの返済）を行っております。手元資金を取り崩すことなく積立と返済を両立できております。流動性につきましては、生活費の6ヶ月分以上を目安としており、特別配当の実施条件を充足しております。

#let cfg = cash-flow-groups(cf.current, surplus(cur))
#block(breakable: false)[
生活活動により得た資金の使途は、次のとおりであります。

#grid-table((70mm, 40mm, 40mm),
  ("区分", "金額", "生活活動CFに対する割合"),
  (accounts.cash-flow.at(0).label, cfg.at(0), pct(1)),
  ..range(1, cfg.len()).map(i => (accounts.cash-flow.at(i).label, cfg.at(i), pct(share(-cfg.at(i), cfg.at(0))))),
  ("手元資金の増加", cfg.sum(), pct(share(cfg.sum(), cfg.at(0)))),
)
]

当事業年度の資金の源泉と使途は、次の図のとおりであります。

#let alloc = allocation(cash-flow-groups(cf.current, surplus(cur)), returned(cur))
#block(breakable: false, align(center, text(font: SANS, allocation-chart(160mm, 84mm, alloc.sources, alloc.uses))))
#v(6mm)

#h3[（4）資本の財源及び資金の流動性に係る情報]

当家計の資金需要は、生活費・税金・社会保険料等の日常の支出、家族還元、並びに積立による投資であります。これらは原則として収入により賄っております。借入は、自動車の取得に係る自動車ローンのみであり、約定に従い毎月返済しております。翌事業年度は、投資有価証券への積立を月額20,000円から25,000円に増額することを検討しており、いずれも生活活動によるキャッシュ・フローの範囲内で実行する方針であります。

#h2[5【重要な契約等】]
#grid-table(numeric: false, (42mm, 42mm, 42mm, 44mm),
  ("契約先", "契約の内容", "月額", "契約期間・更新"),
  ("○○不動産（賃貸人）", "賃貸住宅 2LDK の居住用賃貸借", "95,000円", "2年ごと更新"),
  ("○○銀行", "自動車の取得に係る自動車ローン", "約15,000円", "2024年○月〜2029年。固定金利"),
)

#h2[6【研究開発活動】]

当家計においては、研究開発活動に該当する活動はありません。なお、子の教育及び世帯主の業務に関連する学習は継続しておりますが、これらに要した費用は生活費（教育費等）の一部として費用処理しております。

#v(4mm)
#h1[第3【設備の状況】]

#h2[1【設備投資等の概要】]

#let acquired-now = equipment.filter(e => e.acquired.starts-with(str(y)))
当事業年度の設備投資は、#if acquired-now.len() > 0 [#join-ja(acquired-now.map(e => e.name + yen(e.cost) + "円"))であり、いずれも自己資金により賄っております] else [ありません]。当家計は賃貸住宅に居住しており、見積時価で資産に計上する有形固定資産を保有しておりません。自動車はローンにより取得し、家電・パソコン等とともに取得時に全額を費用として処理しております。

#block(breakable: false)[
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
]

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

当事業年度末の家計元本は1,000,000円であり、当事業年度中の増減はありません。家計元本は、家計の基礎となる元手として区分した金額であり、剰余の蓄積は繰越剰余金として区分しております。

#h2[2【家族還元政策】]

当家計は、世帯員への利益還元を剰余の使途の一つと位置付け、還元性向#pct(return-policy.payout-floor, digits: 0)以上を基本方針としております。還元性向は、家族還元額を還元前の剰余（剰余に家族還元額を加えた額）で除して算出しております。還元は、外食及びこづかいの普通配当、子の誕生日やクリスマス等の贈り物の記念配当、帰省及び家族旅行の特別配当により行います。普通配当と記念配当は毎月の予算の範囲内で実施し、特別配当は流動性が生活費の#num(return-policy.liquidity-floor, trim: true)ヶ月分以上であることを実施の条件としております。収入が世帯主の給与に集中しているため、この条件を下回る場合は特別配当を見送ります。また、還元額は原則として前事業年度を下回らないこととしております（累進配当）。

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

（内部留保）　還元後の剰余は内部留保とし、その一部を月次の積立によりつみたてNISAで運用しております。積立の実行にあたっては、生活活動によるキャッシュ・フローの範囲内であることを条件としております。当事業年度の積立額（投資有価証券の取得額）は240,000円であり、翌事業年度は年額300,000円への増額を計画しております。最近の積立の推移は、次のとおりであります。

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
  ("資産の評価", "四半期", "投資有価証券（つみたてNISA）の時価を確認する"),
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

#h2[【注記事項】]

#h3[（重要な会計方針）]

1．有価証券の評価基準及び評価方法　投資有価証券は時価により評価し、評価差額は全部純資産直入法により処理しております。

2．収入の計上基準　給与及び賞与は、支給を受けた時点で計上しております。児童手当は、支給月に計上しております。受取配当・利子等は、受領した時点で計上しております。

3．支出の計上基準　生活費は、発生主義により計上しております。カード決済による支出は、利用日に計上し、未払分をカード未払金として負債に計上しております。

4．資産の費用処理　自動車、家電・パソコン等の器具備品は、取得時に全額を費用として処理しております。見積時価で資産に計上する有形固定資産は保有しておりません。

5．税金・社会保険料の処理　税金費用については、当事業年度の剰余に対する実効税率を合理的に見積り計上する方法を採用しております。

#h3[（会計方針の変更）]

該当事項はありません。

#h3[（未適用の会計処理）]

該当事項はありません。

#h3[（貸借対照表関係）]

#if has("vehicle") [車両の見積時価は#yen(amount(bs.current, account("vehicle")))円であり、同額を固定資産評価差額として計上しております。]投資有価証券の貸借対照表計上額は#yen(amount(bs.current, role("investments")))円であります。その内訳は、投資信託（つみたてNISA・全世界株式インデックス）であり、取得原価1,080,000円に評価差額等43,000円を加えたものであります。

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
#h1[第6【世帯の事務の概要】]

月次決算は翌月10日までに締め、四半期決算短信及び説明資料を作成しております。年次決算については、本報告書を翌年2月に世帯会議へ提出しております。記録は電子データにより保存しております。

#h1[第7【世帯の参考情報】]

1【親族等の情報】　該当事項はありません。

2【その他の参考情報】　当事業年度の開始日から本報告書提出日までの間に提出した月次・四半期決算短信及び説明資料は、別途保存しております。

#h1[第二部【保証等の情報】]

該当事項はありません。
