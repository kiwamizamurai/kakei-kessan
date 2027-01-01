#import "/lib/ledger.typ": *
#import "/lib/period.typ": shift-month

#let skeleton(kind, year, part) = {
  let (accounts,) = yaml("/periods/profile.yaml")
  let zero(nodes) = leaves(nodes).map(n => (n.key, 0)).to-dict()
  let flat = (income: 0, expense: 0)
  let position = zero(accounts.assets) + zero(accounts.liabilities) + zero(accounts.equity)
  let flows = zero(accounts.cash-flow) + (opening: 0)
  let oci = oci-nodes(accounts).map(n => (n.key, 0)).to-dict()
  let basics = (members: (current: 1, fiscal-year-start: 1), bank-accounts: (current: 1, fiscal-year-start: 1))
  let money = zero(accounts.income) + zero(accounts.expense)
  let past = (income: 0, expense: 0)
  let income-leaves = leaves(accounts.income)

  if kind == "monthly" {
    let months = (shift-month(year, part, 0),)
    (
      period: (year: year, month: part, months: 1, published: str(shift-month(year, part, 1).year) + "年" + str(shift-month(year, part, 1).month) + "月○日", annual-report-due: str(year + 1) + "年2月○日"),
      pl: (current: money, previous: money, budget: money, next-budget: flat, last-year: money, ytd: money, ytd-last-year: money),
      other-comprehensive: (current: oci, previous: oci, ytd: oci, ytd-last-year: oci),
      bs: (current: position, previous: position, fiscal-year-start: position),
      cf: (current: flows, previous: flows),
      saving: (this-year: (monthly: 0, current: 0, ytd: 0, plan: 0), last-year: (monthly: 0, current: 0, ytd: 0, plan: 0)),
      forecast: flat,
      last-fiscal-year: flat,
      basics: basics,
      segment: (allocated: (), cost: (current: (:), previous: (:))),
      history: (
        labels: (str(part),),
        rows: (str(year) + "年 " + str(part) + "月",),
        income: (0,),
        surplus: (0,),
        net-assets: (0,),
        income-by: income-leaves.map(n => (n.key, (0,))).to-dict(),
      ),
    )
  } else if kind == "quarterly" {
    (
      period: (year: year, quarter: part, months: 3, published: str(if part == 4 { year + 1 } else { year }) + "年" + str(calc.rem(part * 3, 12) + 1) + "月○日", annual-report-due: str(year + 1) + "年2月○日"),
      pl: (ytd: money, ytd-last-year: money, quarter: money, quarter-last-year: money, plan-ytd: flat),
      other-comprehensive: (ytd: oci, ytd-last-year: oci),
      bs: (current: position, fiscal-year-start: position, last-year-quarter-end: position),
      cf: (ytd: flows, ytd-last-year: flows),
      saving: (two-years-ago: (monthly: 0, annual: 0, balance: 0), last-year: (monthly: 0, quarters: (0, 0, 0, 0)), this-year: (monthly: 0, quarters: range(part).map(_ => 0), plan: 0), next-year: (monthly: 0)),
      forecast: flat + (remaining: (expense: 0, one-off: 0)),
      last-fiscal-year: flat,
      basics: basics,
      segment: (allocated: (), cost: (ytd: (:), ytd-last-year: (:))),
      history: (quarters: ((year, part),), income-by: income-leaves.map(n => (n.key, (0,))).to-dict(), expense: (0,)),
      monthly: (income: (0, 0, 0), surplus: (0, 0, 0), net-assets: (0, 0, 0)),
    )
  } else {
    (
      period: (year: year, submitted: str(year + 1) + "年2月○日"),
      filing: (basis: "家計規約第○条", inspection-place: "自宅書斎"),
      pl: (current: money, previous: money),
      other-comprehensive: (current: oci, previous: oci),
      bs: (current: position, previous: position),
      cf: (current: flows, previous: flows),
      history: (
        years: (year - 1, year),
        income: (0, 0),
        surplus: (0, 0),
        other-comprehensive: (0, 0),
        net-assets: (0, 0),
        total-assets: (0, 0),
        cash-flow: accounts.cash-flow.map(g => (g.key, (0, 0))).to-dict(),
        cash-end: (0, 0),
        living-cost: (0, 0),
        saving: (0, 0),
        members: (1, 1),
      ),
      segment: (allocated: (), cost: (current: (:))),
      securities-detail: (),
      borrowings: (),
      details: (:),
      equipment: (),
      equipment-plans: (),
    )
  }
}

#let starter(kind, year, part, previous-dir) = {
  let (accounts,) = yaml("/periods/profile.yaml")
  let zero(nodes) = leaves(nodes).map(n => (n.key, 0)).to-dict()
  let period = (year: year) + (if kind == "monthly" { (month: part) } else { (quarter: part) })
  let out = (
    period: period,
    pl: (current: zero(accounts.income) + zero(accounts.expense)),
    bs: (current: leaves(accounts.assets + accounts.liabilities).map(n => (n.key, none)).to-dict()),
  )
  if previous-dir != "" {
    let prior = yaml(previous-dir + "/data.yaml")
    let total(nodes, values) = { let t = sum-of(values, nodes); if t == none { 0 } else { t } }
    let income = total(accounts.income, prior.pl.current)
    let expense = total(accounts.expense, prior.pl.current)
    let net = total(accounts.assets, prior.bs.current) - total(accounts.liabilities, prior.bs.current)
    let label = if kind == "monthly" { str(prior.period.month) + "月" } else { str(prior.period.quarter) + "Q" }
    out.pl.insert("previous", prior.pl.current)
    out.bs.insert("previous", prior.bs.current)
    for key in ("fixed-costs", "forecast") {
      if key in prior and (key != "forecast" or prior.period.year == year) { out.insert(key, prior.at(key)) }
    }
    out.insert("history", prior.at("history", default: ()) + ((label: label, income: income, expense: expense, net: net),))
  }
  out
}

#let promote(kind, year, part, source) = {
  let out = skeleton(kind, year, part)
  let old = yaml(source)
  let same = old.period.at(if kind == "monthly" { "month" } else { "quarter" }) == part and old.period.year == year
  let fill(base, values) = base + values.pairs().filter(((k, v)) => v != none).to-dict()
  let current = if kind == "monthly" { "current" } else { "quarter" }
  if same {
    out.pl.insert(current, fill(out.pl.at(current), old.pl.current))
    out.bs.insert("current", fill(out.bs.current, old.bs.current))
    if kind == "monthly" and "previous" in old.pl {
      out.pl.insert("previous", fill(out.pl.previous, old.pl.previous))
      out.bs.insert("previous", fill(out.bs.previous, old.bs.previous))
    }
  } else if kind == "monthly" {
    out.pl.insert("previous", fill(out.pl.previous, old.pl.current))
    out.bs.insert("previous", fill(out.bs.previous, old.bs.current))
  }
  for key in ("fixed-costs",) {
    if key in old { out.insert(key, old.at(key)) }
  }
  if "forecast" in old and old.period.year == year { out.insert("forecast", out.forecast + old.forecast) }
  out
}
