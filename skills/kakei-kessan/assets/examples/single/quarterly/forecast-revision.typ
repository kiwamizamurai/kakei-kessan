#import "/lib/report.typ": *
#import "/lib/disclosure.typ": *
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let (household, accounts) = yaml("../profile.yaml")
#let (period, forecast, last-fiscal-year) = data
#let previous = data.at("previous-forecast", default: none)
#let y = period.year

#show: report.with(footer: [#household.name（#household.code）])

#align(right)[#period.published\ #household.name（#household.kind）\ コード番号　#household.code\ 問合せ先　#household.contact　TEL #household.tel]
#v(4mm)
#align(center, text(size: 14pt, weight: "bold")[通期業績予想の修正に関するお知らせ])
#v(2mm)

#if previous == none [
  #(y)年12月期の通期業績予想について、修正はありません。
] else [
  #(previous.announced)に公表した#(y)年12月期（1月1日～12月31日）の通期業績予想を、下記のとおり修正しましたので、お知らせいたします。

  #align(center)[記]

  #h2[1．通期業績予想の修正]
  #align(right, text(size: 9.5pt)[（単位：円）])
  #revision-table(previous, forecast, last-fiscal-year)

  #h2[2．修正の理由]

  収入面では、昇給後の給与の月額が300,000円となり、期初の想定（295,000円）を上回りました。また、6月の賞与の実績を踏まえ、年間の賞与が期初の想定（900,000円）を上回る940,000円となる見込みであります。

  支出面では、食費と光熱・通信費が価格上昇の影響を受けておりますが、固定費の見直し等により、全体では前回発表予想を下回る見込みであります。

  #assumption-table(data.at("assumptions", default: ()))

  #h2[3．自己還元予想]

  自己還元の年間予想は修正しません。剰余の上振れ分は、積立の増額と奨学金の繰上返済の原資に充当することを検討いたします。

  #text(size: 9pt)[（注）当家計では、剰余の予想が前回発表予想から10％以上変動する場合に、本お知らせを作成します。上記の予想は現時点で入手可能な情報に基づくものであり、実際の結果は異なる可能性があります。]

  #align(right)[以　上]
]
