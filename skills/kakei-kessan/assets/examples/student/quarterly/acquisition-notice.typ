#import "/lib/report.typ": *
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let (household, accounts) = yaml("../profile.yaml")
#let (period,) = data

#show: report.with(footer: [#household.name（#household.code）])

#align(right)[#period.published\ #household.name（#household.kind）\ コード番号　#household.code]
#v(4mm)
#align(center, text(size: 14pt, weight: "bold")[固定資産の取得に関するお知らせ])
#v(2mm)

該当事項はありません。

#v(3mm)
（補足）当家計が見積時価で資産に計上するのは、車両及び住宅に限っております。いずれも取得の予定はありません。パソコン・家具・家電は取得時に費用として処理するため、卒業後に想定しているパソコンの更新も、本お知らせの対象外であります。
