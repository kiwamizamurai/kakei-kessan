#import "/lib/slides.typ": *
#let (household, accounts) = yaml("../profile.yaml")
#let (period, pl, other-comprehensive, bs, cf, saving, forecast, last-fiscal-year, basics, segment, history, monthly) = yaml("data.yaml")

#show: slides

#let y = period.year
#let q = period.quarter
#let (qm0, qm1) = quarter-months(q)
#let SEC = "FY" + str(y) + " 第" + str(q) + "四半期 決算説明会"
#let header(title, subtitle: none) = slide-header(SEC, title, subtitle: subtitle, owner: household.name)

#let (income, expense, surplus, assets, liabilities, equity, savings-rate, account, role, of-role, cash-flow-groups) = book(accounts)

#let ytd = pl.ytd
#let ly = pl.ytd-last-year
#let plan = pl.plan-ytd
#let fys = bs.fiscal-year-start
#let cur-bs = bs.current
#let fc-surplus = forecast.income - forecast.expense
#let lfy-surplus = last-fiscal-year.income - last-fiscal-year.expense
#let rem = forecast.remaining
#let rem-income = leaves(accounts.income).map(n => rem.at(n.key, default: 0)).sum()
#let rem-surplus = rem-income - rem.expense
#let landing-income = income(ytd) + rem-income
#let landing-surplus = surplus(ytd) + rem-surplus

#let cf-ly = cash-flow-groups(cf.ytd-last-year, surplus(ly))
#let cf-cur = cash-flow-groups(cf.ytd, surplus(ytd))

#let q-labels = history.quarters.map(((yr, qq)) => str(calc.rem(yr, 100)) + "\n" + str(qq) + "Q")
#let q-rows = history.quarters.map(((yr, qq)) => str(calc.rem(yr, 100)) + "年 " + str(qq) + "Q")
#let q-income = range(history.expense.len()).map(i => leaves(accounts.income).map(n => history.income-by.at(n.key).at(i)).sum())
#let q-surplus = q-income.zip(history.expense).map(((a, b)) => a - b)

#let contracts = (
  ("世帯主 給与", "勤務先からの月次給与", "", amount(pl.ytd, account("salary-1")), amount(pl.ytd-last-year, account("salary-1")), "安定的に推移"),
  ("配偶者 給与", "勤務先からの月次給与", "", amount(pl.ytd, account("salary-2")), amount(pl.ytd-last-year, account("salary-2")), "安定的に推移"),
  ("賞与", "年2回（6月・12月）", "", amount(pl.ytd, account("bonus")), amount(pl.ytd-last-year, account("bonus")), "6月支給分を計上"),
  ("副業収入", "世帯主の副業", "", amount(pl.ytd, account("side-job")), amount(pl.ytd-last-year, account("side-job")), "前年から増加"),
  ("受取配当・利子等", "投資有価証券（NISA）", "", amount(pl.ytd, account("dividend")), amount(pl.ytd-last-year, account("dividend")), "残高増に伴い微増"),
)
#let projects = ()

