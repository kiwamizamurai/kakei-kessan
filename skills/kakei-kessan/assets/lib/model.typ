#import "ledger.typ": *
#import "period.typ": shift-month, quarter-months

#let month-id(year, month) = str(year) + "-" + (if month < 10 { "0" } else { "" }) + str(month)

#let _span(year, first, last) = range(first, last + 1).map(m => (year, m))

#let _records(book, span) = span.map(((y, m)) => book.records.months.at(month-id(y, m), default: none)).filter(r => r != none)

#let _record(book, year, month) = book.records.months.at(month-id(year, month), default: none)

#let _year(book, year) = book.records.at("years", default: (:)).at(str(year), default: none)

#let _plan(book, year) = book.plans.at(str(year), default: (:))

#let _covers(values, node) = node.key in values or node.at("children", default: ()).any(c => _covers(values, c))

#let _add(a, b) = {
  let out = a
  for (k, v) in b { if v != none { out.insert(k, out.at(k, default: 0) + v) } }
  out
}

#let _sum-pl(book, parts) = {
  let nodes = book.accounts.income + book.accounts.expense
  let sums = (:)
  for n in leaves(nodes) {
    let values = parts.map(p => p.at(n.key, default: none)).filter(v => v != none)
    if values.len() > 0 { sums.insert(n.key, values.sum()) }
  }
  for e in walk(nodes).filter(e => "children" in e.node).rev() {
    let group = e.node
    let coarse = parts.any(p => group.key in p and not group.children.any(c => _covers(p, c)))
    if coarse {
      sums.insert(group.key, parts.map(p => amount(p, group)).filter(v => v != none).sum(default: 0))
      for child in walk(group.children) { let _ = sums.remove(child.node.key, default: none) }
    }
  }
  for (key, side-nodes) in (income: book.accounts.income, expense: book.accounts.expense) {
    if parts.any(p => key in p) {
      sums.insert(key, parts.map(p => side(p, key, side-nodes)).filter(v => v != none).sum(default: 0))
    }
  }
  sums
}

#let _zero-pl(book) = leaves(book.accounts.income + book.accounts.expense).map(n => (n.key, 0)).to-dict()

#let _zero-bs(book) = leaves(book.accounts.assets + book.accounts.liabilities + book.accounts.equity).map(n => (n.key, 0)).to-dict()

#let _zero-oci(book) = oci-nodes(book.accounts).map(n => (n.key, 0)).to-dict()

#let _flows(book, span) = {
  let parts = _records(book, span).map(r => r.at("pl", default: (:)))
  if parts.len() == 0 { _zero-pl(book) } else { _sum-pl(book, parts) }
}

#let _year-flows(book, year) = {
  let months = _records(book, _span(year, 1, 12))
  let summary = _year(book, year)
  if summary != none and "pl" in summary { summary.pl } else if months.len() > 0 { _sum-pl(book, months.map(r => r.at("pl", default: (:)))) } else { none }
}

#let _totals(book, values) = {
  if values == none { return (income: 0, expense: 0) }
  (
    income: { let v = income-of(book.accounts, values); if v == none { 0 } else { v } },
    expense: { let v = expense-of(book.accounts, values); if v == none { 0 } else { v } },
  )
}

#let _stock(book, year, month) = {
  let r = _record(book, year, month)
  if r != none and "bs" in r { return r.bs }
  if month == 12 {
    let summary = _year(book, year)
    if summary != none and "bs" in summary { return summary.bs }
  }
  none
}

#let _with-equity(book, values) = {
  if equity-of(book.accounts, values) != none { return values }
  let assets = assets-of(book.accounts, values)
  if assets == none { return values }
  let liabilities = liabilities-of(book.accounts, values)
  let net = assets - if liabilities == none { 0 } else { liabilities }
  let node = find-role(book.accounts, "retained-earnings")
  values + ((if node == none { "equity" } else { node.key }): net)
}

