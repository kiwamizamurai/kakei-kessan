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
  ("第3四半期の剰余が大きいのは、この水準が続くと考えてよいか。", "続くとは見ていません。基幹システム改修の分割検収50万円が9月に集中したためで、一過性の要因を含みます。継続契約の月額が当家計の収入の土台です。"),
  ("上位2契約への集中をどう考えるか。", "収入全体の約半分を占めており、リスクと認識しています。2027年中に継続契約を1件増やすことを目標にします。"),
))

#qa("2．支出", (
  ("食費が増えている。対策は。", "価格上昇の影響が主因です。月5.5万円を目安に、週次で確認する運用を10月から始めました。"),
  ("固定費は見直したか。", "携帯電話の料金プランを変更し、利用の少ない動画配信とスポーツジムを解約しました。詳しくは月次決算説明資料をご覧ください。"),
))

#qa("3．配分", (
  ("剰余が増えるなら、家族還元を増やせないか。", "今期の予想は据え置きます。流動性が基準の6ヶ月分に届いておらず、まず手元資金を積み増します。"),
  ("乗用車の買い替えは、流動性に影響しないか。", "取得時点の手元資金の支出は40万円に抑え、下取りと借入れを併用します。実行の前に、流動性の水準を改めて確認します。"),
))

#text(size: 9pt)[（注）本資料は発言の逐語録ではなく、内容を整理した要旨であります。]
