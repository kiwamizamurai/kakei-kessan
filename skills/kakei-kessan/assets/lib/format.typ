#let NA = "―"

#let num(v, digits: 0, sign: false, trim: false) = {
  if v == none { return NA }
  let p = calc.pow(10, digits)
  let m = int(calc.round(calc.abs(v) * p))
  let s = str(calc.quo(m, p))
  if s.len() > 3 {
    let out = ""
    let n = s.len()
    for (i, c) in s.clusters().enumerate() {
      if i > 0 and calc.rem(n - i, 3) == 0 { out += "," }
      out += c
    }
    s = out
  }
  let fp = calc.rem(m, p)
  if digits > 0 and not (trim and fp == 0) {
    let f = str(fp)
    while f.len() < digits { f = "0" + f }
    s += "." + f
  }
  if m == 0 { if sign { "±0" } else { s } } else if v < 0 { "△" + s } else if sign { "+" + s } else { s }
}

#let yen(v) = if v == none { NA } else { num(v) }

#let signed(v) = if v == none { NA } else { num(v, sign: true) }

#let man(v, digits: 1, trim: false, sign: false) = if v == none { NA } else { num(v / 10000, digits: digits, trim: trim, sign: sign) }

#let pct(r, digits: 1) = if r == none { NA } else { num(r * 100, digits: digits) + "％" }

#let signed-pct(r, digits: 1) = if r == none { NA } else { num(r * 100, digits: digits, sign: true) + "％" }

#let rate(r, digits: 1) = if r == none { NA } else { num(r * 100, digits: digits) }

#let change(r, digits: 1, up: "増", down: "減") = {
  if r == none { NA } else if r < 0 { num(-r * 100, digits: digits) + "％" + down } else { num(r * 100, digits: digits) + "％" + up }
}

#let cell(v) = if type(v) == int or type(v) == float { yen(v) } else if v == none { NA } else { v }

#let dash-if-zero(v) = if v == 0 { NA } else { v }

#let join-ja(xs) = if xs.len() <= 1 { xs.join() } else { xs.slice(0, -1).join("、") + "及び" + xs.last() }

#let tel-paren(s) = {
  let p = s.split("-")
  if p.len() == 3 { p.at(0) + "（" + p.at(1) + "）" + p.at(2) } else { s }
}

#let cash-flow-short(label) = label.replace("によるキャッシュ・フロー", "CF")

#let cash-flow-category(label) = label.replace("によるキャッシュ・フロー", "")

#let movement(v) = if v == none { NA } else if v < 0 { yen(-v) + "円の減少" } else { yen(v) + "円の増加" }
