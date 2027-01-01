#let walk(nodes, depth: 0, max-depth: none) = {
  let out = ()
  for n in nodes {
    out.push((node: n, depth: depth))
    if "children" in n and (max-depth == none or depth + 1 < max-depth) {
      out += walk(n.children, depth: depth + 1, max-depth: max-depth)
    }
  }
  out
}

#let leaves(nodes) = walk(nodes).map(e => e.node).filter(n => "children" not in n)

#let find(nodes, key) = {
  let hit = walk(nodes).map(e => e.node).filter(n => n.key == key)
  if hit.len() == 0 { panic("勘定科目が見つかりません: " + key) }
  hit.first()
}

#let short-label(node) = node.at("short", default: node.label)

#let amount(values, node) = {
  if values == none { return none }
  if node.key in values { return values.at(node.key) }
  if "children" in node {
    let xs = node.children.map(c => amount(values, c)).filter(x => x != none)
    if xs.len() == 0 { return none }
    return xs.sum()
  }
  none
}

#let sum-of(values, nodes) = {
  if values == none { return none }
  let xs = nodes.map(n => amount(values, n)).filter(x => x != none)
  if xs.len() == 0 { none } else { xs.sum() }
}

#let side(values, key, nodes) = {
  if values == none { none } else if key in values { values.at(key) } else { sum-of(values, nodes) }
}

#let income-of(accounts, values) = side(values, "income", accounts.income)

#let expense-of(accounts, values) = side(values, "expense", accounts.expense)

#let surplus-of(accounts, values) = {
  if values != none and "surplus" in values { return values.surplus }
  let i = income-of(accounts, values)
  let e = expense-of(accounts, values)
  if i == none or e == none { none } else { i - e }
}

#let assets-of(accounts, values) = side(values, "assets", accounts.assets)

#let liabilities-of(accounts, values) = side(values, "liabilities", accounts.liabilities)

#let equity-of(accounts, values) = side(values, "equity", accounts.equity)

#let growth(cur, base) = if cur == none or base == none or base == 0 { none } else { (cur - base) / calc.abs(base) }

#let share(part, whole) = if part == none or whole == none or whole == 0 { none } else { part / whole }

#let diff(cur, base) = if cur == none or base == none { none } else { cur - base }


#let by-role(accounts, role) = {
  for nodes in accounts.values() {
    for e in walk(nodes) {
      if e.node.at("role", default: none) == role { return e.node }
    }
  }
  panic("profile に役割 " + role + " の勘定科目がありません")
}

#let find-role(accounts, role) = {
  let hit = accounts.values().map(nodes => walk(nodes)).flatten().filter(e => e.node.at("role", default: none) == role)
  if hit.len() == 0 { none } else { hit.first().node }
}

#let return-of(accounts, values) = {
  let node = find-role(accounts, "family-return")
  if node == none or values == none { return none }
  amount(values, node)
}

#let pre-return-surplus(accounts, values) = {
  let s = surplus-of(accounts, values)
  if s == none { return none }
  let r = return-of(accounts, values)
  s + if r == none { 0 } else { r }
}

#let payout-of(accounts, values) = {
  let r = return-of(accounts, values)
  let pre = pre-return-surplus(accounts, values)
  if r == none or pre == none or pre <= 0 { none } else { r / pre }
}

#let _changes(node, base, cur) = {
  let detailed = "children" in node and node.children.any(c => amount(base, c) != none) and node.children.any(c => amount(cur, c) != none) and node.key not in base and node.key not in cur
  if detailed { return node.children.map(c => _changes(c, base, cur)).flatten() }
  let a = amount(base, node)
  let b = amount(cur, node)
  ((node: node, value: (if b == none { 0 } else { b }) - (if a == none { 0 } else { a })),)
}