#let _stock-or-zero(book, year, month) = {
  let s = _stock(book, year, month)
  if s == none { _zero-bs(book) } else { _with-equity(book, s.pairs().map(((k, v)) => (k, if v == none { 0 } else { v })).to-dict()) }
}

#let _cash(book, values) = {
  let node = find-role(book.accounts, "cash")
  if values == none or node == none { return none }
  amount(values, node)
}

#let _oci(book, span) = _records(book, span).fold(_zero-oci(book), (acc, r) => _add(acc, r.at("oci", default: (:))))

#let _cf(book, span) = {
  let parts = _records(book, span).map(r => r.at("cf", default: (:)))
  let sums = parts.fold((:), (acc, p) => {
    let rest = p
    let _ = rest.remove("opening", default: none)
    _add(acc, rest)
  })
  let (year, month) = span.first()
  let before = shift-month(year, month, -1)
  let opening = _cash(book, _stock(book, before.year, before.month))
  if opening == none { opening = parts.map(p => p.at("opening", default: none)).filter(x => x != none).at(0, default: 0) }
  sums.insert("opening", opening)
  for group in book.accounts.cash-flow {
    if amount(sums, group) == none { sums.insert(group.key, 0) }
  }
  sums
}

#let _latest(book, year, month, key, fallback) = {
  let ids = book.records.months.keys().filter(id => id <= month-id(year, month) and key in book.records.months.at(id)).sorted()
  if ids.len() == 0 { fallback } else { book.records.months.at(ids.last()).at(key) }
}

#let _basics(book, year, month) = {
  let base = (members: 1, bank-accounts: 1)
  let now = base + _latest(book, year, month, "basics", base)
  let start = base + _latest(book, year - 1, 12, "basics", now)
  (
    members: (current: now.members, fiscal-year-start: start.members),
    bank-accounts: (current: now.bank-accounts, fiscal-year-start: start.bank-accounts),
  )
}

#let _saved(book, span) = _records(book, span).map(r => r.at("saving", default: 0)).sum(default: 0)

#let _forecasts(book, year, month) = _plan(book, year).at("forecast", default: ()).filter(f => f.at("as-of", default: month-id(year, 1)) <= month-id(year, month))

#let _forecast(book, year, month) = {
  let all = _forecasts(book, year, month)
  if all.len() == 0 { return ((income: 0, expense: 0), none) }
  let clean(f) = {
    let out = f
    let _ = out.remove("as-of", default: none)
    out
  }
  (clean(all.last()), if all.len() > 1 { clean(all.at(-2)) } else { none })
}

#let _budget(book, year, month) = {
  let budget = _plan(book, year).at("budget", default: (:))
  budget.at("months", default: (:)).at(str(month), default: budget.at("monthly", default: _zero-pl(book)))
}

#let _segment(book, year, columns) = {
  let allocated = _plan(book, year).at("allocated", default: ())
  let cost = columns.pairs().map(((name, span)) => (name, _records(book, span).fold((:), (acc, r) => _add(acc, r.at("segment-cost", default: (:)))))).to-dict()
  (allocated: allocated, cost: cost)
}

#let _income-by(book, spans) = leaves(book.accounts.income).map(n => (n.key, spans.map(s => {
  let v = amount(_flows(book, s), n)
  if v == none { 0 } else { v }
}))).to-dict()

#let _return-by(book, values) = {
  let node = find-role(book.accounts, "family-return")
  if node == none { return none }
  node.at("children", default: (node,)).map(c => (c.key, values.map(v => {
    let x = if v == none { none } else { amount(v, c) }
    if x == none { 0 } else { x }
  }))).to-dict()
}

#let _returns(book, year) = {
  let node = find-role(book.accounts, "family-return")
  if node == none { return none }
  let last = _year-flows(book, year - 1)
  let total = if last == none { none } else { amount(last, node) }
  (plan: _plan(book, year).at("return-plan", default: 0), last-year-total: if total == none { 0 } else { total })
}

