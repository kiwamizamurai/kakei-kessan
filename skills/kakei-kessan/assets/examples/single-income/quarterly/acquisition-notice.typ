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

  現在の冷蔵庫と洗濯機は使用開始から10年以上が経過し、故障の懸念が高まっております。子の成長で食材の量と洗濯の回数が増えていることから、容量の大きい省エネ型の機種に入れ替え、電気代と水道代を抑えます。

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

  当家計の会計方針により、本件は器具備品として取得時に全額を費用処理し、貸借対照表には計上しません。年間負担の金額は、取得価額を想定使用年数で按分した参考値であります。

  取得後の流動性は、家族還元政策で定める6ヶ月分を下回る試算となります。取得は2027年6月の賞与の計上後とし、その時点で基準を満たせない場合は時期を見直します。

  #align(right)[以　上]
]
