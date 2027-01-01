#import "/lib/slides.typ": *
#import "/lib/returns.typ": *
#import "/lib/disclosure.typ": *
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let (household, accounts, return-policy) = yaml("../profile.yaml")
#let (period, pl, other-comprehensive, bs, cf, saving, forecast, last-fiscal-year, basics, segment, history, monthly, returns, long-term) = data

#show: slides

#let y = period.year
#let q = period.quarter
#let (qm0, qm1) = quarter-months(q)
#let SEC = "FY" + str(y) + " 第" + str(q) + "四半期 決算説明会"
#let header(title, subtitle: none) = slide-header(SEC, title, subtitle: subtitle, owner: household.name)

#let (income, expense, surplus, assets, liabilities, equity, savings-rate, account, role, of-role, cash-flow-groups, return-node, returned, payout) = book(accounts)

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
  ("給与", "勤務先からの月次給与", "", amount(pl.ytd, account("salary")), amount(pl.ytd-last-year, account("salary")), "毎月安定的に推移"),
  ("賞与", "年2回（6月・12月）", "", amount(pl.ytd, account("bonus")), amount(pl.ytd-last-year, account("bonus")), "6月支給分を計上"),
  ("受取配当・利子等", "投資有価証券（NISA）", "", amount(pl.ytd, account("dividend")), amount(pl.ytd-last-year, account("dividend")), "残高増に伴い微増"),
)
#let projects = ()

