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
  ("A社", "顧問・SaaS運用支援", "190,000 → 205,000", 1800000, 1620000, "4月に+7.9％改定。次回交渉は2027年4月"),
  ("B社", "保守（従量要素あり）", "85,000 → 95,000", 795000, 765000, "7月に改定。月により±5,000の変動"),
  ("C社", "保守", "45,000（据置）", 405000, 405000, "10月に範囲見直し、月40,000へ"),
  ("小口・単発保守", "都度対応", "―", 50000, 110000, "単発対応は減少"),
)
#let projects = (
  ("① 基幹システム改修", 1200000, 500000, "分割検収。残りは2027年1月に検収予定"),
  ("② EC連携開発", 610000, 610000, "第1四半期に検収済み"),
  ("③ コーポレートサイト改修", 180000, 180000, "第2四半期に検収済み"),
  ("④ 小口案件（計11件）", 510000, 510000, "都度検収。第2四半期に集中"),
  ("⑤ 予約管理システム", 450000, 0, "12月着手、2027年2月検収予定"),
)
#let top2 = contracts.slice(0, 2).map(c => c.at(3)).sum()

#cover-slide("FY" + str(y) + " " + str(q) + "Q", "FY" + str(y) + " " + str(q) + "Q Presentation Material", str(y) + "年度 第" + str(q) + "四半期（1月～" + str(qm1) + "月）決算説明資料", period.published, "※ 本資料の将来見通しに関する記述は、現時点の想定に基づくものであり、実際の結果と異なる場合があります。", org: household.name + "（" + household.kind + "）　コード番号：" + household.code)
#pagebreak()
#header("目次")
#plain-lines(22.86mm, 43.18mm, 292.1mm, (
  "1.　ハイライト",
  "2.　決算概要（損益・増減分析・貯蓄率の分解・財政状態・キャッシュ・フロー・資金配分）",
  "3.　収入の状況（契約別・案件別）",
  "4.　支出の状況（費目明細）",
  "5.　四半期推移と全体計画の進捗",
  "6.　予想の前提と感応度・重点施策・リスク",
  "7.　家族還元・内部留保と3ヶ年計画・KPI",
  "8.　参考資料",
), size: 16pt, gap: 3.2mm)
#pagebreak()
#header("ハイライト：単価改定と検収集中で剰余は前年比+23％")
#kpi(15.24mm, 40.64mm, 99.06mm, "累計収入", man(income(ytd), digits: 0), "万円", "前年比 " + signed-pct(growth(income(ytd), income(ly))) + "　計画比 " + signed-pct(growth(income(ytd), income(plan))))
#kpi(119.89mm, 40.64mm, 99.06mm, "累計剰余", man(surplus(ytd), digits: 0), "万円", "前年比 " + signed-pct(growth(surplus(ytd), surplus(ly))) + "　計画比 " + signed-pct(growth(surplus(ytd), surplus(plan))))
#kpi(224.54mm, 40.64mm, 99.06mm, "純資産・純資産比率", man(equity(cur-bs), digits: 0) + "万円", pct(share(equity(cur-bs), assets(cur-bs))), "前年度末比 " + man(diff(equity(cur-bs), equity(fys)), digits: 0, sign: true) + "万円")
#bullets(17.78mm, 91.44mm, 304.8mm, (
  ("継続契約は2件の単価改定が寄与", "A社（顧問）は4月に月19万円→20.5万円、B社（保守）は7月に月8.5万円→9.5万円へ改定。改定効果は累計+12万円、年間換算で+30万円。"),
  ("スポットは大型案件の分割検収が第3四半期に計上", "基幹システム改修（受注総額120万円）のうち50万円を9月に検収。残70万円は2027年1月検収予定で、受注残は合計115万円。"),
  ("物価高は増収で吸収", "食費は食材価格の上昇で前年比+5.9％。一方、未収金の回収が進み（45万円→5万円）、生活CFは106万円を確保した。"),
), size: 13.5pt)
#pagebreak()
#header("前回の宿題への回答：2件達成、流動性は未達")
#data-table(15.24mm, 45.72mm, (91.4mm, 60.9mm, 101.6mm, 54.1mm), (
  ("第2四半期で掲げた宿題", "目標", "第3四半期の結果", "判定"),
  ("B社の単価改定を実現する", "7月に改定", "月8.5万円→9.5万円へ改定", "達成"),
  ("前年度末の未収金を回収する", "回収の完了", "45万円→5万円", "達成"),
  ("流動性を積み増す", "生活費の6ヶ月分", num(of-role(cur-bs, "cash") / (amount(ytd, role("living-cost")) / qm1), digits: 1) + "ヶ月分", "未達（継続）"),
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
  ("収入比で見ると支出は87.0％", "前年同期88.7％から1.7pt改善。増収（+31万円）に対し増支（+19万円）を抑えたことが剰余の拡大要因。"),
  ("計画比でも収入・剰余ともに超過", "収入は計画比+12万円、剰余は+19万円。計画は第4四半期の検収集中を前提に保守的に置いていた。"),
), size: 13pt)
#pagebreak()
#header("剰余の増減分析（前年同期比）")
#place(dx: 17.78mm, dy: 44.45mm, bridge-chart(193.04mm, 100mm, bridge-items(accounts, ly, ytd, "前年同期\n累計剰余", "当期\n累計剰余"), cat-size: 9pt))
#bullets(218.44mm, 46.99mm, 106.68mm, (
  ("事業収入の増加 +310,000円", "継続+150,000円（A社改定+180,000円、B社改定+30,000円、小口の減少△60,000円）、スポット+155,000円、配当・利子等+5,000円。"),
  ("支出の増加 △190,000円", "家族還元+100,000円（普通+60,000円、特別+30,000円、記念+10,000円）、生活費+50,000円（食費+30,000円、光熱・通信+30,000円、住居+10,000円、その他△20,000円）、税社保+20,000円、事業経費+20,000円。グラフは影響の大きい科目順。"),
), size: 12pt, title: "増減の内訳")
#pagebreak()
#header("貯蓄率の逆ツリー：収入比で効いている支出を末端まで分解", subtitle: "第" + str(q) + "四半期累計。ptは前年同期との差")
#ratio-tree(accounts, ytd, ly, actions: (
  housing: "固定。次回の更新まで据え置き",
  food: "月5.5万円の上限を週次で確認する",
  utilities: "料金プランを年1回見直す",
  other-living: "衣料・日用品はまとめ買いを控える",
  family-return: "流動性が基準に届くまで年間予想を維持",
  business-expense: "SaaSの年払い切替を検討する",
  tax: "ふるさと納税を年内に実行する",
))
#pagebreak()
#header("財政状態：純資産は" + man(equity(cur-bs)) + "万円、内訳は繰越剰余金の積み上がり", subtitle: "単位：円")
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
  ("未収金は45万円→5万円へ回収が進展", "年度末に計上した事業収入の回収が完了し、流動資産の質が改善した。"),
), size: 12pt)
#pagebreak()
#header("キャッシュ・フロー（累計）：生活CF106万円を積立90万円に充当", subtitle: "単位：円")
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
  ("積立は生活CFの範囲内", "投資CF 90万円に対し生活CF 106万円。手元資金を減らさずに積立を増額できた。"),
  ("流動性は生活費の4.8ヶ月分", "現金及び預金等159万円÷生活費の月平均33.1万円。目標6ヶ月分へ向け積み増し中。"),
), size: 12pt)
#pagebreak()
#header("キャッシュ・アロケーション：稼いだお金を内部留保と家族還元に配分", subtitle: "第3四半期累計")
#let alloc = allocation(cf-cur, returned(ytd))
#place(dx: 15.24mm, dy: 47mm, allocation-chart(200mm, 118mm, alloc.sources, alloc.uses))
#bullets(226mm, 50.8mm, 99mm, (
  ("内部留保が最大の使い道", "NISA積立90万円。還元の後でも計画どおり実行した。"),
  ("家族還元は" + man(returned(ytd)) + "万円", "還元性向" + pct(payout(ytd)) + "。外食・こづかいの普通配当が中心。"),
  ("手元資金は積み増し", "流動性6ヶ月の到達を優先し、大型の特別配当は年末に寄せる。"),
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
#section-divider("02", "収入の状況", ("収入源別サマリー", "継続契約の内訳（契約別）", "スポット開発の案件別・受注残", "配当・利子等と投資残高"))
#pagebreak()
#header("収入源別：継続が土台、スポットが伸びをけん引", subtitle: "単位：円")
#let income-notes = (
  recurring: "単価改定2件が寄与（次ページ）",
  spot: "大型案件の検収が寄与（次々ページ）",
  dividend: "配当62,000円・利子8,000円",
)
#data-table(15.24mm, 49.53mm, (63.5mm, 35.6mm, 35.6mm, 25.4mm, 25.4mm, 122.7mm), (
  ("収入源", "前年同期", "当期", "前年比", "構成比", "コメント"),
  ..leaves(accounts.income).map(n => (n.label, yen(amount(ly, n)), yen(amount(ytd, n)), signed-pct(growth(amount(ytd, n), amount(ly, n))), pct(share(amount(ytd, n), income(ytd))), income-notes.at(n.key, default: ""))),
  ("収入合計", yen(income(ly)), yen(income(ytd)), signed-pct(growth(income(ytd), income(ly))), pct(1), ""),
), font: 11.5pt)
#place(dx: 17.78mm, dy: 110.49mm, column-chart(193.04mm, 66.04mm, q-labels,
  leaves(accounts.income).enumerate().map(((i, n)) => (name: n.label, color: SERIES.at(calc.rem(i, SERIES.len())), values: history.income-by.at(n.key))),
  stacked: true, totals: true, y-label: "収入（万円）", faded: range(q-labels.len() - 1)))
