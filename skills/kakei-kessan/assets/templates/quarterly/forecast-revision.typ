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

  〔収入と支出の見通しが変わった理由を記載します。〕

  #assumption-table(data.at("assumptions", default: ()))

  #h2[3．家族還元予想]

  〔家族還元の年間予想を修正するかどうかと、剰余の増減分の扱いを記載します。〕

  #text(size: 9pt)[（注）当家計では、剰余の予想が前回発表予想から10％以上変動する場合に、本お知らせを作成します。上記の予想は現時点で入手可能な情報に基づくものであり、実際の結果は異なる可能性があります。]

  #align(right)[以　上]
]
