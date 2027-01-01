#import "/lib/report.typ": *
#import "/lib/disclosure.typ": *
#import "/lib/model.typ": model
#let data = model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml"))
#let (household, accounts) = yaml("../profile.yaml")
#let (period, pl, bs) = data
#let acquisition = data.at("acquisition", default: none)
#let (role, of-role) = book(accounts)
#let living = role("living-cost")
#let cash = amount(bs.current, role("cash"))
#let monthly-living = amount(pl.ytd, living) / (period.quarter * 3)

#show: report.with(footer: [#household.name（#household.code）])

#align(right)[#period.published\ #household.name（#household.kind）\ コード番号　#household.code]
#v(4mm)
#align(center, text(size: 14pt, weight: "bold")[固定資産の取得に関するお知らせ])
#v(2mm)

#if acquisition == none [
  該当事項はありません。
] else [
  #let impact = acquisition-impact(acquisition, cash, monthly-living)
  当家計は、#(household.meeting)において、下記のとおり固定資産を取得することを決定しましたので、お知らせいたします。

  #align(center)[記]

  #h2[1．取得の理由]

  現在の乗用車は初度登録から11年が経過し、車検と修理の費用が増える見込みであります。燃費の良い車両に入れ替えることで、維持費を抑えるとともに、仕事の移動と帰省の安全性を確保いたします。

  #h2[2．取得する資産の概要]
  #grid-table((50mm, 100mm), ("項目", "内容"),
    ("資産の名称", acquisition.name),
    ("取得価額（見積）", yen(acquisition.cost) + "円"),
    ("取得予定時期", acquisition.scheduled),
    ("想定使用年数", str(acquisition.useful-years) + "年"),
    numeric: false,
  )

  #h2[3．資金計画]
  #align(right, text(size: 9.5pt)[（単位：円）])
  #grid-table((100mm, 50mm), ("調達の区分", "金額"),
    ..acquisition.funding.map(f => (f.label, yen(f.amount))),
    ("合計", yen(acquisition.funding.map(f => f.amount).sum())),
  )

  #h2[4．家計への影響]
  #grid-table((100mm, 50mm), ("指標", "値"),
    ("取得価額の年数按分と維持費の増減を合わせた年間負担", yen(impact.annual-cost) + "円"),
    ("同　1ヶ月当たり", yen(impact.monthly-cost) + "円"),
    ("手元資金の支出額", yen(impact.from-cash) + "円"),
    ("流動性（直近の残高で試算した取得前）", num(impact.liquidity-before, digits: 1) + "ヶ月"),
    ("流動性（同　取得後）", num(impact.liquidity-after, digits: 1) + "ヶ月"),
  )

  取得後の流動性は、家族還元政策で定める6ヶ月分を下回る試算となります。取得時期までに手元資金を積み増し、基準を満たせない場合は、取得の時期を見直します。

  #align(right)[以　上]
]
