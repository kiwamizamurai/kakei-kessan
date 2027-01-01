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
  当家計は、世帯主の自己点検において、下記のとおり固定資産を取得することを決定しましたので、お知らせいたします。

  #align(center)[記]

  #h2[1．取得の理由]

  通勤の経路で公共交通機関の乗り換えが多く、移動に時間がかかっております。自動二輪車の取得により通勤の時間を短くするとともに、休日や帰省の移動の選択肢を広げます。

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

  取得後の流動性は、自己還元政策で定める6ヶ月分を上回る試算であります。取得した車両は、見積時価により固定資産に計上する予定であります。維持費には、任意保険、駐輪場、燃料及び点検の費用から、減少する交通費を差し引いた額を見込んでおります。

  #align(right)[以　上]
]