#let _trailing(book, year, month, count) = range(count).map(i => shift-month(year, month, i - count + 1)).filter(p => _record(book, p.year, p.month) != none)

#let _net-assets(book, year, month) = {
  let v = equity-of(book.accounts, _stock-or-zero(book, year, month))
  if v == none { 0 } else { v }
}

#let _counts(book, months, info) = {
  let defs = info.at("counts", default: ())
  defs.map(d => {
    let pick(p, shift, key) = {
      let r = _record(book, p.year + shift, p.month)
      if r == none { 0 } else { r.at("counts", default: (:)).at(d.label, default: (:)).at(key, default: 0) }
    }
    (
      label: d.label,
      unit: d.unit,
      amount: months.map(p => pick(p, 0, "amount")),
      count: months.map(p => pick(p, 0, "count")),
      amount-last-year: months.map(p => pick(p, -1, "amount")),
      count-last-year: months.map(p => pick(p, -1, "count")),
    )
  })
}

#let _one-offs(book, span) = _records(book, span).map(r => r.at("one-offs", default: ())).fold((), (a, b) => a + b)

#let _history-monthly(book, year, month) = {
  let months = _trailing(book, year, month, 12)
  let flows = months.map(p => _flows(book, ((p.year, p.month),)))
  let totals = flows.map(f => _totals(book, f))
  let out = (
    labels: months.enumerate().map(((i, p)) => if p.year != year and (i == 0 or p.month == 1) { str(calc.rem(p.year, 100)) + "/" + str(p.month) } else { str(p.month) }),
    rows: months.map(p => str(calc.rem(p.year, 100)) + "年" + (if p.month < 10 { " " } else { "" }) + str(p.month) + "月"),
    income: totals.map(t => t.income),
    surplus: totals.map(t => t.income - t.expense),
    net-assets: months.map(p => _net-assets(book, p.year, p.month)),
    income-by: _income-by(book, months.map(p => ((p.year, p.month),))),
    cash: months.map(p => _cash(book, _stock(book, p.year, p.month))),
    one-off: months.map(p => _one-offs(book, ((p.year, p.month),)).map(x => x.amount).sum(default: 0)),
    preliminary: months.map(p => _record(book, p.year, p.month).at("status", default: "final") == "preliminary"),
    this-year: months.filter(p => p.year == year).len(),
  )
  let returns = _return-by(book, flows)
  if returns != none { out.insert("return-by", returns) }
  let group(values) = book.accounts.expense.map(n => (n.key, values.map(v => {
    let x = if v == none { none } else { amount(v, n) }
    if x == none { 0 } else { x }
  }))).to-dict()
  out.insert("expense-by", group(flows))
  let past = months.map(p => if _record(book, p.year - 1, p.month) == none { none } else { _flows(book, ((p.year - 1, p.month),)) })
  if past.len() > 0 and past.all(x => x != none) {
    out.insert("last-year", (income: past.map(f => _totals(book, f).income), expense-by: group(past)))
  }
  out
}