#cover-slide("FY" + str(y) + " " + str(q) + "Q", "FY" + str(y) + " " + str(q) + "Q Presentation Material", str(y) + "年度 第" + str(q) + "四半期（1月～" + str(qm1) + "月）決算説明資料", period.published, "※ 本資料の将来見通しに関する記述は、現時点の想定に基づくものであり、実際の結果と異なる場合があります。", org: household.name + "（" + household.kind + "）　コード番号：" + household.code)
#pagebreak()
#header("目次")
#plain-lines(22.86mm, 43.18mm, 292.1mm, (
  "1.　ハイライト",
  "2.　決算概要（損益・増減分析・財政状態・キャッシュ・フロー）",
  "3.　収入の状況",
  "4.　支出の状況",
  "5.　四半期推移と全体計画の進捗",
  "6.　今後の見通し・重点施策・リスク",
  "7.　積立の推移と3ヶ年計画・KPI",
  "8.　参考資料",
), size: 16pt, gap: 3.2mm)
#pagebreak()
#header("ハイライト")
#kpi(15.24mm, 40.64mm, 99.06mm, "累計収入", man(income(ytd), digits: 0), "万円", "前年比 " + signed-pct(growth(income(ytd), income(ly))) + "　計画比 " + signed-pct(growth(income(ytd), income(plan))))
#kpi(119.89mm, 40.64mm, 99.06mm, "累計剰余", man(surplus(ytd), digits: 0), "万円", "前年比 " + signed-pct(growth(surplus(ytd), surplus(ly))) + "　計画比 " + signed-pct(growth(surplus(ytd), surplus(plan))))
#kpi(224.54mm, 40.64mm, 99.06mm, "純資産・純資産比率", man(equity(cur-bs), digits: 0) + "万円", pct(share(equity(cur-bs), assets(cur-bs))), "前年度末比 " + man(diff(equity(cur-bs), equity(fys)), digits: 0, sign: true) + "万円")
#bullets(17.78mm, 91.44mm, 304.8mm, (
  ("共働きの給与＋年2回の賞与が収入の柱", "累計収入7,007,000円。世帯主・配偶者の給与に6月の賞与1,200,000円が加わり、前年同期比+4.3％。副業収入も増加。"),
  ("剰余は累計2,563,000円、貯蓄率36.6％", "共働きにより高い貯蓄率を維持。純資産は13,752,500円へ増加し、純資産比率は35.2％。"),
  ("子育てと住宅ローンを抱えつつ資産形成", "保育・教育費と住宅ローンの負担がある中で、NISAと確定拠出年金への積立（月123,000円）を継続。"),
), size: 13.5pt)
#pagebreak()
#section-divider("01", "決算概要", ("損益サマリー（3-way比較）", "剰余の増減分析", "財政状態", "キャッシュ・フロー"))
#pagebreak()
#header("損益サマリー（累計）", subtitle: "単位：円、収入比は収入を100とした割合")
#let pl-row(label, f) = (label, yen(f(ly)), pct(share(f(ly), income(ly))), yen(f(plan)), pct(share(f(plan), income(plan))), yen(f(ytd)), pct(share(f(ytd), income(ytd))), signed-pct(growth(f(ytd), f(ly))), signed-pct(growth(f(ytd), f(plan))))
#data-table(15.24mm, 50.8mm, (39.4mm, 38.1mm, 24.1mm, 38.1mm, 24.1mm, 38.1mm, 24.1mm, 26.7mm, 26.7mm), (
  ("科目", "前年同期 実績", "収入比", "当期 計画", "収入比", "当期 実績", "収入比", "前年比", "計画比"),
  pl-row("収入", income),
  pl-row("支出", expense),
  pl-row("剰余", surplus),
), font: 11.5pt)
#bullets(17.78mm, 101.6mm, 304.8mm, (
  ("収入比で見た支出は63.4％", "前年同期とほぼ同水準。共働きのため収入が厚く、剰余率が高く出る構造である。"),
  ("計画をやや上回る", "累計剰余は計画2,475,000円に対し2,563,000円。生活費の抑制が寄与した。"),
), size: 13pt)
#pagebreak()
#header("剰余の増減分析（前年同期比）")
#place(dx: 17.78mm, dy: 44.45mm, bridge-chart(193.04mm, 86.11mm, (
  ("前年同期\n累計剰余", surplus(ly), "start"),
  ("収入の増加", diff(income(ytd), income(ly)), "delta"),
  ("支出の増加", -diff(expense(ytd), expense(ly)), "delta"),
  ("当期\n累計剰余", surplus(ytd), "end"),
)))
#bullets(218.44mm, 46.99mm, 106.68mm, (
  ("収入の増減 " + signed(diff(income(ytd), income(ly))) + "円", "世帯主給与+90,000円、配偶者給与+45,000円、賞与+100,000円、副業収入+50,000円、受取配当・利子等+3,000円。"),
  ("支出の増減 " + signed(diff(expense(ytd), expense(ly))) + "円", "生活費+80,000円、税金・社会保険料+69,000円、保険料+5,000円。"),
), size: 12pt, title: "増減の内訳")
#pagebreak()
#header("財政状態：純資産は" + man(equity(cur-bs)) + "万円", subtitle: "単位：円")
#let bs-cols = (bs.last-year-quarter-end, fys, cur-bs)
#let bs-row(label, f) = (label, ..bs-cols.map(v => yen(f(v))), signed(diff(f(cur-bs), f(fys))))
#let bs-asset-rows = {
  let rows = ()
  for n in accounts.assets.filter(n => bs-cols.any(v => amount(v, n) != none)) {
    rows.push(bs-row(n.label, v => amount(v, n)))
    for c in n.at("children", default: ()).filter(c => bs-cols.any(v => amount(v, c) != none)) {
      rows.push(bs-row("　うち" + c.label, v => amount(v, c)))
    }
  }
  rows
}
#data-table(15.24mm, 49.53mm, (66.0mm, 48.3mm, 48.3mm, 48.3mm, 97.3mm), (
  ("科目", "前年同期末", "前年度末", "当四半期末", "前年度末比"),
  ..bs-asset-rows,
  bs-row("資産合計", assets),
  bs-row("負債合計", liabilities),
  bs-row("純資産合計", equity),
  ..accounts.equity.filter(n => bs-cols.any(v => amount(v, n) != none)).map(n => bs-row("　" + n.label, v => amount(v, n))),
), font: 10.5pt)
#bullets(17.78mm, 156.21mm, 304.8mm, (
  ("財政状態のポイント", "資産は自宅32,000,000円が中心で、投資有価証券（NISA）2,905,000円・確定拠出年金1,754,000円・現金及び預金等2,428,500円が続く。負債は住宅ローン25,170,000円で、毎月の返済により減少している。"),
), size: 12pt)
#pagebreak()
#header("キャッシュ・フロー（累計）", subtitle: "単位：円")
#let cf-cols = (cf.ytd-last-year, cf.ytd)
#let op = accounts.cash-flow.first()
#data-table(15.24mm, 49.53mm, (66.0mm, 48.3mm, 48.3mm), (
  ("区分", "前年同期", "当期"),
  ("剰余", yen(surplus(ly)), yen(surplus(ytd))),
  ..op.children.filter(c => cf-cols.any(v => amount(v, c) != none)).map(c => (c.label, ..cf-cols.map(v => yen(amount(v, c))))),
  ..accounts.cash-flow.enumerate().map(((i, g)) => (cash-flow-short(g.label), yen(cf-ly.at(i)), yen(cf-cur.at(i)))),
  ("増減額", yen(cf-ly.sum()), yen(cf-cur.sum())),
  ("期末 現金及び預金等", yen(cf.ytd-last-year.opening + cf-ly.sum()), yen(cf.ytd.opening + cf-cur.sum())),
), font: 11pt)
#place(dx: 193.04mm, dy: 49.53mm, column-chart(129.54mm, 57.66mm, (..accounts.cash-flow.map(g => cash-flow-category(g.label)), "増減計"), (
  (name: "前年同期", color: CHART-PREV, values: cf-ly + (cf-ly.sum(),)),
  (name: "当期", color: ACCENT, values: cf-cur + (cf-cur.sum(),)),
), labels: true, y-label: "万円"))
#bullets(190.5mm, 114.3mm, 134.62mm, (
  ("キャッシュ・フローのポイント", "生活活動CF 2,543,000円の範囲内で、投資（NISA・確定拠出年金への積立）1,107,000円と住宅ローン返済765,000円を実行。手元資金を取り崩さずに資産形成を進めている。"),
), size: 12pt)
#pagebreak()
#section-divider("02", "収入の状況", ("収入源別サマリー", "収入の内訳", "投資残高と配当・利子等"))
#pagebreak()
#header("収入源別サマリー", subtitle: "単位：円")
#let income-notes = (:)
#data-table(15.24mm, 49.53mm, (63.5mm, 35.6mm, 35.6mm, 25.4mm, 25.4mm, 122.7mm), (
  ("収入源", "前年同期", "当期", "前年比", "構成比", "コメント"),
  ..leaves(accounts.income).map(n => (n.label, yen(amount(ly, n)), yen(amount(ytd, n)), signed-pct(growth(amount(ytd, n), amount(ly, n))), pct(share(amount(ytd, n), income(ytd))), income-notes.at(n.key, default: ""))),
  ("収入合計", yen(income(ly)), yen(income(ytd)), signed-pct(growth(income(ytd), income(ly))), pct(1), ""),
), font: 11.5pt)
#place(dx: 17.78mm, dy: 110.49mm, column-chart(193.04mm, 66.04mm, q-labels,
  leaves(accounts.income).enumerate().map(((i, n)) => (name: n.label, color: SERIES.at(calc.rem(i, SERIES.len())), values: history.income-by.at(n.key))),
  stacked: true, totals: true, y-label: "収入（万円）"))
