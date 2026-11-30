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

#let growth(cur, base) = if cur == none or base == none or base == 0 { none } else { (cur - base) / base }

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
  account: k => find-account(accounts, k),
  has: k => has-account(accounts, k),
  oci: v => oci-of(accounts, v),
  comprehensive: (v, o) => surplus-of(accounts, v) + oci-of(accounts, o),
  role: r => by-role(accounts, r),
  of-role: (v, r) => amount(v, by-role(accounts, r)),
  cash-flow-groups: (v, s) => cash-flow-groups(accounts, v, s),
  net-cash-change: (v, s) => net-cash-change(accounts, v, s),
)
