#import "/lib/ledger.typ": *
#import "/lib/format.typ": yen

#let check(dir) = {
  let (accounts,) = yaml(dir + "/../profile.yaml")
  let data = yaml(dir + "/data.yaml")
  let pl = data.at("pl", default: (:))
  let bs = data.at("bs", default: (:))
  let cf = data.at("cf", default: (:))
  let oci = data.at("other-comprehensive", default: (:))
  let cash = by-role(accounts, "cash")
  let period = data.period
  if "history" not in data and "previous" not in pl or type(data.at("history", default: (:))) == array {
    let total(nodes, values) = { let t = sum-of(values, nodes); if t == none { 0 } else { t } }
    let now = pl.current
    let stock = bs.current
    let income = total(accounts.income, now)
    let expense = total(accounts.expense, now)
    let net = total(accounts.assets, stock) - total(accounts.liabilities, stock)
    let lines = (
      (if income == 0 and expense == 0 { "NG   収入も支出も 0 です。Fix: data.yaml の pl.current を入れる" } else { "OK   収入 " + yen(income) + "　支出 " + yen(expense) + "　剰余 " + yen(income - expense) }),
      (if total(accounts.assets, stock) == 0 { "NG   資産が 0 です。Fix: data.yaml の bs.current を入れる" } else { "OK   純資産（資産−負債） " + yen(net) }),
    )
    let unknown = leaves(accounts.assets + accounts.liabilities).filter(n => n.key in stock and stock.at(n.key) == none).map(n => n.label)
    if unknown.len() > 0 { lines.push("--   残高が未確認：" + unknown.join("、") + "（利用者に聞く。なければ 0、分からなければ null のまま。書類に注記される）") }
    if "previous" in bs {
      let before = total(accounts.assets, bs.previous) - total(accounts.liabilities, bs.previous)
      let gap = net - before - income + expense
      lines.push(if gap == 0 { "OK   純資産の増減 = 剰余　" + yen(net - before) } else { "--   純資産の増減 " + yen(net - before) + " と剰余 " + yen(income - expense) + " の差 " + yen(gap) + "（値動きか記録漏れ）" })
    }
    return lines.join("\n")
  }
  let results = ()
  let compare(name, left, right) = if left == none or right == none {
    ("--   " + name + "（値がないため未確認）",)
  } else if left == right {
    ("OK   " + name + "　" + yen(left),)
  } else {
    ("NG   " + name + "　" + yen(left) + " ≠ " + yen(right) + "（差 " + yen(left - right) + "）",)
  }

  for (column, values) in bs {
    let l = liabilities-of(accounts, values)
    let e = equity-of(accounts, values)
    if l != none and e != none {
      results += compare("bs." + column + " 資産 = 負債 + 純資産", assets-of(accounts, values), l + e)
    }
  }

  let kind = if "month" in period { "monthly" } else if "quarter" in period { "quarterly" } else { "annual" }
  let flows = (
    monthly: (("current", "current", "current"), ("previous", "previous", "previous")),
    quarterly: (("ytd", "ytd", "current"), ("ytd-last-year", "ytd-last-year", "last-year-quarter-end")),
    annual: (("current", "current", "current"), ("previous", "previous", "previous")),
  ).at(kind)
  for (flow, profit, balance) in flows {
    if flow in cf and profit in pl and "opening" in cf.at(flow) {
      let s = surplus-of(accounts, pl.at(profit))
      let closing = if s == none { none } else { cf.at(flow).opening + net-cash-change(accounts, cf.at(flow), s) }
      results += compare("cf." + flow + " 期首の現金 + CF = 期末の現金", closing, amount(bs.at(balance, default: none), cash))
    }
  }

  let changes = (
    monthly: (("current", "current", "previous"),),
    quarterly: (("ytd", "current", "fiscal-year-start"),),
    annual: (("current", "current", "previous"),),
  ).at(kind)
  for (column, closing, opening) in changes {
    let s = surplus-of(accounts, pl.at(column, default: none))
    let a = equity-of(accounts, bs.at(closing, default: none))
    let b = equity-of(accounts, bs.at(opening, default: none))
    let o = oci-of(accounts, oci.at(column, default: none))
    let base = bs.at(opening, default: none)
    let unknown = base != none and base.values().all(v => v == 0)
    if unknown {
      results += ("--   純資産の増減 = 剰余 + その他の包括収支（" + column + "）（期首が 0 のため未確認）",)
    } else if s != none and a != none and b != none {
      results += compare("純資産の増減 = 剰余 + その他の包括収支（" + column + "）", a - b, s + if o == none { 0 } else { o })
    }
  }

  let history = data.at("history", default: (:))
  let current = pl.at("current", default: none)
  if kind == "monthly" and current != none {
    for (key, value) in (income: income-of(accounts, current), surplus: surplus-of(accounts, current), net-assets: equity-of(accounts, bs.at("current", default: none))) {
      if key in history { results += compare("history." + key + " の末尾 = 当月", history.at(key).last(), value) }
    }
  }
  results.join("\n")
}
