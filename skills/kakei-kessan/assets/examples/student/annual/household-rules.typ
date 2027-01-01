#import "/lib/report.typ": *
#import "/lib/ledger.typ": find-role
#let (household, accounts, return-policy) = yaml("../profile.yaml")
#let period = yaml("period.yaml")
#let has-return = find-role(accounts, "family-return") != none

#show: report.with(footer: [#household.name（#household.code）　家計規約], justify: true)

#let chapter(body) = block(above: 1.4em, below: 0.9em, h2(body))
#let article-number = counter("article")
#let numbers = ("一", "二", "三", "四", "五")
#let items(..entries) = pad(left: 2em, top: 0.65em, stack(spacing: 0.65em, ..entries.pos().enumerate().map(((i, entry)) => [#numbers.at(i)　#entry])))
#let article(title, ..paragraphs) = block(above: 1em, breakable: false, {
  article-number.step()
  text(weight: "bold")[（#title）]
  for (i, paragraph) in paragraphs.pos().enumerate() {
    block(above: 0.65em, below: 0.65em)[#if i == 0 [*第#context article-number.display()条*　] else [#("２", "３", "４", "５").at(i - 1, default: "")　]#paragraph]
  }
})

#align(center, text(size: 18pt, weight: "bold")[#household.name　家計規約])
#align(right)[制定　20○○年○月○日\ 最終改定　#period.submitted]

#chapter[第1章　総則]
#article("目的")[この規約は、#household.name（以下「当家計」という。）における開示の仕組みを整え、当家計の収支及び財産の状況を#(household.meeting)に対して適時かつ適切に明らかにすることにより、暮らしに関する意思決定を円滑にし、もつて世帯員の生活の安定に資することを目的とする。]
#article("定義", [この規約において「年次報告書」とは、第5条の規定により有価証券報告書の様式で作成する報告書をいう。], [この規約において「臨時報告」とは、第9条の規定による報告をいう。])
#article("事業年度")[当家計の事業年度は、毎年1月1日から12月31日までの1年とする。]

#chapter[第2章　決算と開示]
#article("月次及び四半期の決算", [当家計は、毎月の決算を翌月中に締める。], [当家計は、各四半期が経過したときは、翌月中に四半期の決算を締め、#(household.meeting)に報告する。])
#article("年次報告書の提出", [#(household.representative-title)は、事業年度ごとに、当家計の経理の状況その他暮らしに関する重要な事項を記載した年次報告書を、当該事業年度経過後3ヶ月以内に、#(household.meeting)に提出しなければならない。], [前項の場合において、やむを得ない理由により期間内に提出できないと認められるときは、あらかじめ#(household.meeting)の承認を受けた期間内に提出することができる。])
#article("訂正報告書", [年次報告書の記載に誤りがあることが分かつたときは、#(household.representative-title)は、訂正報告書を提出する。], [前項の訂正が重要な事項に関するものであるときは、その旨を世帯員に知らせる。])
#article("確認書")[#(household.representative-title)は、年次報告書の記載内容がこの規約に基づき適正であることを確認した旨を記載した確認書を、年次報告書と併せて提出することができる。]
#article("数値の適正性を確保する体制")[決算の数値は、次に掲げるところにより作成する。#items(
  [金額及び増減の理由は、明細その他の記録に基づき、推測で補わない。],
  [合計及び比率は、記録した金額から計算する。],
  [提出の前に、残高と収支の整合を検算する。],
)]
#article("臨時報告")[次に掲げる場合には、#(household.representative-title)は、遅滞なく、その内容を#(household.meeting)に報告する。#items(
  [年間の見通しを大きく修正するとき。],
  [大きな資産の取得又は借入れを行おうとするとき。],
  [収入の状況に重要な変化があつたとき。],
)]
#article("縦覧", [年次報告書、訂正報告書及び確認書は、提出した日から5年間、自宅に備え置き、世帯員の縦覧に供する。], [世帯員が秘密の保持を必要とする事項は、#(household.meeting)の承認を受けて、縦覧に供しないことができる。])
#article("監査")[当家計の決算書類は、公認会計士又は監査法人の監査証明を受けない。世帯員は、いつでも記録の確認を求めることができる。]

#chapter[第3章　意思決定と管理]
#article(household.meeting, [#(household.meeting)は、四半期ごとに開催し、決算の報告を受ける。], [次に掲げる事項は、#(household.meeting)で決める。#items(
  [年間の予算及び見通し],
  [大きな資産の取得及び借入れ],
  [この規約の改定],
)])
#if has-return {
  article("家族還元", [当家計は、外食、贈り物及び旅行などの支出を家族還元と位置づける。], [家族還元は、還元性向#pct(return-policy.payout-floor, digits: 0)以上を目安とする。], [特別配当（旅行・帰省）は、流動性が生活費の#num(return-policy.liquidity-floor, trim: true)ヶ月分以上ある場合に実施する。])
}
#article("情報の管理", [決算の資料は、世帯員のみが取り扱う。], [口座番号、カード番号及び暗証番号は、決算の資料に記載しない。])
#article("改定")[この規約は、#(household.meeting)の合意により改定する。]

#v(1.5em)
#h3[附則]

この規約は、20○○年○月○日から施行する。

#v(1.5em)
#h3[（参考）金融商品取引法との対応]
#v(0.5em)
#grid-table((1fr, 1fr), ("この規約", "参考にした条文"), numeric: false,
  ("第1条（目的）", "第1条（目的）"),
  ("第5条（年次報告書の提出）", "第24条（有価証券報告書の提出）"),
  ("第6条（訂正報告書）", "第24条の2"),
  ("第7条（確認書）", "第24条の4の2"),
  ("第8条（数値の適正性を確保する体制）", "第24条の4の4（内部統制報告書）"),
  ("第4条第2項・第9条（四半期の報告・臨時報告）", "第24条の5（半期報告書・臨時報告書）"),
  ("第10条（縦覧）", "第25条（公衆縦覧）"),
  ("第11条（監査）", "第193条の2（監査証明）"),
)

#v(1em)
#text(size: 9pt)[（注）本規約は、金融商品取引法の条文の組み立てをまねた家庭内の取決めの見本であり、法令に基づくものではありません。]
