#import "theme.typ": *
#import "format.typ": *
#import "ledger.typ": *
#import "period.typ": *
#import "chart.typ": *

#let slides(body) = {
  set page(width: SLIDE-WIDTH, height: SLIDE-HEIGHT, margin: 0mm)
  set text(font: SANS, size: 12pt, lang: "ja")
  set par(leading: 0.85em, spacing: 0.4em)
  body
}

#let page-number() = context counter(page).display()

#let slide-header(section, title, subtitle: none, owner: "") = {
  place(dx: 15.24mm, dy: 8mm, text(size: 10.5pt, fill: MUTED)[#section])
  place(dx: 15.24mm, dy: 14.7mm, block(width: 308mm)[#text(size: 24pt, weight: "bold", fill: INK)[#title]])
  place(dx: 15.24mm, dy: 33.5mm, line(length: 308.1mm, stroke: 0.6pt + HAIRLINE))
  if subtitle != none {
    place(dx: 15.24mm, dy: 36.6mm, text(size: 11pt, fill: MUTED)[#subtitle])
  }
  place(dx: 15.24mm, dy: 179.3mm, text(size: 8.5pt, fill: FAINT)[Copyright © #owner])
  place(dx: 137.2mm, dy: 179.3mm, block(width: 91.4mm)[#align(center)[#text(size: 8.5pt, fill: FAINT)[#section]]])
  place(dx: 313.7mm, dy: 179.3mm, block(width: 10.2mm)[#align(right)[#text(size: 9pt, fill: FAINT)[#page-number()]]])
}

#let kpi(x, y, w, label, value, unit, sub) = {
  place(dx: x, dy: y, rect(width: w, height: 41.1mm, fill: SURFACE, radius: 1.5mm))
  place(dx: x + 5.6mm, dy: y + 3mm, text(size: 11.5pt, fill: MUTED)[#label])
  place(dx: x + 5.6mm, dy: y + 11.5mm, block[#text(size: 30pt, weight: "bold", fill: INK)[#value] #text(size: 13pt, fill: MUTED)[#unit]])
  place(dx: x + 5.6mm, dy: y + 31.5mm, text(size: 11pt, fill: MUTED)[#sub])
}

#let data-table(x, y, cols, data, font: 11.5pt, highlight: none, text-columns: (0,)) = {
  let cells = ()
  for (i, row) in data.enumerate() {
    for (j, v) in row.enumerate() {
      let styled = if i == 0 { text(fill: MUTED)[#v] } else { text(fill: INK)[#v] }
      cells.push(align((if j in text-columns { left } else { right }) + horizon, text(size: font)[#styled]))
    }
  }
  place(dx: x, dy: y, table(
    columns: cols,
    stroke: (cx, cy) => (bottom: 0.6pt + HAIRLINE, top: if cy == 0 { 0.6pt + HAIRLINE } else { none }),
    inset: (x: 2.2mm, y: 1.9mm),
    fill: (cx, cy) => if cx == highlight { SURFACE } else { none },
    ..cells,
  ))
}

#let bullets(x, y, w, items, size: 13.5pt, title: none) = {
  let parts = ()
  if title != none {
    parts.push(text(size: size + 0.5pt, weight: "bold", fill: INK)[#title])
    parts.push(v(2.2mm))
  }
  for (head, body) in items {
    parts.push(text(size: size, weight: "bold", fill: INK)[・#head])
    if body != "" {
      parts.push(linebreak())
      parts.push(text(size: size - 1.5pt, fill: MUTED)[　#body])
    }
    parts.push(v(2.3mm))
  }
  place(dx: x, dy: y, block(width: w, parts.join()))
}

#let side-note(x, y, w, title, lines, size: 12pt) = {
  let parts = (text(size: 13pt, weight: "bold", fill: INK)[#title], v(2mm))
  for ln in lines {
    parts.push(text(size: size, fill: MUTED)[#ln])
    parts.push(v(1.6mm))
  }
  place(dx: x, dy: y, block(width: w, parts.join()))
}

#let section-divider(num, title, items) = {
  place(dx: 22.9mm, dy: 58mm, text(size: 20pt, fill: FAINT)[#num])
  place(dx: 22.9mm, dy: 72mm, text(size: 32pt, weight: "bold", fill: INK)[#title])
  place(dx: 22.9mm, dy: 96mm, line(length: 60mm, stroke: 0.6pt + HAIRLINE))
  let parts = ()
  for it in items {
    parts.push(text(size: 14pt, fill: MUTED)[#it])
    parts.push(v(1.8mm))
  }
  place(dx: 22.9mm, dy: 104mm, block(width: 230mm, parts.join()))
  place(dx: 313.7mm, dy: 179.3mm, block(width: 10.2mm)[#align(right)[#text(size: 9pt, fill: FAINT)[#page-number()]]])
}

#let cover-slide(big, en, jp, date, note, org: "") = {
  place(dx: 22.9mm, dy: 48mm, text(size: 16pt, fill: FAINT)[#big　#en])
  place(dx: 22.9mm, dy: 60mm, block(width: 292mm)[
    #text(size: 34pt, weight: "bold", fill: INK)[#jp]
    #v(4mm)
    #text(size: 14pt, fill: MUTED)[#date]
  ])
  place(dx: 22.9mm, dy: 148mm, text(size: 13pt, fill: INK)[#org])
  place(dx: 22.9mm, dy: 162mm, block(width: 292mm)[#text(size: 9.5pt, fill: FAINT)[#note]])
}

#let progress-bar(x, y, w, label, pct, txt) = {
  place(dx: x, dy: y + 1.6mm, text(size: 12.5pt, fill: INK)[#label])
  place(dx: x + 40.6mm, dy: y + 2mm, rect(width: w - 83.8mm, height: 3.6mm, fill: HAIRLINE, radius: 1.8mm))
  place(dx: x + 40.6mm, dy: y + 2mm, rect(width: (w - 83.8mm) * calc.min(if pct == none { 0 } else { pct }, 100) / 100, height: 3.6mm, fill: ACCENT, radius: 1.8mm))
  place(dx: x + w - 39.4mm, dy: y + 1.6mm, block(width: 39.4mm)[#align(right)[#text(size: 12.5pt, weight: "bold", fill: INK)[#txt]]])
}

#let plain-lines(x, y, w, lines, size: 12.5pt, color: INK, bold: false, gap: 1.2mm) = {
  let parts = ()
  for ln in lines {
    parts.push(text(size: size, fill: color, weight: if bold { "bold" } else { "regular" })[#ln])
    parts.push(v(gap))
  }
  place(dx: x, dy: y, block(width: w, parts.join()))
}