#cover-slide("FY" + str(y) + " " + str(q) + "Q", "FY" + str(y) + " " + str(q) + "Q Presentation Material", str(y) + "年度 第" + str(q) + "四半期（1月～" + str(qm1) + "月）決算説明資料", period.published, "※ 本資料の将来見通しに関する記述は、現時点の想定に基づくものであり、実際の結果と異なる場合があります。", org: household.name + "（" + household.kind + "）　コード番号：" + household.code)
#pagebreak()
#header("目次")
#plain-lines(22.86mm, 43.18mm, 292.1mm, (
  "1.　ハイライト",
  "2.　決算概要（損益・増減分析・貯蓄率の分解・財政状態・キャッシュ・フロー・資金配分）",
  "3.　収入の状況",
  "4.　支出の状況",
  "5.　四半期推移と全体計画の進捗",
  "6.　予想の前提と感応度・重点施策・リスク",
  "7.　自己還元・内部留保と3ヶ年計画・KPI",
  "8.　参考資料",
), size: 16pt, gap: 3.2mm)
#pagebreak()
#header("ハイライト")
#kpi(15.24mm, 40.64mm, 99.06mm, "累計収入", man(income(ytd), digits: 0), "万円", "前年比 " + signed-pct(growth(income(ytd), income(ly))) + "　計画比 " + signed-pct(growth(income(ytd), income(plan))))
#kpi(119.89mm, 40.64mm, 99.06mm, "累計剰余", man(surplus(ytd), digits: 0), "万円", "前年比 " + signed-pct(growth(surplus(ytd), surplus(ly))) + "　計画比 " + signed-pct(growth(surplus(ytd), surplus(plan))))
#kpi(224.54mm, 40.64mm, 99.06mm, "純資産・純資産比率", man(equity(cur-bs), digits: 0) + "万円", pct(share(equity(cur-bs), assets(cur-bs))), "前年度末比 " + man(diff(equity(cur-bs), equity(fys)), digits: 0, sign: true) + "万円")
#bullets(17.78mm, 91.44mm, 304.8mm, (
  ("給与＋年2回の賞与が収入の柱", "累計収入3,169,000円。6月の賞与460,000円が寄与し、前年同期比+3.3％。受取配当・利子等は投資有価証券（NISA）から。"),
  ("剰余は累計728,000円、貯蓄率23.0％", "賞与月に剰余が厚くなる構造。純資産は1,805,000円へ増加し、純資産比率は53.1％。"),
  ("奨学金の返済と積立を両立", "奨学金を毎月15,000円返済しつつ、投資有価証券（NISA）へ毎月30,000円を積み立てている。"),
), size: 13.5pt)
#pagebreak()
#header("前回の宿題への回答：3件とも達成")
#data-table(15.24mm, 45.72mm, (91.4mm, 60.9mm, 101.6mm, 54.1mm), (
  ("第2四半期で掲げた宿題", "目標", "第3四半期の結果", "判定"),
  ("累計剰余で計画を上回る", yen(surplus(plan)) + "円超", yen(surplus(ytd)) + "円", "達成"),
  ("積立を継続する", "四半期90,000円", yen(saving.this-year.quarters.last()) + "円", "達成"),
  ("流動性を維持する", "生活費の6ヶ月分以上", num(of-role(cur-bs, "cash") / (amount(ytd, role("living-cost")) / qm1), digits: 1) + "ヶ月分", "達成"),
), font: 12pt)
#pagebreak()
#section-divider("01", "決算概要", ("損益サマリー（3-way比較）", "剰余の増減分析", "貯蓄率の逆ツリー", "財政状態", "キャッシュ・フロー", "キャッシュ・アロケーション", "主な財務指標"))
#pagebreak()
#header("損益サマリー（累計）", subtitle: "単位：円、収入比は収入を100とした割合")
#let pl-row(label, f) = (label, yen(f(ly)), pct(share(f(ly), income(ly))), yen(f(plan)), pct(share(f(plan), income(plan))), yen(f(ytd)), pct(share(f(ytd), income(ytd))), signed-pct(growth(f(ytd), f(ly))), signed-pct(growth(f(ytd), f(plan))))
#data-table(15.24mm, 50.8mm, (39.4mm, 38.1mm, 24.1mm, 38.1mm, 24.1mm, 38.1mm, 24.1mm, 26.7mm, 26.7mm), (
  ("科目", "前年同期 実績", "収入比", "当期 計画", "収入比", "当期 実績", "収入比", "前年比", "計画比"),
  pl-row("収入", income),
  pl-row("支出", expense),
  pl-row("　うち" + return-node.label, returned),
  pl-row("剰余", surplus),
), font: 11.5pt, highlight: 5)
#bullets(17.78mm, 106.68mm, 304.8mm, (
  ("収入比で見た支出は77.0％", "前年同期とほぼ同水準。賞与を含む累計では剰余率が高く出る構造である。"),
  ("計画をやや上回る", "累計剰余は計画700,000円に対し728,000円。支出が計画の範囲内に収まったことが寄与した。"),
), size: 13pt)
#pagebreak()
#header("剰余の増減分析（前年同期比）")
#place(dx: 17.78mm, dy: 44.45mm, bridge-chart(193.04mm, 100mm, bridge-items(accounts, ly, ytd, "前年同期\n累計剰余", "当期\n累計剰余", limit: 4), cat-size: 8pt))
#bullets(218.44mm, 46.99mm, 106.68mm, (
  ("収入の増減 " + signed(diff(income(ytd), income(ly))) + "円", "給与+90,000円、賞与+10,000円、受取配当・利子等+1,000円。"),
  ("支出の増減 " + signed(diff(expense(ytd), expense(ly))) + "円", "生活費+48,000円（その他+20,000円、食費+16,000円、光熱・通信+12,000円）、税金・社会保険料+30,000円、自己還元+6,000円、保険料+3,000円。グラフは影響の大きい科目順。"),
), size: 12pt, title: "増減の内訳")
#pagebreak()
#header("貯蓄率の逆ツリー：収入比で効いている支出を末端まで分解", subtitle: "第" + str(q) + "四半期累計。ptは前年同期との差")
#ratio-tree(accounts, ytd, ly, actions: (
  rent: "固定。更新時に相場を確認する",
  food: "自炊を基本に月単位で上限を管理",
  utilities: "通信の料金プランを年1回見直す",
  other-living: "日用品・衣料のまとめ買いを控える",
  family-return: "年間予想の範囲で続ける",
  insurance: "保障内容を年1回点検する",
  tax: "ふるさと納税を年内に実行する",
))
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
  ("財政状態のポイント", "資産は投資有価証券（NISA）1,775,000円と現金及び預金等1,625,000円が中心。負債は奨学金1,530,000円で、毎月の返済により前年度末から135,000円減少した。"),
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
  ("キャッシュ・フローのポイント", "生活活動CF 738,000円の範囲内で、投資（積立）270,000円と奨学金返済135,000円を実行。手元資金を取り崩さずに積立と返済を両立している。"),
), size: 12pt)
#pagebreak()
#header("キャッシュ・アロケーション：手元資金の積み増しが積立を上回る", subtitle: "第3四半期累計")
#let alloc = allocation(cf-cur, returned(ytd), names: ("家族還元": return-node.label))
#place(dx: 15.24mm, dy: 47mm, allocation-chart(200mm, 118mm, alloc.sources, alloc.uses))
#bullets(226mm, 50.8mm, 99mm, (
  (return-node.label + "は" + man(returned(ytd)) + "万円", "還元性向" + pct(payout(ytd)) + "。外食・こづかいの普通配当が中心。"),
  ("手元資金が積み上がる", "増加は" + man(cf-cur.sum()) + "万円で、積立" + man(-cf-cur.at(1)) + "万円を上回る。流動性は目標を超えており、配分の見直しが次の課題。"),
  ("返済も約定どおり", "奨学金を" + man(-cf-cur.at(2)) + "万円返済した。"),
), size: 12pt)
#pagebreak()
#header("主な財務指標", subtitle: "第" + str(q) + "四半期累計。残高は期末時点")
#indicator-slide(accounts, data)
#if "allocation-plan" in data [
  #pagebreak()
  #header("資金配分の計画と進捗", subtitle: "単位：円、実績は第" + str(q) + "四半期累計")
  #data-table(15.24mm, 50.8mm, (60mm, 36mm, 36mm, 36mm, 24mm, 114mm), (("項目", "当初計画", "最新計画", "実績", "進捗率", "見直しの背景"), ..allocation-plan-rows(data.allocation-plan)), font: 12pt, text-columns: (0, 5))
]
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
  stacked: true, totals: true, y-label: "収入（万円）", faded: range(q-labels.len() - 1)))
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
  ("給与収入の状況", "月額の給与が安定的に推移。昇給や手当の変動は小さく、収入の土台となっている。"),
  ("賞与・配当", "賞与は6月・12月の年2回。受取配当・利子等は投資有価証券（NISA）からで、残高の増加に伴い緩やかに増える見通し。"),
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
  ("投資・配当のポイント", "投資有価証券（NISA）は毎月30,000円の積立を継続。評価差額等は相場により変動するが、短期の売買は行わない方針である。"),
), size: 12.5pt)
#pagebreak()
#section-divider("03", "支出の状況", ("支出内訳サマリー", "生活費の明細", "税金・社会保険料とその他の明細"))
#pagebreak()
#header("支出内訳サマリー", subtitle: "単位：円")
#let expense-notes = (
  living: "家賃・食費・光熱費など（次ページ）",
  family-return: "外食・こづかい・贈り物・旅行",
  insurance: "医療保険・就業不能保険",
  tax: "給与天引き分が中心",
)
#data-table(15.24mm, 49.53mm, (58.4mm, 35.6mm, 35.6mm, 25.4mm, 25.4mm, 127.8mm), (
  ("カテゴリ", "前年同期", "当期", "前年比", "収入比", "コメント"),
  ..accounts.expense.map(n => (n.label, yen(amount(ly, n)), yen(amount(ytd, n)), signed-pct(growth(amount(ytd, n), amount(ly, n))), pct(share(amount(ytd, n), income(ytd))), expense-notes.at(n.key, default: ""))),
  ("支出合計", yen(expense(ly)), yen(expense(ytd)), signed-pct(growth(expense(ytd), expense(ly))), pct(share(expense(ytd), income(ytd))), ""),
), font: 11.5pt, highlight: 2)
#place(dx: 17.78mm, dy: 110.49mm, hbar-chart(193.04mm, 66.04mm, accounts.expense.map(short-label), (
  (name: "前年同期", color: CHART-PREV, values: accounts.expense.map(n => amount(ly, n))),
  (name: "当期", color: ACCENT, values: accounts.expense.map(n => amount(ytd, n))),
), x-label: "支出（万円、累計）"))
#side-note(218.44mm, 114.3mm, 106.68mm, "見方", ("・増加率と収入の伸び（" + signed-pct(growth(income(ytd), income(ly))) + "）を比べる", "・費目別の明細は次ページ"))
#pagebreak()
#header("生活費の明細", subtitle: "単位：円")
#let living = role("living-cost")
#let living-notes = (
  rent: "家賃72,000円×9ヶ月。固定費",
  food: "自炊・食材のみ。外食は自己還元に計上",
  utilities: "電気・ガス・水道・携帯・光回線・配信サービス",
  other-living: "日用品・衣料・医療・交通",
)
#let growth-row(label, n, note) = (label, yen(amount(ly, n)), yen(amount(ytd, n)), signed-pct(growth(amount(ytd, n), amount(ly, n))), note)
#data-table(15.24mm, 49.53mm, (43.2mm, 33.0mm, 33.0mm, 24.1mm, 174.8mm), (
  ("費目", "前年同期", "当期", "前年比", "明細・コメント"),
  ..living.children.map(c => growth-row(c.label, c, living-notes.at(c.key, default: ""))),
  growth-row(living.label + " 合計", living, "月平均" + yen(amount(ytd, living) / qm1) + "円"),
), font: 10.5pt, highlight: 2)
#bullets(17.78mm, 142.24mm, 304.8mm, (
  ("生活費のポイント", "家賃が最大の費目。食費・その他生活費は物価の影響を受けつつ、月単位で上限を意識して管理している。"),
), size: 12.5pt)
#pagebreak()
#header("税金・社会保険料とその他の明細", subtitle: "単位：円")
#let other-expense = accounts.expense.slice(1).filter(n => n.key != return-node.key)
#data-table(15.24mm, 49.53mm, (88.9mm, 62.2mm), (
  ("費目", "当期累計"),
  ..other-expense.map(n => (n.label, yen(amount(ytd, n)))),
), font: 11pt)
#bullets(17.78mm, 110mm, 304.8mm, (
  ("その他支出のポイント", "税金・社会保険料は給与天引き分が中心で、収入に連動する。保険料は医療・就業不能に備えた最小限の付保にとどめている。"),
), size: 12.5pt)
#pagebreak()
#section-divider("04", "計画と見通し", ("四半期推移", "全体計画サマリと進捗", "予想の前提と感応度", "今後の見通し", "重点施策", "リスクと対応"))
#pagebreak()
#header("四半期推移")
#place(dx: 17.78mm, dy: 45.72mm, combo-chart(193.04mm, 86.11mm, q-labels,
  (name: "剰余（左軸）", color: ACCENT, values: q-surplus),
  (name: "収入（右軸）", color: INK, values: q-income),
  y-label: "剰余（万円）", y2-label: "収入（万円）", line-zero: false, faded: range(q-labels.len() - 1)))