#side-note(218.44mm, 114.3mm, 106.68mm, "見方", ("・賞与月（第2四半期）に収入が大きく増える", "・給与比率" + pct(share(amount(ytd, role("stable-income")), income(ytd)), digits: 0) + "が安定性の土台"))
#pagebreak()
#header("収入の内訳", subtitle: "単位：円")
#let rec = role("stable-income")
#data-table(15.24mm, 49.53mm, (38.1mm, 53.3mm, 55.9mm, 38.1mm, 35.6mm, 87.1mm), (
  ("収入源", "内容", "", "当期累計", "前年同期", "コメント"),
  ..contracts.map(((a, b, c, d, e, f)) => (a, b, c, yen(d), yen(e), f)),
  ..projects.map(((a, o, b, s)) => (a, s, "", yen(b), "", "受注残 " + yen(o - b))),
  ("収入合計", "", "", yen(income(ytd)), yen(income(ly)), "前年比 " + signed-pct(growth(income(ytd), income(ly)))),
), font: 11pt)
#bullets(17.78mm, 130.81mm, 304.8mm, (
  ("世帯主・配偶者の給与", "2人の給与が収入の土台。いずれも安定的に推移し、世帯の支出を十分にカバーしている。"),
  ("賞与・副業・配当", "賞与は6月・12月の年2回。副業収入と受取配当・利子等が収入を補完し、積立の原資となっている。"),
), size: 12.5pt)
#pagebreak()
#header("投資残高と配当・利子等", subtitle: "単位：円")
#let div-node = account(leaves(accounts.income).last().key)
#data-table(15.24mm, 49.53mm, (66.0mm, 48.3mm, 48.3mm), (
  ("項目", "前年同期", "当期"),
  (short-label(div-node), yen(amount(ly, div-node)), yen(amount(ytd, div-node))),
), font: 11pt)
#let cost-start = of-role(fys, "investments") - of-role(fys, "valuation")
#let acquired = -cf.ytd.at("securities-purchase", default: 0)
#data-table(177.8mm, 49.53mm, (86.4mm, 59.2mm), (
  ("投資残高の動き", "金額"),
  ("期首残高（取得原価）", yen(cost-start)),
  ("当期の取得（積立）", yen(acquired)),
  ("期末残高（取得原価）", yen(cost-start + acquired)),
  (role("valuation").label, yen(of-role(cur-bs, "valuation"))),
  ("期末残高（時価）", yen(of-role(cur-bs, "investments"))),
), font: 11pt)
#bullets(17.78mm, 134.62mm, 304.8mm, (
  ("投資・配当のポイント", "投資有価証券（NISA）は月100,000円、確定拠出年金は月23,000円の積立を継続。評価差額等は相場により変動するが、長期保有を基本とする。"),
), size: 12.5pt)
#pagebreak()
#section-divider("03", "支出の状況", ("支出内訳サマリー", "生活費の明細", "税金・社会保険料とその他の明細"))
#pagebreak()
#header("支出内訳サマリー", subtitle: "単位：円")
#let expense-notes = (:)
#data-table(15.24mm, 49.53mm, (58.4mm, 35.6mm, 35.6mm, 25.4mm, 25.4mm, 127.8mm), (
  ("カテゴリ", "前年同期", "当期", "前年比", "収入比", "コメント"),
  ..accounts.expense.map(n => (n.label, yen(amount(ly, n)), yen(amount(ytd, n)), signed-pct(growth(amount(ytd, n), amount(ly, n))), pct(share(amount(ytd, n), income(ytd))), expense-notes.at(n.key, default: ""))),
  ("支出合計", yen(expense(ly)), yen(expense(ytd)), signed-pct(growth(expense(ytd), expense(ly))), pct(share(expense(ytd), income(ytd))), ""),
), font: 11.5pt)
#place(dx: 17.78mm, dy: 110.49mm, hbar-chart(193.04mm, 66.04mm, accounts.expense.map(short-label), (
  (name: "前年同期", color: CHART-PREV, values: accounts.expense.map(n => amount(ly, n))),
  (name: "当期", color: ACCENT, values: accounts.expense.map(n => amount(ytd, n))),
), x-label: "支出（万円、累計）"))
#side-note(218.44mm, 114.3mm, 106.68mm, "見方", ("・増加率と収入の伸び（" + signed-pct(growth(income(ytd), income(ly))) + "）を比べる", "・費目別の明細は次ページ"))
#pagebreak()
#header("生活費の明細", subtitle: "単位：円")
#let living = role("living-cost")
#let living-notes = (:)
#let growth-row(label, n, note) = (label, yen(amount(ly, n)), yen(amount(ytd, n)), signed-pct(growth(amount(ytd, n), amount(ly, n))), note)
#data-table(15.24mm, 49.53mm, (43.2mm, 33.0mm, 33.0mm, 24.1mm, 174.8mm), (
  ("費目", "前年同期", "当期", "前年比", "明細・コメント"),
  ..living.children.map(c => growth-row(c.label, c, living-notes.at(c.key, default: ""))),
  growth-row(living.label + " 合計", living, "月平均" + yen(amount(ytd, living) / qm1) + "円"),
), font: 10.5pt)
#bullets(17.78mm, 142.24mm, 304.8mm, (
  ("生活費のポイント", "住宅ローン・管理費と保育・教育費が生活費の中心。食費・その他生活費は物価の影響を受けつつ、計画の範囲で管理している。"),
), size: 12.5pt)
#pagebreak()
#header("税金・社会保険料とその他の明細", subtitle: "単位：円")
#let other-expense = accounts.expense.slice(1)
#data-table(15.24mm, 49.53mm, (88.9mm, 62.2mm), (
  ("費目", "当期累計"),
  ..other-expense.map(n => (n.label, yen(amount(ytd, n)))),
), font: 11pt)
#bullets(17.78mm, 110mm, 304.8mm, (
  ("その他支出のポイント", "税金・社会保険料は2人分の給与に連動し、収入の増加に伴い増える。保険料は世帯主・配偶者・子の保障を最小限の付保でまかなっている。"),
), size: 12.5pt)
#pagebreak()
#section-divider("04", "計画と見通し", ("四半期推移", "全体計画サマリと進捗", "今後の見通し", "重点施策", "リスクと対応"))
#pagebreak()
#header("四半期推移")
#place(dx: 17.78mm, dy: 45.72mm, combo-chart(193.04mm, 86.11mm, q-labels,
  (name: "剰余（左軸）", color: ACCENT, values: q-surplus),
  (name: "収入（右軸）", color: INK, values: q-income),
  y-label: "剰余（万円）", y2-label: "収入（万円）", line-zero: false))
