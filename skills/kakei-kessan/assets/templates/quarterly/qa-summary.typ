#import "/lib/report.typ": *
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let (household, accounts) = yaml("../profile.yaml")
#let (period,) = data
#let y = period.year
#let q = period.quarter

#show: report.with(footer: [#household.name（#household.code）　#(y)年度第#(q)四半期 質疑応答要旨])

#align(right)[#period.published\ #household.name（コード番号　#household.code）]
#v(3mm)
#align(center, text(size: 14pt, weight: "bold")[#(y)年度 第#(q)四半期 決算説明会　質疑応答要旨])
#v(2mm)

本資料は、第#(q)四半期の決算を受けて開いた#(household.meeting)で出た質問と回答を、要旨としてまとめたものであります。

#let qa(topic, items) = {
  block(above: 6mm, below: 3mm, h2(topic))
  for (question, answer) in items {
    block(breakable: false, above: 3mm)[
      #text(weight: "bold")[Q．#question]\
      A．#answer
    ]
  }
}

#qa("1．収入", (
  ("〔質問を記載します。〕", "〔回答を記載します。〕"),
))

#qa("2．支出", (
  ("〔質問を記載します。〕", "〔回答を記載します。〕"),
))

#qa("3．配分", (
  ("〔質問を記載します。〕", "〔回答を記載します。〕"),
))

#text(size: 9pt)[（注）本資料は発言の逐語録ではなく、内容を整理した要旨であります。]
