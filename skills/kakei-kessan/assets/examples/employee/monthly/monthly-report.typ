#import "/lib/report.typ": *
#import "/lib/disclosure.typ": *
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let (household, accounts) = yaml("../profile.yaml")
#let (period, history) = data
#let y = period.year
#let m = period.month

#show: report.with(footer: [#household.name（#household.code）　#(y)年#(m)月度 月次情報], margin: (x: 12mm, top: 14mm, bottom: 12mm))
#set page(flipped: true)

#align(right, text(size: 9.5pt)[#period.published\ #household.name（コード番号　#household.code）])
#align(center, text(size: 15pt, weight: "bold")[#(y)年#(m)月度　月次情報〔家計基準〕])

#if "expense-by" in history and "last-year" in history [
  #text(font: SANS, monthly-rate-table(accounts, history, counts: data.at("counts", default: ())))

  #h3[◎#(m)月度のトピックス]

  収入は世帯主・配偶者の給与と副業収入が前年同月を上回り、全体で6.9％増となりました。支出は税金・社会保険料が前年同月を下回った一方、食料品等の値上がりで生活費が4.8％増え、全体では1.6％増であります。外食・こづかいは回数が9回から7回に減り、1回当たりの単価が上がりました。平日の外食を控え、週末の家族4人の食事にまとめた結果であります。

  #text(size: 8.5pt)[（注）1．前年同月比は、前年の同じ月を100とした値であります。　2．数値は速報値であり、明細の確定により変わる場合があります。　3．本資料は家計の任意開示であり、第三者によるレビューの対象外であります。]
] else [
  該当するデータ（`history.expense-by`、`history.last-year`）がありません。
]