#bullets(218.44mm, 48.26mm, 106.68mm, (
  ("剰余（棒）", "賞与のある第2四半期に剰余が大きい。通常の四半期は50万円前後で推移している。"),
  ("収入（折れ線）", "共働きの給与は横ばい。賞与月のある四半期だけ収入が跳ね上がる。"),
), size: 12.5pt, title: "読み方")
#pagebreak()
#header("全体計画サマリと進捗", subtitle: "単位：円")
#let progress-rows = (
  ("収入", income(ytd), forecast.income, last-fiscal-year.income),
  ("支出", expense(ytd), forecast.expense, last-fiscal-year.expense),
  ("剰余", surplus(ytd), fc-surplus, lfy-surplus),
)
#data-table(15.24mm, 49.53mm, (55.9mm, 58.4mm, 58.4mm, 45.7mm, 89.7mm), (
  ("", "累計実績", "通期予想", "進捗率", "前年（通期）"),
  ..progress-rows.map(((l, a, f, p)) => (l, yen(a), yen(f), pct(share(a, f)), yen(p))),
), font: 12pt)
#for (i, (l, a, f, p)) in progress-rows.enumerate() {
  progress-bar(17.78mm, 105.41mm + 15.24mm * i, 302.26mm, l, share(a, f) * 100, pct(share(a, f)))
}
#plain-lines(17.78mm, 151.13mm, 304.8mm, (
  "・第" + str(q + 1) + "四半期の計画：収入" + yen(rem-income) + "円、支出" + yen(rem.expense) + "円、剰余" + yen(rem-surplus) + "円。",
), size: 12.5pt)
#place(dx: 17.78mm, dy: 162mm, text(size: 12.5pt, weight: "bold", fill: INK)[・通期予想の修正は行わない。着地見込みは収入#yen(landing-income)円・剰余#yen(landing-surplus)円。])
#pagebreak()
#header("今後の見通し")
#data-table(15.24mm, 45.72mm, (50.8mm, 55.9mm, 99.1mm, 102.4mm), (
  ("項目", "期初の想定", "当四半期までの状況", "今後の見通し"),
  ("食料・エネルギー・教育費", "前年比+3％程度", "食費・光熱費・教育費が上昇", "高止まり。費目ごとに上限を管理"),
  ("賃金・昇給", "小幅な昇給を想定", "ほぼ想定どおり", "大幅な増加は見込まず、共働きで収入基盤を維持"),
  ("住宅ローン金利", "固定金利で据置", "返済額は計画どおり", "変動リスクなし。繰上返済は教育費との兼ね合いで判断"),
), font: 11pt)
#pagebreak()
#header("重点施策")
#data-table(15.24mm, 45.72mm, (55.9mm, 132.1mm, 68.6mm, 51.6mm), (
  ("施策", "内容", "金額インパクト", "時期"),
  ("教育費の計画的な準備", "子の進学に備え、学資の積立枠を確保", "年間 数十万円", "年次で見直し"),
  ("積立の増額", "月123,000円→140,000円への増額を検討", "年間 +204,000円", "2027年1月"),
  ("住宅ローンの繰上返済", "賞与の一部を繰上返済に充て、利息負担を軽減", "総返済額の圧縮", "12月（賞与時）"),
), font: 11pt)
#pagebreak()
#header("リスクと対応")
#data-table(15.24mm, 45.72mm, (81.3mm, 91.4mm, 135.4mm), (
  ("リスク", "影響", "対応"),
  ("収入が2人の給与に集中", "いずれかの休職・離職で収入が減少", "生活費6か月分の流動性確保、就業不能・医療保険"),
  ("教育費の増加", "進学に伴い支出が大きく増える", "学資の早期からの積立、費目別の上限管理"),
  ("住宅ローンの残高", "長期の返済が家計を圧迫しうる", "固定金利で金利変動を回避、計画的な繰上返済"),
), font: 11pt)
#pagebreak()
#header("積立の推移と計画", subtitle: "投資残高は積立ベース（評価変動は含まない見通し）")
#let saving-rest = saving.this-year.plan - saving.this-year.quarters.sum()
#let balance-fy = of-role(cur-bs, "investments") + saving-rest
#let next-annual = saving.next-year.monthly * 12
#data-table(15.24mm, 49.53mm, (66.0mm, 58.4mm, 58.4mm, 63.5mm, 61.7mm), (
  ("", str(y - 2) + "年", str(y - 1) + "年", str(y) + "年（予想）", str(y + 1) + "年（計画）"),
  ("月額", yen(saving.two-years-ago.monthly), yen(saving.last-year.monthly), yen(saving.this-year.monthly), yen(saving.next-year.monthly)),
  ("年間積立額", yen(saving.two-years-ago.annual), yen(saving.last-year.quarters.sum()), yen(saving.this-year.plan), yen(next-annual)),
  ("投資残高（年末）", yen(saving.two-years-ago.balance) + "円", yen(of-role(fys, "investments")) + "円", yen(balance-fy) + "円", yen(balance-fy + next-annual) + "円"),
), font: 12pt)
#bullets(17.78mm, 109.22mm, 304.8mm, (
  (str(y) + "年末の投資残高（予想）" + yen(balance-fy) + "円", "第4四半期の積立（NISA・確定拠出年金）を加えた年末の残高。評価変動は含めず、積立ベースで表示している。"),
), size: 13pt)
#pagebreak()
#header("3ヶ年計画とKPI")
#data-table(15.24mm, 45.72mm, (48.3mm, 45.7mm, 43.2mm, 40.6mm), (
  ("", str(y) + "年（予想）", str(y + 1) + "年（計画）", str(y + 2) + "年（計画）"),
  ("収入", yen(forecast.income) + "円", "9,900,000円", "10,100,000円"),
  ("剰余", yen(fc-surplus) + "円", "3,900,000円", "4,100,000円"),
  ("純資産（年末）", yen(equity(cur-bs) + rem-surplus) + "円", "18,800,000円", "22,900,000円"),
), font: 11.5pt)
#data-table(200.66mm, 45.72mm, (51.6mm, 33.0mm, 38.1mm), (
  ("KPI（" + str(y) + "年）", "目標", str(q) + "Q実績"),
  ("貯蓄率（累計）", "30.0％", pct(savings-rate(ytd))),
  ("流動性（生活費の月数）", "6.0ヶ月", num(of-role(cur-bs, "cash") / (amount(ytd, living) / qm1), digits: 1) + "ヶ月"),
  ("給与比率", "80％以上", pct(share(amount(ytd, rec), income(ytd)))),
  ("積立実行率", "100％", pct(share(saving.this-year.quarters.sum(), saving.this-year.monthly * qm1), digits: 0)),
), font: 11pt)
#bullets(17.78mm, 116.84mm, 304.8mm, (
  ("KPIの評価", "貯蓄率は共働きにより目標を上回る。流動性も目標の6か月分を確保できている。教育費の増加に備え、積立の増額を検討する。"),
), size: 12.5pt)
#pagebreak()
#header("参考資料：四半期データ")
#data-table(15.24mm, 40.64mm, (61.0mm, 61.0mm, 61.0mm, 61.0mm, 64.3mm), (
  ("四半期", "収入", "支出", "剰余", "貯蓄率"),
  ..range(q-rows.len()).map(i => (q-rows.at(i), yen(q-income.at(i)), yen(history.expense.at(i)), yen(q-surplus.at(i)), pct(share(q-surplus.at(i), q-income.at(i))))),
), font: 11pt)
#pagebreak()
#header("参考資料：月次データ（" + str(y) + "年1〜" + str(qm1) + "月）")
#data-table(15.24mm, 40.64mm, (40.6mm, 61.0mm, 61.0mm, 55.9mm, 89.7mm), (
  ("月", "収入", "剰余", "貯蓄率", "純資産（月末）"),
  ..range(monthly.income.len()).map(i => (str(i + 1) + "月", yen(monthly.income.at(i)), yen(monthly.surplus.at(i)), pct(share(monthly.surplus.at(i), monthly.income.at(i))), yen(monthly.net-assets.at(i)))),
), font: 11pt)