#let _monthly(book, year, month, info) = {
  let now = ((year, month),)
  let pm = shift-month(year, month, -1)
  let prev = ((pm.year, pm.month),)
  let ytd = _span(year, 1, month)
  let ytd-ly = _span(year - 1, 1, month)
  let next = shift-month(year, month, 1)
  let (forecast, _) = _forecast(book, year, month)
  let saving(y) = {
    let plan = _plan(book, y).at("saving", default: (monthly: 0, plan: 0))
    let r = _record(book, y, month)
    (monthly: plan.monthly, current: if r == none { 0 } else { r.at("saving", default: 0) }, ytd: _saved(book, _span(y, 1, month)), plan: plan.plan)
  }
  let months = _trailing(book, year, month, 12)
  let history = _history-monthly(book, year, month)
  let record = _record(book, year, month)
  let out = (
    period: info + (year: year, month: month),
    pl: (
      current: _flows(book, now),
      previous: _flows(book, prev),
      budget: _budget(book, year, month),
      next-budget: _totals(book, _budget(book, next.year, next.month)),
      last-year: _totals(book, _flows(book, ((year - 1, month),))),
      ytd: _flows(book, ytd),
      ytd-last-year: _flows(book, ytd-ly),
    ),
    other-comprehensive: (current: _oci(book, now), previous: _oci(book, prev), ytd: _oci(book, ytd), ytd-last-year: _oci(book, ytd-ly)),
    bs: (current: _stock-or-zero(book, year, month), previous: _stock-or-zero(book, pm.year, pm.month), fiscal-year-start: _stock-or-zero(book, year - 1, 12)),
    cf: (current: _cf(book, now), previous: _cf(book, prev)),
    saving: (this-year: saving(year), last-year: saving(year - 1)),
    forecast: forecast,
    last-fiscal-year: _totals(book, _year-flows(book, year - 1)),
    basics: _basics(book, year, month),
    segment: _segment(book, year, (current: now, previous: prev)),
    history: history,
  )
  if record != none and "fixed-costs" in record { out.insert("fixed-costs", record.fixed-costs) }
  let one-offs = _one-offs(book, now)
  if one-offs.len() > 0 { out.insert("one-offs", one-offs) }
  let counts = _counts(book, months, info + _plan(book, year))
  if counts.len() > 0 { out.insert("counts", counts) }
  let returns = _returns(book, year)
  if returns != none { out.insert("returns", returns) }
  out
}

#let _quarter-span(year, quarter) = _span(year, ..quarter-months(quarter))