#let surplus-drivers(accounts, base, cur, limit: 6) = {
  let all = accounts.income.map(n => _changes(n, base, cur)).flatten().map(c => (label: short-label(c.node), value: c.value))
  all += accounts.expense.map(n => _changes(n, base, cur)).flatten().map(c => (label: short-label(c.node), value: -c.value))
  let ranked = all.filter(c => c.value != 0).sorted(key: c => -calc.abs(c.value))
  let top = ranked.slice(0, calc.min(limit, ranked.len()))
  let rest = surplus-of(accounts, cur) - surplus-of(accounts, base) - top.map(c => c.value).sum(default: 0)
  if rest != 0 { top.push((label: "その他", value: rest)) }
  top
}

#let bridge-items(accounts, base, cur, base-label, cur-label, limit: 6) = (
  (base-label, surplus-of(accounts, base), "start"),
  ..surplus-drivers(accounts, base, cur, limit: limit).map(c => (c.label, c.value, "delta")),
  (cur-label, surplus-of(accounts, cur), "end"),
)

#let allocation(groups, returned, names: (:)) = {
  let (operating, investing, financing) = groups.map(v => if v == none { 0 } else { v })
  let change = operating + investing + financing
  let operating-label = if returned == none { "生活CF" } else { "還元前の生活CF" }
  let returned = if returned == none { 0 } else { returned }
  let named(items) = items.filter(x => x.at(1) > 0).map(((name, value, kind)) => (names.at(name, default: name), value, kind))
  let sources = (
    (operating-label, operating + returned),
    ("投資の回収", investing),
    ("借入等", financing),
    ("手元資金の取崩し", -change),
  ).enumerate().map(((i, x)) => (..x, i))
  let uses = (
    ("家族還元", returned, "return"),
    ("内部留保（積立等）", -investing, "retain"),
    ("借入返済等", -financing, "repay"),
    ("手元資金の積み増し", change, "cash"),
    ("生活活動の資金不足", -(operating + returned), "shortfall"),
  )
  (sources: named(sources), uses: named(uses))
}

#let find-account(accounts, key) = find(accounts.values().flatten(), key)

#let has-account(accounts, key) = walk(accounts.values().flatten()).any(e => e.node.key == key)

#let oci-nodes(accounts) = walk(accounts.equity).map(e => e.node).filter(n => "oci" in n)

#let oci-of(accounts, values) = {
  if values == none { return none }
  oci-nodes(accounts).map(n => values.at(n.key, default: 0)).sum(default: 0)
}

#let cash-flow-group(accounts, values, index, surplus) = {
  let a = amount(values, accounts.cash-flow.at(index))
  if index == 0 { (if a == none { 0 } else { a }) + surplus } else { a }
}

#let cash-flow-groups(accounts, values, surplus) = range(accounts.cash-flow.len()).map(i => cash-flow-group(accounts, values, i, surplus))

#let net-cash-change(accounts, values, surplus) = cash-flow-groups(accounts, values, surplus).filter(x => x != none).sum(default: 0)

#let book(accounts) = (
  income: v => income-of(accounts, v),
  expense: v => expense-of(accounts, v),
  surplus: v => surplus-of(accounts, v),
  assets: v => assets-of(accounts, v),
  liabilities: v => liabilities-of(accounts, v),
  equity: v => equity-of(accounts, v),
  savings-rate: v => share(surplus-of(accounts, v), income-of(accounts, v)),
  return-node: find-role(accounts, "family-return"),
  returned: v => return-of(accounts, v),
  pre-return: v => pre-return-surplus(accounts, v),
  payout: v => payout-of(accounts, v),
  account: k => find-account(accounts, k),
  has: k => has-account(accounts, k),
  oci: v => oci-of(accounts, v),
  comprehensive: (v, o) => surplus-of(accounts, v) + oci-of(accounts, o),
  role: r => by-role(accounts, r),
  of-role: (v, r) => amount(v, by-role(accounts, r)),
  cash-flow-groups: (v, s) => cash-flow-groups(accounts, v, s),
  net-cash-change: (v, s) => net-cash-change(accounts, v, s),
)
