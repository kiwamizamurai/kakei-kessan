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
  ("通期予想を上方修正した主な理由は何か。", "4月の昇給と副業収入の増加で収入が期初の見込みを上回ること、支出が見込みを下回ることの両方です。剰余は前回予想の335万円から約374万円へ見直しました。"),
  ("2人の給与への集中をどう考えるか。", "収入の大半を給与が占めており、どちらかの休職や時短勤務はリスクと認識しています。生活費6ヶ月分の流動性と保険で備えます。"),
))

#qa("2．支出", (
  ("食費が増えている。対策は。", "価格上昇の影響が主因です。月7万円の予算を置き、週末にまとめて献立と買い物を確認します。"),
  ("子どもの成長で教育費は増えないか。", "増える前提で見ています。習い事は年度初めに続けるかどうかを家族で確認し、進学の費用は積立で準備します。"),
  ("固定費は見直したか。", "携帯電話2回線の料金プランを変更し、英会話教室とウォーターサーバーを解約しました。詳しくは月次決算説明資料をご覧ください。"),
))

#qa("3．配分", (
  ("剰余が増えるなら、家族還元を増やせないか。", "今期の予想は据え置きます。上振れ分は、積立の増額と住宅ローンの繰上返済の原資を優先して検討します。"),
  ("内窓の設置は、流動性に影響しないか。", "手元資金の支出は55万円で、支出後も基準の6ヶ月分を上回る試算です。補助金が受けられない場合は、時期を改めて確認します。"),
  ("自動車の購入はどうするのか。", "2028年の検討事項のままで、今回の決定には含みません。"),
))

#text(size: 9pt)[（注）本資料は発言の逐語録ではなく、内容を整理した要旨であります。]