#let _quarterly(book, year, quarter, info) = {
  let (first, last) = quarter-months(quarter)
  let plan = _plan(book, year)
  let ytd = _span(year, 1, last)
  let ytd-ly = _span(year - 1, 1, last)
  let current = _quarter-span(year, quarter)
  let (forecast, previous-forecast) = _forecast(book, year, last)
  let saved-quarters(y, upto) = range(1, upto + 1).map(q => _saved(book, _quarter-span(y, q)))
  let quarters = range(8).map(i => {
    let p = shift-month(year, last, (i - 7) * 3)
    (p.year, calc.quo(p.month, 3))
  }).filter(((y, q)) => _records(book, _quarter-span(y, q)).len() == 3 or (y, q) == (year, quarter))
  let spans = quarters.map(((y, q)) => _quarter-span(y, q))
  let months = range(1, last + 1).filter(m => _record(book, year, m) != none)
  let month-totals = months.map(m => _totals(book, _flows(book, ((year, m),))))
  let saving-of(y) = _plan(book, y).at("saving", default: (monthly: 0, plan: 0, balance: 0))
  let out = (
    period: info + (year: year, quarter: quarter),
    pl: (
      ytd: _flows(book, ytd),
      ytd-last-year: _flows(book, ytd-ly),
      quarter: _flows(book, current),
      quarter-last-year: _flows(book, _quarter-span(year - 1, quarter)),
      plan-ytd: plan.at("plan-ytd", default: (:)).at(str(quarter), default: (income: 0, expense: 0)),
    ),
    other-comprehensive: (ytd: _oci(book, ytd), ytd-last-year: _oci(book, ytd-ly)),
    bs: (current: _stock-or-zero(book, year, last), fiscal-year-start: _stock-or-zero(book, year - 1, 12), last-year-quarter-end: _stock-or-zero(book, year - 1, last)),
    cf: (ytd: _cf(book, ytd), ytd-last-year: _cf(book, ytd-ly)),
    saving: (
      two-years-ago: (monthly: saving-of(year - 2).monthly, annual: saving-of(year - 2).plan, balance: saving-of(year - 2).at("balance", default: 0)),
      last-year: (monthly: saving-of(year - 1).monthly, quarters: saved-quarters(year - 1, 4)),
      this-year: (monthly: saving-of(year).monthly, quarters: saved-quarters(year, quarter), plan: saving-of(year).plan),
      next-year: (monthly: saving-of(year + 1).monthly),
    ),
    forecast: forecast + (remaining: (expense: 0, one-off: 0) + forecast.at("remaining", default: (:))),
    last-fiscal-year: _totals(book, _year-flows(book, year - 1)),
    basics: _basics(book, year, last),
    segment: _segment(book, year, (ytd: ytd, ytd-last-year: ytd-ly)),
    history: (quarters: quarters, income-by: _income-by(book, spans), expense: spans.map(s => _totals(book, _flows(book, s)).expense)),
    monthly: (
      income: month-totals.map(t => t.income),
      surplus: month-totals.map(t => t.income - t.expense),
      net-assets: months.map(m => _net-assets(book, year, m)),
    ),
  )
  if previous-forecast != none { out.insert("previous-forecast", previous-forecast) }
  let one-offs = _one-offs(book, ytd)
  if one-offs.len() > 0 { out.insert("one-offs", one-offs) }
  if "allocation" in plan {
    let sources = (_flows(book, ytd), _cf(book, ytd))
    out.insert("allocation-plan", plan.allocation.map(item => {
      let actual = item.accounts.map(key => {
        let node = find-account(book.accounts, key)
        sources.map(s => amount(s, node)).filter(v => v != none).sum(default: 0)
      }).sum(default: 0)
      item + (actual: calc.abs(actual))
    }))
  }
  for key in ("assumptions", "sensitivity", "acquisition") {
    if key in plan { out.insert(key, plan.at(key)) }
  }
  let benefits = _latest(book, year, last, "benefits", none)
  if benefits != none { out.insert("benefits", benefits) }
  let returns = _returns(book, year)
  if returns != none {
    let by(y, upto) = _return-by(book, range(1, upto + 1).map(q => _flows(book, _quarter-span(y, q))))
    out.insert("returns", (plan: returns.plan, quarters: (this-year: by(year, quarter), last-year: by(year - 1, 4))))
  }
  let long = plan.at("long-term", default: none)
  if long != none {
    let past = range(year - 3, year).filter(y => _year-flows(book, y) != none)
    let past-flows = past.map(y => _year-flows(book, y))
    let surplus-of-year(f) = { let t = _totals(book, f); t.income - t.expense }
    let ahead = range(year, year + long.surplus.len())
    let past-returns = _return-by(book, past-flows)
    out.insert("long-term", (
      years: past + ahead,
      surplus: past-flows.map(surplus-of-year) + long.surplus,
      initial-surplus: past.zip(past-flows).map(((y, f)) => _plan(book, y).at("initial-surplus", default: surplus-of-year(f))) + long.initial-surplus,
      return-by: if past-returns == none { (:) } else { past-returns.pairs().map(((k, v)) => (k, v + long.return-by.at(k))).to-dict() },
    ))
  }
  out
}