#side-note(218.44mm, 114.3mm, 106.68mm, "見方", ("・四半期ごとの変動はスポットの検収タイミングで生じる", "・継続比率" + pct(share(amount(ytd, role("stable-income")), income(ytd)), digits: 0) + "が安定性の土台"))
#pagebreak()
#header("継続契約の内訳：上位2契約で収入全体の53％", subtitle: "単位：円")
#let rec = role("stable-income")
#data-table(15.24mm, 49.53mm, (38.1mm, 53.3mm, 55.9mm, 38.1mm, 35.6mm, 87.1mm), (
  ("契約", "内容", "月額（改定前→後）", "当期累計", "前年同期", "コメント"),
  ..contracts.map(((a, b, c, d, e, f)) => (a, b, c, yen(d), yen(e), f)),
  (short-label(rec) + " 合計", "", "", yen(amount(ytd, rec)), yen(amount(ly, rec)), "前年比 " + signed-pct(growth(amount(ytd, rec), amount(ly, rec)))),
), font: 11pt)
#bullets(17.78mm, 130.81mm, 304.8mm, (
  ("改定効果は年間換算+30万円", "A社+18万円/年、B社+12万円/年。2027年4月の次回改定では+5％（年間+18万円）を提案予定。"),
  ("集中度は要注視", "A社・B社の2契約で収入全体の" + pct(share(top2, income(ytd)), digits: 0) + "（" + yen(top2) + "円）。分散が中期課題（リスクのページ参照）。"),
), size: 12.5pt)
#pagebreak()
#header("スポット開発の案件別：受注残は115万円", subtitle: "単位：円")
#let spot = account("spot")
#let order-total = projects.map(p => p.at(1)).sum()
#data-table(15.24mm, 49.53mm, (66.0mm, 38.1mm, 38.1mm, 38.1mm, 127.8mm), (
  ("案件", "受注額", "当期計上", "受注残", "状況"),
  ..projects.map(((a, o, b, s)) => (a, yen(o), yen(b), yen(o - b), s)),
  (spot.label + " 合計", yen(order-total), yen(amount(ytd, spot)), yen(order-total - amount(ytd, spot)), ""),
), font: 11pt)
#bullets(17.78mm, 130.81mm, 304.8mm, (
  ("受注残115万円が翌期の収入基盤", "①の70万円と⑤の45万円。第4四半期のスポット計上は小口中心の64.9万円を見込む。"),
  ("最大の変動要因は①の検収時期", "1ヶ月ずれると70万円の計上が翌期へ移る。進捗は週次で確認している。"),
), size: 12.5pt)
#pagebreak()
#header("配当・利子等と投資残高：評価は悪化も積立は計画どおり", subtitle: "単位：円")
#let div-node = account("dividend")
#data-table(15.24mm, 49.53mm, (66.0mm, 48.3mm, 48.3mm), (
  ("項目", "前年同期", "当期"),
  ("配当金", "58,000", "62,000"),
  ("　うち6月受取", "―", "38,000"),
  ("　うち9月受取", "―", "24,000"),
  ("利子等", "7,000", "8,000"),
  (short-label(div-node) + " 合計", yen(amount(ly, div-node)), yen(amount(ytd, div-node))),
), font: 11pt)
#let cost-start = of-role(fys, "investments") - of-role(fys, "valuation")
#let acquired = -cf.ytd.securities-purchase
#data-table(177.8mm, 49.53mm, (86.4mm, 59.2mm), (
  ("投資残高の動き", "金額"),
  ("期首残高（取得原価）", yen(cost-start)),
  ("当期の取得（積立）", yen(acquired)),
  ("期末残高（取得原価）", yen(cost-start + acquired)),
  (role("valuation").label, yen(of-role(cur-bs, "valuation"))),
  ("期末残高（時価）", yen(of-role(cur-bs, "investments"))),
), font: 11pt)
#bullets(17.78mm, 134.62mm, 304.8mm, (
  ("評価差額等は期首比△34万円", "相場要因によるもの。積立（月10万円）は価格変動にかかわらず計画どおり継続している。"),
  ("配当は年2回（6月・9月）に集中", "受取額は残高の増加に伴い緩やかに増加する見通し。"),
), size: 12.5pt)
#pagebreak()
#section-divider("03", "支出の状況", ("支出内訳サマリー", "生活費の明細", "税金・社会保険料と事業経費の明細"))
#pagebreak()
#header("支出内訳：生活費が6割、収入比は改善", subtitle: "単位：円")
#let expense-notes = (
  living: "物価上昇の影響（次ページ明細）",
  family-return: "外食・こづかい・旅行（家族還元のページ）",
  tax: "年金・国保・住民税（次々ページ）",
  business-expense: "外注・SaaS・機材（次々ページ）",
)
#data-table(15.24mm, 49.53mm, (58.4mm, 35.6mm, 35.6mm, 25.4mm, 25.4mm, 127.8mm), (
  ("カテゴリ", "前年同期", "当期", "前年比", "収入比", "コメント"),
  ..accounts.expense.map(n => (n.label, yen(amount(ly, n)), yen(amount(ytd, n)), signed-pct(growth(amount(ytd, n), amount(ly, n))), pct(share(amount(ytd, n), income(ytd))), expense-notes.at(n.key, default: ""))),
  ("支出合計", yen(expense(ly)), yen(expense(ytd)), signed-pct(growth(expense(ytd), expense(ly))), pct(share(expense(ytd), income(ytd))), "収入比は前年同期" + pct(share(expense(ly), income(ly))) + "から改善"),
), font: 11.5pt, highlight: 2)
#place(dx: 17.78mm, dy: 110.49mm, hbar-chart(193.04mm, 66.04mm, accounts.expense.map(short-label), (
  (name: "前年同期", color: CHART-PREV, values: accounts.expense.map(n => amount(ly, n))),
  (name: "当期", color: ACCENT, values: accounts.expense.map(n => amount(ytd, n))),
), x-label: "支出（万円、累計）"))
#side-note(218.44mm, 114.3mm, 106.68mm, "見方", ("・増加率は収入の伸び（" + signed-pct(growth(income(ytd), income(ly))) + "）を下回る", "・費目別の明細は次の2ページ"))
#pagebreak()
#header("生活費の明細：増加は食費と光熱・通信が中心", subtitle: "単位：円")
#let living = role("living-cost")
#let living-notes = (
  housing: "家賃85,000円×9ヶ月＝765,000円＋共益費等45,000円。固定費",
  food: "自炊・食材495,000円／稼働日の中食45,000円。食材価格の上昇が主因",
  utilities: "電気88,000／ガス37,000／水道32,000／携帯27,000／光回線49,000／端末分割72,000／サブスク等75,000",
  other-living: "衣料・日用品320,000／医療・健康180,000／交通210,000／通信教育・雑費92,300",
)
#let growth-row(label, n, note) = (label, yen(amount(ly, n)), yen(amount(ytd, n)), signed-pct(growth(amount(ytd, n), amount(ly, n))), note)
#data-table(15.24mm, 49.53mm, (43.2mm, 33.0mm, 33.0mm, 24.1mm, 174.8mm), (
  ("費目", "前年同期", "当期", "前年比", "明細・コメント"),
  ..living.children.map(c => growth-row(c.label, c, living-notes.at(c.key, default: ""))),
  growth-row(living.label + " 合計", living, "月平均" + yen(amount(ytd, living) / qm1) + "円"),
), font: 10.5pt, highlight: 2)
#bullets(17.78mm, 142.24mm, 304.8mm, (
  ("食費は月平均6万円", "上限管理の目安として月5.5万円を設定し、第4四半期から運用する（重点施策）。"),
), size: 12.5pt)
#pagebreak()
#header("税金・社会保険料と事業経費の明細", subtitle: "単位：円")
#let tax = account("tax")
#data-table(15.24mm, 49.53mm, (88.9mm, 62.2mm), (
  (tax.label, "当期"),
  ("国民年金（月17,510円）", "157,590"),
  ("国民健康保険", "232,410"),
  ("住民税", "180,000"),
  ("所得税（予定納税等）", "40,000"),
  ("合計", yen(amount(ytd, tax))),
), font: 11pt)
#let biz = account("business-expense")
#let biz-notes = (outsourcing: "（デザイン180,000／テスト120,000）", other-business: "（書籍・交通・消耗品）")
#let biz-details = (tools: (("SaaS・クラウド（月約15,000円）", 135000), ("機材・周辺機器", 105000)))
#data-table(174.0mm, 49.53mm, (91.4mm, 57.9mm), (
  (biz.label, "当期"),
  ..biz.children.map(c => ((c.label + biz-notes.at(c.key, default: ""), yen(amount(ytd, c))),) + biz-details.at(c.key, default: ()).map(((l, v)) => ("　" + l, yen(v)))).flatten().chunks(2),
  ("合計", yen(amount(ytd, biz))),
), font: 11pt)
#bullets(17.78mm, 134.62mm, 304.8mm, (
  ("税社保は収入連動で増加", "前年比+3.4％。来年は今年の収入増を受けて国保・住民税の増加が見込まれる。"),
  ("事業経費の収入比は14.0％で安定", "SaaSはドル建て契約を含み、為替の影響を受ける（外部要因）。"),
), size: 12.5pt)
#pagebreak()
#section-divider("04", "計画と見通し", ("四半期推移", "全体計画サマリと進捗", "予想の前提と感応度", "外部要因の変化と今後の見通し", "第4四半期の重点施策", "リスクと対応"))
#pagebreak()
#header("四半期推移：第3四半期は検収集中で剰余33万円")
#place(dx: 17.78mm, dy: 45.72mm, combo-chart(193.04mm, 86.11mm, q-labels,
  (name: "剰余（左軸）", color: ACCENT, values: q-surplus),
  (name: "収入（右軸）", color: INK, values: q-income),
  y-label: "剰余（万円）", y2-label: "収入（万円）", line-zero: false, faded: range(q-labels.len() - 1)))
