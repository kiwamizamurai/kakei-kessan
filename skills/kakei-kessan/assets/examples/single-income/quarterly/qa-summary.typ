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
  ("賞与があるのに、剰余が大きく増えないのはなぜか。", "賞与は教育費の前払いや帰省などの一時支出に充てているためです。毎月の剰余は給与と児童手当の範囲で確保しています。"),
  ("収入が世帯主の給与に集中していることをどう考えるか。", "当家計で最大のリスクと認識しています。生活費の6ヶ月分の手元資金を保ち、就業不能保険と死亡保障を継続します。"),
))

#qa("2．支出", (
  ("通期予想を下方修正した理由は何か。", "学習塾の月謝改定と講習費に加え、食費と光熱・通信費の値上がりを反映しました。第4四半期の冬期講習と帰省の費用も見直しています。"),
  ("固定費は見直したか。", "携帯電話の料金プランを変更し、雑誌の定期購読を解約しました。一方で学習塾の値上げと通信教育の追加があり、月額の合計は年初より増えています。"),
))

#qa("3．配分", (
  ("剰余が減るなら、家族旅行や帰省を減らすべきではないか。", "年間の家族還元は予定どおり実施します。流動性が6ヶ月分を保っていることが条件で、下回る場合は特別配当の内容を見直します。"),
  ("冷蔵庫と洗濯機の買い替えは、家計に影響しないか。", "2027年6月の賞与を中心に支払い、手元資金からの支出は10万円に抑えます。実行の前に流動性の水準を改めて確認します。"),
))

#text(size: 9pt)[（注）本資料は発言の逐語録ではなく、内容を整理した要旨であります。]
