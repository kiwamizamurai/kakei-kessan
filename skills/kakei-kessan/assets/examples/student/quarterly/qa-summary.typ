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

本資料は、第#(q)四半期の決算を保護者と共有した場で出た質問と回答を、要旨としてまとめたものであります。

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
  ("アルバイトを増やして赤字を埋められないのか。", "学業を優先するため、通年で増やすことは考えていません。長期休暇に勤務を増やし、試験期は減らす前提で予定を組みます。"),
  ("通期の予想を下方修正した理由は何か。", "試験期の勤務減で収入が想定を下回り、生活費が想定を上回るためです。詳しくは「通期業績予想の修正に関するお知らせ」に記載しました。"),
))

#qa("2．支出", (
  ("生活費が増えている。何が大きいのか。", "累計の前年同期比では、就職活動の準備を含むその他生活費の増加が最も大きく、次が家賃の改定です。食費と光熱・通信費も価格上昇の影響を受けています。"),
  ("固定費は見直したか。", "携帯電話を学生プランに切り替え、使っていないフィットネスアプリを解約しました。一方で語学学習アプリを新たに契約しています。"),
))

#qa("3．配分と奨学金", (
  ("赤字なのに自己還元を続けるのか。", "前年より減配したうえで続けます。特別配当の帰省は、流動性が基準の2ヶ月分を満たしていることを確認して実施します。"),
  ("奨学金の残高は増え続けるのか。", "卒業までは増えます。借入れは必要な額にとどめ、残高と返済の見通しを四半期ごとに共有します。"),
  ("赤字でもNISAの積立を続けるのか。", "月3,000円に限って続けます。生活防衛資金が基準を下回る場合は、積立を先に止めます。"),
))

#text(size: 9pt)[（注）本資料は発言の逐語録ではなく、内容を整理した要旨であります。]