#bullets(218.44mm, 48.26mm, 106.68mm, (
  ("剰余（棒）", "第3四半期は33万円と突出。これは基幹改修の検収50万円が集中したためで、一過性を含む。"),
  ("収入（折れ線）", "150万円台で安定推移。第3四半期は166万円。"),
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
  "・第" + str(q + 1) + "四半期の計画：収入" + yen(rem-income) + "円（継続" + yen(rem.recurring) + "円＋スポット" + yen(rem.spot) + "円＋配当等" + yen(rem.dividend) + "円）、支出" + yen(rem.expense) + "円（年末一時支出" + man(rem.one-off, digits: 0) + "万円を含む）、剰余" + yen(rem-surplus) + "円。",
  "・通期予想を上方修正した（詳細は「通期業績予想の修正に関するお知らせ」）。着地見込みは収入" + yen(landing-income) + "円・剰余" + yen(landing-surplus) + "円と、ほぼ予想どおり。",
), size: 12.5pt)
#pagebreak()
#header("予想の前提と感応度", subtitle: "基準額は累計を年換算した金額（資産は直近の残高）")
#sensitivity-panel(accounts, data.assumptions, data.sensitivity, ytd, qm1, cur-bs)
#plain-lines(17.78mm, 140mm, 304.8mm, (
  "・収入の2項目は、支出の項目より金額の影響が大きい。継続契約の維持が、剰余を守るうえで最も重要。",
  "・投資有価証券の価格変動は剰余には影響せず、評価差額等を通じて純資産に反映する。",
), size: 12.5pt)
#pagebreak()
#header("外部要因の変化と今後の見通し")
#data-table(15.24mm, 45.72mm, (50.8mm, 55.9mm, 99.1mm, 102.4mm), (
  ("項目", "期初の想定", "第3四半期までの状況", "今後の見通し"),
  ("食材・エネルギー価格", "前年比+3％程度", "食費+5.9％、電気料金も上昇", "高止まり。食費は月5.5万円の上限管理で対応"),
  ("為替（ドル円）", "150円前提", "155円前後。ドル建てSaaS費用が約8,000円増加", "150〜160円レンジを想定。年払い切替で影響を平準化"),
  ("受託開発需要", "堅調", "堅調。受注残115万円を確保", "第4四半期も堅調。2027年4月の単価改定交渉に注力"),
  ("投資環境", "緩やかな上昇", "評価差額等は△34万円と悪化", "短期的には不透明。積立は計画どおり継続"),
), font: 11pt)
#pagebreak()
#header("第4四半期の重点施策")
#data-table(15.24mm, 45.72mm, (55.9mm, 132.1mm, 68.6mm, 51.6mm), (
  ("施策", "内容", "金額インパクト", "時期"),
  ("大型案件の検収確実化", "基幹システム改修の残検収を計画どおり実施（週次で進捗確認）", "収入 +700,000円（2027年1月計上）", "12月〜1月"),
  ("新規案件の着手", "予約管理システム（受注45万円）の開発を開始", "受注 450,000円", "12月"),
  ("単価改定の準備", "A社・B社へ+5％の改定提案を準備", "年間 +180,000円", "2027年4月改定"),
  ("年末支出の実行", "年払い保険料60,000円・ふるさと納税50,000円・帰省40,000円", "支出 150,000円（予算内）", "12月"),
  ("食費の上限管理", "月5.5万円を目安に週次で確認", "年間 △60,000円", "10月開始済"),
  ("積立増額の判断", "月10万円→11万円への増額を年次決算で決定", "年間 +120,000円", "2027年1月"),
), font: 11pt)
#pagebreak()
#header("リスクと対応")
#data-table(15.24mm, 45.72mm, (81.3mm, 91.4mm, 135.4mm), (
  ("リスク", "影響", "対応"),
  ("収入の契約集中（上位2契約で53％）", "契約終了時は月30万円の収入減", "新規の継続契約を2027年に1件開拓。スポット受注残の確保を継続"),
  ("大型案件の検収遅延", "70万円の計上が翌期へずれる", "分割検収の交渉と週次の進捗確認。遅延時は支出計画を連動して見直す"),
  ("物価上昇の継続", "生活費が月+1万円で年間△12万円", "食費の上限管理、固定費（サブスク・通信）の年次見直し"),
  ("税社保の増加（来年）", "今年の収入増を受け国保・住民税が増加", "増加分を来年の月次予算に織り込む（月+8,000円程度を想定）"),
  ("相場の変動", "評価差額等が上下する", "積立は継続。短期の評価で売買判断をしない"),
), font: 11pt)
#pagebreak()
#header("家族還元の状況：累計" + man(returned(ytd)) + "万円、流動性が条件に未達", subtitle: "薄い棒は予想・計画")
#let living = role("living-cost")
#let liquidity = of-role(cur-bs, "cash") / (amount(ytd, living) / qm1)
#return-panel(return-node, long-term.years.map(str), long-term.return-by, long-term.surplus, return-policy, payout(ytd), liquidity, faded: range(3, long-term.years.len()))
#bullets(216mm, 88mm, 108mm, (
  ("還元性向は基準を充足", "累計" + pct(payout(ytd)) + "。通期の還元は" + yen(returns.plan) + "円を予定。"),
  ("特別配当は年末に判断", "流動性が6ヶ月に届くことを確認してから、帰省・年末旅行を実施する。"),
  ("累進配当を継続", "還元額は2023年以降、前年を下回っていない。"),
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
  (str(y) + "年末の予想" + yen(balance-fy) + "円", "第" + str(q) + "四半期末の時価" + yen(of-role(cur-bs, "investments")) + "円＋第" + str(q + 1) + "四半期の積立" + yen(saving-rest) + "円（評価変動ゼロ前提）。"),
  (str(y + 1) + "年は月" + man(saving.next-year.monthly, digits: 0) + "万円へ増額を計画", "年次決算で最終判断する。"),
), size: 13pt)
#pagebreak()
#header("3ヶ年計画とKPI")
#data-table(15.24mm, 45.72mm, (48.3mm, 45.7mm, 43.2mm, 40.6mm), (
  ("", str(y) + "年（予想）", str(y + 1) + "年（計画）", str(y + 2) + "年（計画）"),
  ("収入", yen(forecast.income) + "円", "6,900,000円", "7,200,000円"),
  ("剰余", yen(fc-surplus) + "円", "1,250,000円", "1,350,000円"),
  ("純資産（年末）", yen(equity(cur-bs) + rem-surplus) + "円", "5,600,000円", "6,800,000円"),
), font: 11.5pt)
#data-table(200.66mm, 45.72mm, (51.6mm, 33.0mm, 38.1mm), (
  ("KPI（" + str(y) + "年）", "目標", str(q) + "Q実績"),
  ("貯蓄率（累計）", "15.0％", pct(savings-rate(ytd))),
  ("流動性（生活費の月数）", "6.0ヶ月", num(of-role(cur-bs, "cash") / (amount(ytd, living) / qm1), digits: 1) + "ヶ月"),
  ("継続契約比率", "60％以上", pct(share(amount(ytd, rec), income(ytd)))),
  ("収入集中度（上位2契約）", "55％以下", pct(share(top2, income(ytd)), digits: 0)),
  ("還元性向", pct(return-policy.payout-floor, digits: 0) + "以上", pct(payout(ytd))),
  ("積立実行率", "100％", pct(share(saving.this-year.quarters.sum(), saving.this-year.monthly * qm1), digits: 0)),
), font: 11pt)
#bullets(17.78mm, 116.84mm, 304.8mm, (
  ("貯蓄率と流動性は目標未達の見通し", "第4四半期の検収集中で貯蓄率は改善するが、年間目標15％には届かない見込み。来年の計画に反映する。"),
  ("集中度・継続比率・積立実行率は達成", "収益の質に関するKPIは計画線で推移している。"),
), size: 12.5pt)
#pagebreak()
#header("剰余の長期推移と3ヶ年計画：2025年も2026年も当初計画を上回る", subtitle: "薄い棒は予想・計画")
#place(dx: 17.78mm, dy: 45.72mm, column-chart(300mm, 105mm, long-term.years.map(year => str(year) + "年"), (
  (name: "当初計画", color: CHART-BASE, values: long-term.initial-surplus),
  (name: "実績・最新見通し", color: ACCENT, values: long-term.surplus),
), labels: true, y-label: "剰余（万円）", faded: range(3, long-term.years.len())))
#bullets(17.78mm, 156mm, 304.8mm, (
  ("2025年は当初計画+7万円で着地、2026年は期初計画+20万円の見通し", "2027年以降は期初の計画を据え置き、年次決算で見直す。"),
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