#let _annual(book, year, info) = {
  let plan = _plan(book, year)
  let months = _span(year, 1, 12)
  let prior = _year(book, year - 1)
  let pl-of(y) = { let f = _year-flows(book, y); if f == none { _zero-pl(book) } else { f } }
  let oci-of-year(y) = {
    let s = _year(book, y)
    if s != none and "oci" in s { s.oci } else { _oci(book, _span(y, 1, 12)) }
  }
  let cf-of(y) = {
    let s = _year(book, y)
    if s != none and "cf" in s { s.cf } else if _records(book, _span(y, 1, 12)).len() > 0 { _cf(book, _span(y, 1, 12)) } else { (opening: 0) + book.accounts.cash-flow.map(g => (g.key, 0)).to-dict() }
  }
  let stock-of(y) = _stock-or-zero(book, y, 12)
  let years = range(year - 4, year + 1).filter(y => y >= year - 1 or _year-flows(book, y) != none)
  let surplus-of-year(y) = { let t = _totals(book, pl-of(y)); t.income - t.expense }
  let value(x) = if x == none { 0 } else { x }
  let groups = years.map(y => cash-flow-groups(book.accounts, cf-of(y), surplus-of-year(y)).map(value))
  let living = find-role(book.accounts, "living-cost")
  let sum-role(side, role, values) = {
    let found = walk(side).map(e => e.node).filter(n => n.at("role", default: none) == role).map(n => amount(values, n)).filter(v => v != none)
    if found.len() == 0 { none } else { found.sum() }
  }
  let add-back(role, values) = if walk(book.accounts.expense).any(e => e.node.at("role", default: none) == role) { sum-role(book.accounts.expense, role, values) } else { 0 }
  let history = (
    years: years,
    income: years.map(y => _totals(book, pl-of(y)).income),
    surplus: years.map(surplus-of-year),
    other-comprehensive: years.map(y => oci-of(book.accounts, oci-of-year(y))),
    net-assets: years.map(y => value(equity-of(book.accounts, stock-of(y)))),
    total-assets: years.map(y => value(assets-of(book.accounts, stock-of(y)))),
    cash-flow: book.accounts.cash-flow.enumerate().map(((i, g)) => (g.key, groups.map(v => v.at(i)))).to-dict(),
    cash-end: years.map(y => value(_cash(book, stock-of(y)))),
    living-cost: years.map(y => if living == none { 0 } else { value(amount(pl-of(y), living)) }),
    tax: years.map(y => add-back("tax", pl-of(y))),
    interest: years.map(y => add-back("interest", pl-of(y))),
    debt: years.map(y => { let stock = _stock(book, y, 12); if stock == none { none } else { sum-role(book.accounts.liabilities, "borrowing", stock) } }),
    saving: years.map(y => {
      let s = _year(book, y)
      if s != none and "saving" in s { s.saving } else { _saved(book, _span(y, 1, 12)) }
    }),
    members: years.map(y => {
      let s = _year(book, y)
      if s != none and "members" in s { s.members } else { _basics(book, y, 12).members.current }
    }),
  )
  let returns = _return-by(book, years.map(pl-of))
  if returns != none { history.insert("return-by", returns) }
  let summary = _year(book, year)
  let detail(key, fallback) = if summary == none { fallback } else { summary.at(key, default: fallback) }
  let segment-of(y) = {
    let s = _year(book, y)
    if s != none and "segment-cost" in s { s.segment-cost } else { _records(book, _span(y, 1, 12)).fold((:), (acc, r) => _add(acc, r.at("segment-cost", default: (:)))) }
  }
  let out = (
    period: info + (year: year),
    filing: plan.at("filing", default: (basis: "家計規約第○条", inspection-place: "自宅書斎")),
    pl: (current: pl-of(year), previous: pl-of(year - 1)),
    other-comprehensive: (current: oci-of-year(year), previous: oci-of-year(year - 1)),
    bs: (current: stock-of(year), previous: stock-of(year - 1)),
    cf: (current: cf-of(year), previous: cf-of(year - 1)),
    history: history,
    segment: (allocated: plan.at("allocated", default: ()), cost: (current: segment-of(year))),
    securities-detail: detail("securities-detail", ()),
    borrowings: detail("borrowings", ()),
    details: detail("details", (:)),
    equipment: detail("equipment", ()),
    equipment-plans: plan.at("equipment-plans", default: ()),
  )
  let benefits = _latest(book, year, 12, "benefits", none)
  if benefits != none { out.insert("benefits", benefits) }
  out
}

