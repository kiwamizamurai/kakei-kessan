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
  ("仕送り", "保護者からの月次の給付", "", amount(pl.ytd, account("allowance")), amount(pl.ytd-last-year, account("allowance")), "最も安定した収入源"),
  ("アルバイト収入", "学業と両立する範囲での就労", "", amount(pl.ytd, account("part-time")), amount(pl.ytd-last-year, account("part-time")), "試験期に変動"),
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
  "6.　予想の前提と感応度・今後の見通し・重点施策・リスク",
  "7.　自己還元・積立と3ヶ年計画・KPI",
  "8.　参考資料",
), size: 16pt, gap: 3.2mm)
#pagebreak()
#header("ハイライト")
#kpi(15.24mm, 40.64mm, 99.06mm, "累計収入", man(income(ytd), digits: 0), "万円", "前年比 " + signed-pct(growth(income(ytd), income(ly))) + "　計画比 " + signed-pct(growth(income(ytd), income(plan))))
#kpi(119.89mm, 40.64mm, 99.06mm, "累計剰余", man(surplus(ytd), digits: 0), "万円", "前年比 " + signed-pct(growth(surplus(ytd), surplus(ly))) + "　計画比 " + signed-pct(growth(surplus(ytd), surplus(plan))))
#kpi(224.54mm, 40.64mm, 99.06mm, "純資産・純資産比率", man(equity(cur-bs), digits: 0) + "万円", pct(share(equity(cur-bs), assets(cur-bs))), "前年度末比 " + man(diff(equity(cur-bs), equity(fys)), digits: 0, sign: true) + "万円")
#bullets(17.78mm, 91.44mm, 304.8mm, (
  ("収入の状況", "累計収入1,142,000円（前年同期比+4.8％）。仕送り648,000円が安定収入、アルバイト収入494,000円が変動分。"),
  ("剰余・貯蓄率", "支出の伸び（+5.6％）が収入（+4.8％）を上回り、累計剰余は△121,000円、貯蓄率は△10.6％。不足は貸与奨学金で補填。"),
  ("トピック", "純資産は△233,000円。在学中の奨学金残高が資産を上回る状態が続くが、卒業後の就労による回復を見込む。通期の業績予想は下方修正した。"),
), size: 13.5pt)
#pagebreak()
#header("前回の宿題への回答：2件達成、赤字の縮小は未達")
#data-table(15.24mm, 45.72mm, (91.4mm, 60.9mm, 101.6mm, 54.1mm), (
  ("第2四半期で掲げた宿題", "目標", "第" + str(q) + "四半期の結果", "判定"),
  ("生活防衛資金を保つ", "生活費の2ヶ月分以上", num(of-role(cur-bs, "cash") / (amount(ytd, role("living-cost")) / qm1), digits: 1) + "ヶ月分", "達成"),
  ("少額の積立を続ける", "四半期" + yen(saving.this-year.monthly * 3) + "円", yen(saving.this-year.quarters.last()) + "円", "達成"),
  ("赤字を縮小する", "第2四半期の△38,000円より改善", yen(surplus(pl.quarter)) + "円", "未達（継続）"),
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
  ("収入比で見た支出", "支出の収入比は110.6％と、収入が生活費を下回る赤字構造。前年同期（109.7％）から拡大し、赤字幅が広がった。"),
  ("計画比の評価", "累計の赤字は計画△105,000円に対し△121,000円。生活費の増加が計画を上回ったため。"),
), size: 13pt)
#pagebreak()
#header("剰余の増減分析（前年同期比）")
#place(dx: 17.78mm, dy: 44.45mm, bridge-chart(193.04mm, 100mm, bridge-items(accounts, ly, ytd, "前年同期\n累計剰余", "当期\n累計剰余"), cat-size: 9pt))
#bullets(218.44mm, 46.99mm, 106.68mm, (
  ("収入の増減 " + signed(diff(income(ytd), income(ly))) + "円", "仕送り+18,000円、アルバイト収入+34,000円。"),
  ("支出の増減 " + signed(diff(expense(ytd), expense(ly))) + "円", "生活費+81,000円（その他生活費+45,000円、家賃+18,000円、食費+8,000円、光熱・通信費+6,000円、教材・書籍費+4,000円）、保険・公的負担+2,000円、自己還元△16,000円（普通△11,000円、記念△3,000円、特別△2,000円）。グラフは影響の大きい科目順。"),
), size: 12pt, title: "増減の内訳")
#pagebreak()
#header("貯蓄率の逆ツリー：支出の合計が収入を超えている", subtitle: "第" + str(q) + "四半期累計。ptは前年同期との差")
#ratio-tree(accounts, ytd, ly, actions: (
  rent: "固定費。卒業まで住み替えない",
  food: "自炊を基本に月の上限を決める",
  utilities: "料金プランを年1回見直す",
  books: "図書館と中古の教科書を使う",
  other-living: "就職活動の支出は予定を立ててから",
  family-return: "普通配当を抑えて減配を継続",
  insurance: "学生向けの保障に絞る",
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
  ("財政状態のポイント", "資産は現金及び預金等301,000円と投資有価証券（NISA）154,000円が中心。負債は奨学金（貸与）670,000円で、当期に135,000円増加した。純資産は△233,000円と負だが、これは在学中の奨学金残高が資産を上回るためである。"),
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
  ("キャッシュ・フローのポイント", "生活活動CFは△128,000円の資金不足。これを財務活動（貸与奨学金の受取）135,000円で補い、NISAへの少額積立27,000円を実行した。現金は生活費の2.3ヶ月分と薄く、奨学金の受取に依存している。"),
), size: 12pt)
#pagebreak()
#header("キャッシュ・アロケーション：奨学金と手元資金が支出を支える", subtitle: "第" + str(q) + "四半期累計")
#let alloc-names = ("借入等": "奨学金の受取", "家族還元": return-node.label, "内部留保（積立等）": "NISAへの積立")
#let alloc = allocation(cf-cur, returned(ytd), names: alloc-names)
#place(dx: 15.24mm, dy: 47mm, allocation-chart(200mm, 118mm, alloc.sources, alloc.uses))
#bullets(226mm, 50.8mm, 99mm, (
  ("内部留保はない", "還元の前でも生活活動は資金不足で、稼いだお金からの配分はできていない。"),
  ("自己還元は" + man(returned(ytd)) + "万円", "前年同期の" + man(returned(ly)) + "万円から減配。還元性向は算出不能。"),
  ("積立は習慣として継続", "投資CFは△" + yen(-cf-cur.at(1)) + "円。奨学金の借入れを増やさない少額にとどめる。"),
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
#side-note(218.44mm, 114.3mm, 106.68mm, "見方", ("・仕送りは一定、アルバイトの変動が四半期の収入を左右する", "・仕送り比率" + pct(share(amount(ytd, role("stable-income")), income(ytd)), digits: 0) + "が収入の土台"))
#pagebreak()
#header("収入の内訳", subtitle: "単位：円")
#let rec = role("stable-income")
#data-table(15.24mm, 49.53mm, (38.1mm, 53.3mm, 55.9mm, 38.1mm, 35.6mm, 87.1mm), (
  ("契約・案件", "内容", "", "当期累計", "前年同期", "コメント"),
  ..contracts.map(((a, b, c, d, e, f)) => (a, b, c, yen(d), yen(e), f)),
  ..projects.map(((a, o, b, s)) => (a, s, "", yen(b), "", "受注残 " + yen(o - b))),
  ("収入合計", "", "", yen(income(ytd)), yen(income(ly)), "前年比 " + signed-pct(growth(income(ytd), income(ly)))),
), font: 11pt)
#bullets(17.78mm, 130.81mm, 304.8mm, (
  ("仕送りとアルバイト", "仕送りが収入の約6割を占め安定、アルバイトは試験期に変動する。片方だけでは生活費を賄えない。"),
  ("不足は奨学金で補填", "収入が生活費に届かないため、不足分を貸与奨学金（JASSO第二種）の借入れで補っている。"),
), size: 12.5pt)
#pagebreak()
#header("投資残高（NISA）", subtitle: "単位：円")
#let cost-start = of-role(fys, "investments") - of-role(fys, "valuation")
#let acquired = -cf.ytd.at("securities-purchase", default: 0)
#data-table(15.24mm, 49.53mm, (86.4mm, 59.2mm), (
  ("投資残高の動き", "金額"),
  ("期首残高（取得原価）", yen(cost-start)),
  ("当期の取得（積立）", yen(acquired)),
  ("期末残高（取得原価）", yen(cost-start + acquired)),
  (role("valuation").label, yen(of-role(cur-bs, "valuation"))),
  ("期末残高（時価）", yen(of-role(cur-bs, "investments"))),
), font: 11pt)
#bullets(17.78mm, 134.62mm, 304.8mm, (
  ("投資のポイント", "投資有価証券（NISA）は毎月3,000円の少額積立を継続。将来に向けた投資習慣の形成が目的で金額は小さく、短期の売買は行わない。配当・利子等の収入はない。"),
), size: 12.5pt)
#pagebreak()
#section-divider("03", "支出の状況", ("支出内訳サマリー", "生活費の明細", "税金・社会保険料とその他の明細"))
#pagebreak()
#header("支出内訳サマリー", subtitle: "単位：円")
#let expense-notes = (
  living: "その他生活費・家賃の増加（次ページ）",
  family-return: "減配。普通配当を抑制",
  insurance: "学生向け医療保険",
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
  rent: "更新に伴う改定で月54,000円から56,000円へ",
  food: "自炊・食材のみ。価格上昇の影響",
  utilities: "電気・ガス料金の上昇",
  books: "専門科目の教科書",
  other-living: "就職活動の準備（衣服・交通費）が増加",
)
#let growth-row(label, n, note) = (label, yen(amount(ly, n)), yen(amount(ytd, n)), signed-pct(growth(amount(ytd, n), amount(ly, n))), note)
#data-table(15.24mm, 49.53mm, (43.2mm, 33.0mm, 33.0mm, 24.1mm, 174.8mm), (
  ("費目", "前年同期", "当期", "前年比", "明細・コメント"),
  ..living.children.map(c => growth-row(c.label, c, living-notes.at(c.key, default: ""))),
  growth-row(living.label + " 合計", living, "月平均" + yen(amount(ytd, living) / qm1) + "円"),
), font: 10.5pt, highlight: 2)
#bullets(17.78mm, 142.24mm, 304.8mm, (
  ("生活費のポイント", "家賃が最大の固定費。食費・光熱費は価格の上昇で増え、就職活動の準備でその他生活費も増えている。アルバイトの時間を増やしにくいため、支出の抑制が家計管理の中心となる。"),
), size: 12.5pt)
#pagebreak()
#header("保険・公的負担の明細", subtitle: "単位：円")
#let other-expense = accounts.expense.slice(1).filter(n => n.key != return-node.key)
#data-table(15.24mm, 49.53mm, (88.9mm, 62.2mm), (
  ("費目", "当期累計"),
  ..other-expense.map(n => (n.label, yen(amount(ytd, n)))),
), font: 11pt)
#bullets(17.78mm, 110mm, 304.8mm, (
  ("その他支出のポイント", "保険・公的負担は、学生向けの医療保険等が中心。国民年金は学生納付特例により納付を猶予しており、負担は最小限にとどまる。"),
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
  ("剰余（棒）", "各四半期とも赤字。試験期・長期休暇でアルバイトが減ると赤字が拡大する。"),
  ("収入（折れ線）", "仕送りは一定で、アルバイトの変動が四半期の収入を上下させる。"),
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
  "・第" + str(q + 1) + "四半期の計画：収入" + yen(rem-income) + "円、支出" + yen(rem.expense) + "円、剰余" + yen(rem-surplus) + "円（自己還元" + yen(returns.plan - returned(ytd)) + "円を含む）。",
  "・通期予想を下方修正した（詳細は「通期業績予想の修正に関するお知らせ」）。着地見込みは収入" + yen(landing-income) + "円・剰余" + yen(landing-surplus) + "円。",
), size: 12.5pt)
#pagebreak()
#header("予想の前提と感応度", subtitle: "基準額は累計を年換算した金額（資産は直近の残高）")
#sensitivity-panel(accounts, data.assumptions, data.sensitivity, ytd, qm1, cur-bs)
#plain-lines(17.78mm, 140mm, 304.8mm, (
  "・影響が最も大きいのはアルバイト収入の減少。試験期の前に勤務の予定を組み、減少分を見込んでおく。",
  "・投資有価証券の価格変動は剰余に影響せず、評価差額等を通じて純資産に反映する。",
), size: 12.5pt)
#pagebreak()
#header("今後の見通し")
#data-table(15.24mm, 45.72mm, (50.8mm, 55.9mm, 99.1mm, 102.4mm), (
  ("項目", "期初の想定", "当四半期までの状況", "今後の見通し"),
  ("食料・エネルギー価格", "前年比+2％程度", "想定を上回り食費・光熱費が上昇", "高止まり。自炊中心で食費を管理する"),
  ("アルバイト収入", "学業優先で横ばい", "試験期に減少、夏季に増加", "長期休暇に増やすが、学業との両立が前提"),
  ("奨学金", "貸与を計画どおり継続", "計画どおり借入れを実行", "必要額のみ借入れ、残高の増加を抑制する"),
), font: 11pt)
#pagebreak()
#header("重点施策")
#data-table(15.24mm, 45.72mm, (55.9mm, 132.1mm, 68.6mm, 51.6mm), (
  ("施策", "内容", "金額インパクト", "時期"),
  ("自炊・節約の徹底", "食費・光熱費を月単位で上限管理する", "年間 数万円の圧縮", "随時"),
  ("長期休暇のアルバイト", "夏季・春季休暇に就労時間を増やす", "収入 +数万円／期", "長期休暇"),
  ("自己還元の減配", "普通配当を抑え、帰省は予定どおり実施する", "年間 " + yen(returns.plan) + "円以内", "通年"),
  ("奨学金の借入れ抑制", "必要最小限の借入れにとどめる", "将来の返済負担の軽減", "年次で見直し"),
), font: 11pt)
#pagebreak()
#header("リスクと対応")
#data-table(15.24mm, 45.72mm, (81.3mm, 91.4mm, 135.4mm), (
  ("リスク", "影響", "対応"),
  ("収入が生活費に届かない", "赤字が継続し、奨学金残高が膨らむ", "支出の抑制とアルバイトの計画的な確保"),
  ("アルバイトの不安定", "試験期・体調不良で収入が途絶える", "生活防衛資金の確保、仕送りとの調整"),
  ("卒業後の返済負担", "貸与奨学金の返済が将来の家計を圧迫する", "借入れを必要額に抑え、残高を把握しておく"),
), font: 11pt)
#pagebreak()
#header("自己還元の状況：累計" + man(returned(ytd)) + "万円、在学中は減配", subtitle: "薄い棒は予想・計画")
#let living = role("living-cost")
#let liquidity = of-role(cur-bs, "cash") / (amount(ytd, living) / qm1)
#place(dx: 15.24mm, dy: 42mm, return-chart(196mm, 100mm, long-term.years.map(str), return-series(return-node, long-term.return-by), return-ratios(return-node, long-term.return-by, long-term.surplus), faded: range(2, long-term.years.len()), y-label: return-node.label + "（万円）"))
#data-table(216mm, 49.53mm, (48mm, 22mm, 20mm, 18mm), (("還元方針", "基準", "実績", "判定"), ..policy-rows(return-policy, payout(ytd), liquidity)), font: 10pt)
#bullets(216mm, 88mm, 108mm, (
  ("還元性向は未充足", "還元前でも赤字のため算出できない。2027年も同じ見通しで、黒字化する2028年の計画で基準を満たす。"),
  ("2026年は減配", "通期" + yen(returns.plan) + "円と、前年の" + yen(return-totals(return-node, returns.quarters.last-year).sum()) + "円を下回る予定。"),
  ("特別配当は流動性で判断", "基準を満たしているため、年末の帰省は実施する。"),
), size: 11.5pt)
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
  (str(y) + "年末の投資残高（予想）" + yen(balance-fy) + "円", "第4四半期の少額積立を加えた年末の残高（取得原価ベース）。金額は小さいが、将来に向けた投資習慣として継続する。"),
), size: 13pt)
#pagebreak()
#header("3ヶ年計画とKPI")
#data-table(15.24mm, 45.72mm, (48.3mm, 45.7mm, 43.2mm, 40.6mm), (
  ("", str(y) + "年（予想）", str(y + 1) + "年（計画）", str(y + 2) + "年（計画）"),
  ("収入", yen(forecast.income) + "円", "1,600,000円", "2,200,000円"),
  ("剰余", yen(fc-surplus) + "円", "△120,000円", "300,000円"),
  ("純資産（年末）", yen(equity(cur-bs) + rem-surplus) + "円", "△395,000円", "△95,000円"),
  (return-node.label, yen(returns.plan) + "円", ..range(3, 5).map(i => yen(return-totals(return-node, long-term.return-by).at(i)) + "円")),
), font: 11.5pt)
#data-table(200.66mm, 45.72mm, (51.6mm, 33.0mm, 38.1mm), (
  ("KPI（" + str(y) + "年）", "目標", str(q) + "Q実績"),
  ("貯蓄率（累計）", "△5.0％", pct(savings-rate(ytd))),
  ("流動性（生活費の月数）", "2.0ヶ月", num(of-role(cur-bs, "cash") / (amount(ytd, living) / qm1), digits: 1) + "ヶ月"),
  ("仕送り比率", "50％前後", pct(share(amount(ytd, rec), income(ytd)))),
  ("還元性向（黒字化後）", pct(return-policy.payout-floor, digits: 0) + "以上", pct(payout(ytd))),
  ("積立実行率", "100％", pct(share(saving.this-year.quarters.sum(), saving.this-year.monthly * qm1), digits: 0)),
), font: 11pt)
#bullets(17.78mm, 116.84mm, 304.8mm, (
  ("KPIの評価", "貯蓄率は構造的に赤字で、当面の目標は赤字の縮小。流動性は2.3ヶ月と薄く、生活防衛資金の確保が課題。支出の抑制とアルバイトの計画的な確保で、赤字の拡大を抑える。"),
), size: 12.5pt)
#pagebreak()
#header("剰余の長期推移と3ヶ年計画：黒字化は2028年の計画", subtitle: "薄い棒は予想・計画")
#place(dx: 17.78mm, dy: 45.72mm, column-chart(300mm, 105mm, long-term.years.map(year => str(year) + "年"), (
  (name: "当初計画", color: CHART-BASE, values: long-term.initial-surplus),
  (name: "実績・最新見通し", color: ACCENT, values: long-term.surplus),
), labels: true, y-label: "剰余（万円）", faded: range(2, long-term.years.len())))
#bullets(17.78mm, 156mm, 304.8mm, (
  ("2024年・2025年は当初計画より赤字が大きく着地、2026年も当初計画を下回る見通し", "2027年以降は期初の計画を据え置き、年次決算で見直す。"),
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
