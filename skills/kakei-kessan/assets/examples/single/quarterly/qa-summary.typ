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
#align(center, text(size: 14pt, weight: "bold")[#(y)年度 第#(q)四半期 決算　自問自答要旨])
#v(2mm)

本資料は、第#(q)四半期の決算を受けた自己点検で、世帯主が自らに投げかけた問いと回答を、要旨としてまとめたものであります。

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
  ("通期予想を上方修正したが、この水準は来年も続くと考えてよいか。", "給与の昇給分は続くと見ています。一方、賞与は勤務先の業績によって変わるため、来年の固定的な支出は給与の範囲で組みます。"),
  ("収入が給与に集中していることをどう考えるか。", "リスクと認識しています。受取配当・利子等はまだ小さいため、当面は生活費6ヶ月分の流動性と就業不能保険で備えます。"),
))

#qa("2．支出", (
  ("食費と光熱・通信費が増えている。対策は。", "価格上昇の影響が主因です。自炊を基本に食費を月単位で管理し、通信は料金プランを見直しました。"),
  ("固定費は見直したか。", "携帯電話の料金プランを変更し、利用の少ない動画配信とスポーツジムを解約して、公営プールに切り替えました。詳しくは月次決算説明資料に記載しています。"),
))

#qa("3．配分", (
  ("剰余が増えるなら、自己還元を増やさなくてよいか。", "年間の予想は480,000円で据え置きます。前年の456,000円を上回っており、累進配当の方針は守れています。"),
  ("手元資金が積み上がっている。どう使うか。", "流動性は目標の6ヶ月分を超えています。積立の増額と奨学金の繰上返済を、年次決算で決めます。"),
  ("自動二輪車の取得は、流動性に影響しないか。", "手元資金の支出は350,000円に抑え、残りは2027年の夏季賞与を充てます。取得後も6ヶ月分を上回る試算です。維持費が増える点は、交通費と合わせて毎月確認します。"),
))

#text(size: 9pt)[（注）本資料は一人で行った点検の記録を、内容ごとに整理した要旨であります。]