#let _starter(book, kind, year, part, info) = {
  let quarterly = kind == "quarterly"
  let (first, last) = if quarterly { quarter-months(part) } else { (part, part) }
  let current = _span(year, first, last)
  let income-expense(span) = {
    let parts = _records(book, span).map(r => r.at("pl", default: (:)))
    if parts.len() == 0 { none } else { _sum-pl(book, parts) }
  }
  let previous-end = shift-month(year, first, -1)
  let previous = if quarterly {
    _span(previous-end.year, previous-end.month - 2, previous-end.month)
  } else { ((previous-end.year, previous-end.month),) }
  let unknown-bs = leaves(book.accounts.assets + book.accounts.liabilities).map(n => (n.key, none)).to-dict()
  let now = income-expense(current)
  let stock = _stock(book, year, last)
  let out = (
    period: info + (year: year) + (if quarterly { (quarter: part) } else { (month: part) }),
    pl: (current: if now == none { _zero-pl(book) } else { now }),
    bs: (current: if stock == none { unknown-bs } else { stock }),
  )
  let before = income-expense(previous)
  let before-stock = _stock(book, previous-end.year, previous-end.month)
  if before != none and before-stock != none {
    out.pl.insert("previous", before)
    out.bs.insert("previous", before-stock)
  }
  let record = _record(book, year, last)
  if record != none and "fixed-costs" in record { out.insert("fixed-costs", record.fixed-costs) }
  let one-offs = _one-offs(book, current)
  if one-offs.len() > 0 { out.insert("one-offs", one-offs) }
  let (forecast, _) = _forecast(book, year, last)
  if _forecasts(book, year, last).len() > 0 { out.insert("forecast", forecast) }
  let earlier = range(5, 0, step: -1).map(i => {
    let p = shift-month(year, last, -i * (if quarterly { 3 } else { 1 }))
    let q = calc.quo(p.month + 2, 3)
    let span = if quarterly { _quarter-span(p.year, q) } else { ((p.year, p.month),) }
    let flow = income-expense(span)
    let s = _stock(book, p.year, p.month)
    if flow == none or s == none { return none }
    let t = _totals(book, flow)
    let assets = assets-of(book.accounts, s)
    let liabilities = liabilities-of(book.accounts, s)
    (
      label: if quarterly { str(q) + "Q" } else { str(p.month) + "月" },
      income: t.income,
      expense: t.expense,
      net: (if assets == none { 0 } else { assets }) - (if liabilities == none { 0 } else { liabilities }),
    )
  }).filter(x => x != none)
  out.insert("history", earlier)
  out
}

#let month-block(accounts, id) = {
  let line(nodes, value) = "{" + leaves(nodes).map(n => n.key + ": " + value).join(", ") + "}"
  (
    "  \"" + id + "\":",
    "    pl: " + line(accounts.income + accounts.expense, "0"),
    "    bs: " + line(accounts.assets + accounts.liabilities, "null"),
  ).join("\n")
}

#let model(profile, records, plans, info) = {
  let records = if records == none { (:) } else { records }
  let months = records.at("months", default: none)
  let years = records.at("years", default: none)
  let records = (months: if months == none { (:) } else { months }, years: if years == none { (:) } else { years })
  let book = (accounts: profile.accounts, records: records, plans: if plans == none { (:) } else { plans })
  let id = info.id
  let meta = info
  let _ = meta.remove("id")
  let starter = meta.remove("starter", default: false)
  let (year-text, part-text) = id.split("-")
  let year = int(year-text)
  if part-text == "FY" {
    assert(_records(book, _span(year, 1, 12)).len() > 0 or _year(book, year) != none, message: "records.yaml に " + str(year) + " 年の記録がありません")
    return _annual(book, year, meta)
  }
  let quarterly = part-text.starts-with("Q")
  let part = int(part-text.trim("Q").trim("0", at: start))
  let kind = if quarterly { "quarterly" } else { "monthly" }
  let end = if quarterly { quarter-months(part) } else { (part, part) }
  assert(_records(book, _span(year, ..end)).len() > 0, message: "records.yaml に " + id + " の月の記録がありません")
  if "months" not in meta {
    let last = if quarterly { quarter-months(part).last() } else { part }
    meta.insert("months", _records(book, _span(year, 1, last)).len())
  }
  if starter { return _starter(book, kind, year, part, meta) }
  if quarterly { _quarterly(book, year, part, meta) } else { _monthly(book, year, part, meta) }
}
