#import "/lib/ledger.typ": *
#import "/lib/format.typ": yen
#import "/lib/period.typ": shift-month, quarter-months
#import "/lib/model.typ": month-id

#let _span(id) = {
  let (year-text, part) = id.split("-")
  let year = int(year-text)
  let (first, last) = if part == "FY" { (1, 12) } else if part.starts-with("Q") { quarter-months(int(part.slice(1))) } else {
    let m = int(part.trim("0", at: start))
    (m, m)
  }
  range(first, last + 1).map(m => (year, m))
}

#let check(id) = {
  let (accounts,) = yaml("/periods/profile.yaml")
  let records = yaml("/periods/records.yaml")
  let months = if records == none { none } else { records.at("months", default: none) }
  let months = if months == none { (:) } else { months }
  let span = _span(id)
  let cash = by-role(accounts, "cash")
  let total(nodes, values) = { let t = sum-of(values, nodes); if t == none { 0 } else { t } }
  let results = ()
  let missing = span.filter(((y, m)) => month-id(y, m) not in months).map(((y, m)) => month-id(y, m))
  if missing.len() > 0 {
    results.push((if missing.len() == span.len() { "NG   " } else { "--   " }) + "記録がない月：" + missing.join("、") + "。Fix: periods/records.yaml に足す")
  }
  for (year, month) in span {
    let key = month-id(year, month)
    if key not in months { continue }
    let record = months.at(key)
    let now = record.at("pl", default: (:))
    let stock = record.at("bs", default: (:))
    let income = total(accounts.income, now)
    let expense = total(accounts.expense, now)
    let net = total(accounts.assets, stock) - total(accounts.liabilities, stock)
    results.push(if income == 0 and expense == 0 { "NG   " + key + " の収入も支出も 0 です。Fix: records.yaml の pl を入れる" } else { "OK   " + key + " 収入 " + yen(income) + "　支出 " + yen(expense) + "　剰余 " + yen(income - expense) })
    if total(accounts.assets, stock) == 0 {
      results.push("NG   " + key + " の資産が 0 です。Fix: records.yaml の bs を入れる")
      continue
    }
    let equity = equity-of(accounts, stock)
    if equity != none {
      results.push(if net == equity { "OK   " + key + " 資産 = 負債 + 純資産　" + yen(net) } else { "NG   " + key + " 資産 − 負債 " + yen(net) + " ≠ 純資産 " + yen(equity) })
    } else {
      results.push("OK   " + key + " 純資産（資産−負債） " + yen(net))
    }
    let unknown = leaves(accounts.assets + accounts.liabilities).filter(n => n.key in stock and stock.at(n.key) == none).map(n => n.label)
    if unknown.len() > 0 { results.push("--   残高が未確認：" + unknown.join("、") + "（利用者に聞く。なければ 0、分からなければ null のまま。書類に注記される）") }
    let before = shift-month(year, month, -1)
    let prior = months.at(month-id(before.year, before.month), default: (:)).at("bs", default: none)
    if prior == none or total(accounts.assets, prior) == 0 { continue }
    let opening-net = total(accounts.assets, prior) - total(accounts.liabilities, prior)
    let oci = oci-of(accounts, record.at("oci", default: (:)))
    let gap = net - opening-net - income + expense - oci
    results.push(if gap == 0 { "OK   " + key + " 純資産の増減 = 剰余 + その他の包括収支　" + yen(net - opening-net) } else { "--   " + key + " 純資産の増減 " + yen(net - opening-net) + " と剰余・その他の包括収支の差 " + yen(gap) + "（値動きか記録漏れ）" })
    let flows = record.at("cf", default: none)
    let opening = amount(prior, cash)
    let closing = amount(stock, cash)
    if flows != none and opening != none and closing != none {
      let rest = flows
      let _ = rest.remove("opening", default: none)
      let expected = opening + net-cash-change(accounts, rest, income - expense)
      results.push(if expected == closing { "OK   " + key + " 期首の現金 + CF = 期末の現金　" + yen(closing) } else { "NG   " + key + " 期首の現金 + CF " + yen(expected) + " ≠ 期末の現金 " + yen(closing) + "（差 " + yen(expected - closing) + "）" })
    }
  }
  results.join("\n")
}