#bullets(218.44mm, 48.26mm, 106.68mm, (
  ("剰余（棒）", "賞与のある第2四半期に剰余が大きい。通常の四半期は11万円前後で推移している。"),
  ("収入（折れ線）", "給与は横ばい。賞与月のある四半期だけ収入が跳ね上がる。"),
), size: 12.5pt, title: "読み方")
#pagebreak()
#header("全体計画サマリと進捗：通期予想を上方修正", subtitle: "単位：円")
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
  "・通期予想を上方修正した（詳細は「通期業績予想の修正に関するお知らせ」）。着地見込みは収入" + yen(landing-income) + "円・剰余" + yen(landing-surplus) + "円。",
), size: 12.5pt)
#pagebreak()
#header("予想の前提と感応度", subtitle: "基準額は累計を年換算した金額（資産は直近の残高）")
#sensitivity-panel(accounts, data.assumptions, data.sensitivity, ytd, qm1, cur-bs)
#plain-lines(17.78mm, 140mm, 304.8mm, (
  "・給与の減少は、支出の項目より金額の影響が大きい。勤務を続けられる健康の維持が、剰余を守るうえで最も重要。",
  "・投資有価証券の価格変動は剰余には影響せず、評価差額等を通じて純資産に反映する。",
), size: 12.5pt)
#pagebreak()
#header("今後の見通し")
#data-table(15.24mm, 45.72mm, (50.8mm, 55.9mm, 99.1mm, 102.4mm), (
  ("項目", "期初の想定", "当四半期までの状況", "今後の見通し"),
  ("食料・エネルギー価格", "前年比+3％程度", "食費・光熱費が上昇", "高止まり。食費は月単位で上限管理"),
  ("賃金・昇給", "小幅な昇給を想定", "ほぼ想定どおり", "大幅な増加は見込まず、支出管理と積立で対応"),
  ("投資環境", "緩やかな上昇", "評価差額等はプラス圏", "短期は不透明。積立は計画どおり継続"),
), font: 11pt)
#pagebreak()
#header("重点施策")
#data-table(15.24mm, 45.72mm, (55.9mm, 132.1mm, 68.6mm, 51.6mm), (
  ("施策", "内容", "金額インパクト", "時期"),
  ("家賃の見直し", "更新時に近隣相場を確認し、必要なら住み替えを検討", "年間 数万円の変動", "契約更新時"),
  ("年末の特別配当", "帰省の交通費と手土産を特別配当として支出", "支出 40,000円", "12月"),
  ("積立の増額", "月30,000円→35,000円への増額を年次で判断", "年間 +60,000円", "2027年1月"),
  ("奨学金の繰上返済", "賞与の一部を繰上返済に充て、利息負担を軽減", "返済期間の短縮", "12月（賞与時）"),
  ("自動二輪車の取得", "通勤の時間を短くするため250ccを取得。手元資金と夏季賞与を充てる", "支出 600,000円", "2027年7月"),
), font: 11pt)
#pagebreak()
#header("リスクと対応")
#data-table(15.24mm, 45.72mm, (81.3mm, 91.4mm, 135.4mm), (
  ("リスク", "影響", "対応"),
  ("収入が給与に集中", "休職・離職時に収入が途絶える", "生活費6か月分の流動性確保、就業不能保険"),
  ("物価上昇の継続", "生活費が増加し剰余が縮小", "食費・固定費の定期的な見直し"),
  ("相場の変動", "評価差額等が上下する", "長期の積立を継続し、短期の売買判断はしない"),
), font: 11pt)
#pagebreak()
#header(return-node.label + "の状況：累計" + man(returned(ytd)) + "万円、基準を充足", subtitle: "薄い棒は予想・計画")
#let living = role("living-cost")
#let liquidity = of-role(cur-bs, "cash") / (amount(ytd, living) / qm1)
#place(dx: 15.24mm, dy: 42mm, return-chart(196mm, 100mm, long-term.years.map(str), return-series(return-node, long-term.return-by), return-ratios(return-node, long-term.return-by, long-term.surplus), faded: range(2, long-term.years.len()), y-label: return-node.label + "（万円）"))
#data-table(216mm, 49.53mm, (48mm, 22mm, 20mm, 18mm), (("還元方針", "基準", "実績", "判定"), ..policy-rows(return-policy, payout(ytd), liquidity)), font: 10pt)
#bullets(216mm, 88mm, 108mm, (
  ("還元性向は基準を充足", "累計" + pct(payout(ytd)) + "。通期の還元は" + yen(returns.plan) + "円を予定。"),
  ("特別配当は年末の帰省", "流動性は条件を上回っており、予定どおり実施する。"),
  ("累進配当を継続", "通期の予定は前年の" + yen(long-term.return-by.values().map(v => v.at(1)).sum()) + "円を上回る。"),
), size: 11.5pt)
#pagebreak()
#let benefits = data.at("benefits", default: ())
#if benefits.len() > 0 and return-node != none [
  #header(benefit-name(return-node) + "：ふるさと納税の返礼品", subtitle: "寄附額は支出に含む。返礼品は収入と還元性向に含めない")
  #benefit-panel(benefits)
  #pagebreak()
]
#header("内部留保（積立）の推移と計画", subtitle: "投資残高は積立ベース（評価変動は含まない見通し）")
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
  (str(y) + "年末の投資残高（予想）" + yen(balance-fy) + "円", "第4四半期の積立を加えた年末の残高。評価変動は含めず、積立ベースで表示している。"),
), size: 13pt)
#pagebreak()
#header("3ヶ年計画とKPI")
#data-table(15.24mm, 45.72mm, (48.3mm, 45.7mm, 43.2mm, 40.6mm), (
  ("", str(y) + "年（予想）", str(y + 1) + "年（計画）", str(y + 2) + "年（計画）"),
  ("収入", yen(forecast.income) + "円", "4,700,000円", "4,850,000円"),
  ("剰余", yen(fc-surplus) + "円", "1,350,000円", "1,450,000円"),
  ("純資産（年末）", yen(equity(cur-bs) + rem-surplus) + "円", "3,650,000円", "5,100,000円"),
), font: 11.5pt)
#data-table(200.66mm, 45.72mm, (51.6mm, 33.0mm, 38.1mm), (
  ("KPI（" + str(y) + "年）", "目標", str(q) + "Q実績"),
  ("貯蓄率（累計）", "20.0％", pct(savings-rate(ytd))),
  ("流動性（生活費の月数）", "6.0ヶ月", num(of-role(cur-bs, "cash") / (amount(ytd, living) / qm1), digits: 1) + "ヶ月"),
  ("給与比率", "85％以上", pct(share(amount(ytd, rec), income(ytd)))),
  ("還元性向", pct(return-policy.payout-floor, digits: 0) + "以上", pct(payout(ytd))),
  ("積立実行率", "100％", pct(share(saving.this-year.quarters.sum(), saving.this-year.monthly * qm1), digits: 0)),
), font: 11pt)
#bullets(17.78mm, 116.84mm, 304.8mm, (
  ("KPIの評価", "貯蓄率は賞与を含む累計で目標を上回る。流動性も目標の6か月分を上回っている。"),
), size: 12.5pt)
#pagebreak()
#header("剰余の長期推移と3ヶ年計画：2025年も2026年も当初計画を上回る", subtitle: "薄い棒は予想・計画")
#place(dx: 17.78mm, dy: 45.72mm, column-chart(300mm, 105mm, long-term.years.map(year => str(year) + "年"), (
  (name: "当初計画", color: CHART-BASE, values: long-term.initial-surplus),
  (name: "実績・最新見通し", color: ACCENT, values: long-term.surplus),
), labels: true, y-label: "剰余（万円）", faded: range(2, long-term.years.len())))
#bullets(17.78mm, 156mm, 304.8mm, (
  ("2025年は当初計画+15万円で着地、2026年は期初計画+15万円の見通し", "2027年以降は期初の計画を据え置く。自己還元を続けたうえでの剰余であり、年次決算で見直す。"),
), size: 12pt)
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
