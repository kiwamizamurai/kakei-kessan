#import "theme.typ": *
#import "format.typ": num

#let TICK-SIZE = 10pt
#let LABEL-SIZE = 10.5pt

#let _nice(x) = {
  let mag = calc.pow(10.0, calc.floor(calc.log(x, base: 10)))
  let n = x / mag
  (if n <= 1 { 1 } else if n <= 2 { 2 } else if n <= 2.5 { 2.5 } else if n <= 5 { 5 } else { 10 }) * mag
}

#let _axis(lo, hi, ticks: 5, zero: true, pad: 0.1) = {
  let lo = if zero { calc.min(lo, 0) } else { lo }
  let hi = if zero { calc.max(hi, 0) } else { hi }
  let span = if hi == lo { calc.max(calc.abs(hi), 1) } else { hi - lo }
  let hi = if hi > 0 or not zero or lo >= 0 { hi + span * pad } else { hi }
  let lo = if lo < 0 or not zero { lo - span * pad } else { lo }
  let step = _nice((hi - lo) / ticks)
  (calc.floor(lo / step + 1e-9) * step, calc.ceil(hi / step - 1e-9) * step, step)
}

#let _tick-digits(step) = if calc.abs(step - calc.round(step)) < 1e-9 { 0 } else { 1 }

#let _vbar(x, w, y1, y2, fill) = place(
  dx: x - w / 2, dy: calc.min(y1, y2),
  rect(width: w, height: calc.max(calc.abs(y2 - y1), 0.3pt), fill: fill),
)

#let _label(x, y, body, above: true, w: 30mm) = place(
  dx: x - w / 2, dy: if above { y - 5.2mm } else { y + 0.6mm },
  box(width: w, height: 4.6mm, align(center + if above { bottom } else { top }, body)),
)

#let _swatch(color, kind) = if kind == "line" {
  box(width: 6mm, height: 2.6mm, {
    place(dy: 1.3mm, line(length: 6mm, stroke: 1.4pt + color))
    place(dx: 2.1mm, dy: 0.4mm, circle(radius: 0.9mm, fill: color))
  })
} else {
  box(width: 6mm, height: 2.6mm, fill: color)
}

#let _legend(items, dir: ltr) = {
  set text(size: LABEL-SIZE, fill: MUTED)
  stack(dir: dir, spacing: if dir == ltr { 6mm } else { 1.6mm },
    ..items.map(((name, color, kind)) => box[#_swatch(color, kind)#h(1.6mm)#name]))
}

#let _frame(
  w, h, cats, ax, body,
  ax2: none, y-label: none, y2-label: none,
  ml: 17mm, mr: 4mm, mt: 4mm, mb: 11mm, cat-size: TICK-SIZE,
) = {
  let (lo, hi, step) = ax
  let n = cats.len()
  let pw = w - ml - mr
  let ph = h - mt - mb
  let ym(v) = mt + ph * (hi - v) / (hi - lo)
  let xc(i) = ml + pw * (i + 0.5) / n
  let ym2 = if ax2 == none { none } else {
    let (lo2, hi2, _) = ax2
    v => mt + ph * (hi2 - v) / (hi2 - lo2)
  }
  box(width: w, height: h, {
    set text(size: TICK-SIZE, fill: MUTED)
    let d = _tick-digits(step)
    let t = lo
    while t <= hi + step * 1e-6 {
      let y = ym(t)
      if t > lo + step * 1e-6 { place(dx: ml, dy: y, line(length: pw, stroke: 0.5pt + CHART-GRID)) }
      place(dy: y - 2.5mm, box(width: ml - 1.8mm, height: 5mm, align(right + horizon, num(t, digits: d))))
      place(dx: ml - 1mm, dy: y, line(length: 1mm, stroke: 0.6pt + CHART-AXIS))
      t += step
    }
    if ax2 != none {
      let (lo2, hi2, step2) = ax2
      let d2 = _tick-digits(step2)
      let t = lo2
      while t <= hi2 + step2 * 1e-6 {
        let y = ym2(t)
        place(dx: ml + pw + 1.8mm, dy: y - 2.5mm, box(height: 5mm, align(left + horizon, num(t, digits: d2))))
        place(dx: ml + pw, dy: y, line(length: 1mm, stroke: 0.6pt + CHART-AXIS))
        t += step2
      }
      place(dx: ml + pw, dy: mt, line(length: ph, angle: 90deg, stroke: 0.6pt + CHART-AXIS))
    }
    place(dx: ml, dy: mt, line(length: ph, angle: 90deg, stroke: 0.6pt + CHART-AXIS))
    place(dx: ml, dy: mt + ph, line(length: pw, stroke: 0.6pt + CHART-AXIS))
    if lo < 0 { place(dx: ml, dy: ym(0), line(length: pw, stroke: 0.6pt + CHART-AXIS)) }
    for (i, c) in cats.enumerate() {
      place(dx: xc(i), dy: mt + ph, line(length: 1mm, angle: 90deg, stroke: 0.6pt + CHART-AXIS))
      place(dx: xc(i) - pw / n / 2 - 2mm, dy: mt + ph + 2mm,
        box(width: pw / n + 4mm, align(center, text(size: cat-size, c))))
    }
    if y-label != none {
      place(dy: mt, box(width: 4.5mm, height: ph, align(left + horizon,
        rotate(-90deg, reflow: true, text(size: LABEL-SIZE, y-label)))))
    }
    if y2-label != none {
      place(dx: w - 4.5mm, dy: mt, box(width: 4.5mm, height: ph, align(right + horizon,
        rotate(-90deg, reflow: true, text(size: LABEL-SIZE, y2-label)))))
    }
    body((x: xc, y: ym, y2: ym2, slot: pw / n))
  })
}

#let bridge-chart(w, h, items, div: 10000, digits: 1, y-label: "万円", cat-size: TICK-SIZE, invert: false) = {
  let segs = ()
  let cum = 0
  let levels = (0,)
  for (label, value, kind) in items {
    let v = value / div
    if kind == "delta" {
      segs.push((label, cum, cum + v, kind, v))
      cum += v
    } else {
      segs.push((label, 0, v, kind, v))
      cum = v
    }
    levels.push(cum)
  }
  let ax = _axis(calc.min(..levels), calc.max(..levels), pad: 0.18)
  _frame(w, h, segs.map(s => s.at(0)), ax, y-label: y-label, cat-size: cat-size, mb: 14mm, p => {
    for (i, (label, a, b, kind, v)) in segs.enumerate() {
      let fill = if kind == "start" { CHART-BASE } else if kind == "end" { INK } else if v == 0 or (v > 0) != invert { ACCENT } else { NEGATIVE }
      _vbar((p.x)(i), p.slot * 0.55, (p.y)(a), (p.y)(b), fill)
      _label((p.x)(i), (p.y)(calc.max(a, b)),
        text(size: 11pt, weight: "bold", fill: INK, num(v, digits: digits, sign: kind == "delta")))
    }
  })
}

#let column-chart(
  w, h, cats, series,
  stacked: false, totals: false, labels: false,
  div: 10000, digits: 0, y-label: none, legend: "top", cat-size: TICK-SIZE, faded: (),
) = {
  let vals = series.map(s => s.values.map(v => if v == none { 0 } else { v / div }))
  let n = cats.len()
  let k = series.len()
  let lo = 0
  let hi = 0
  if stacked {
    for i in range(n) {
      let pos = 0
      let neg = 0
      for j in range(k) {
        let v = vals.at(j).at(i)
        if v >= 0 { pos += v } else { neg += v }
      }
      hi = calc.max(hi, pos)
      lo = calc.min(lo, neg)
    }
  } else {
    let all = vals.flatten()
    lo = calc.min(0, ..all)
    hi = calc.max(0, ..all)
  }
  let ax = _axis(lo, hi, pad: if labels or totals { 0.15 } else { 0.08 })
  let mt = if legend == "top" { 9mm } else { 4mm }
  box(width: w, height: h, {
    place(_frame(w, h, cats, ax, y-label: y-label, mt: mt, cat-size: cat-size, p => {
      for i in range(n) {
        let tint(c) = if i in faded { c.lighten(55%) } else { c }
        if stacked {
          let pos = 0
          let neg = 0
          for j in range(k) {
            let v = vals.at(j).at(i)
            if v >= 0 {
              _vbar((p.x)(i), p.slot * 0.55, (p.y)(pos), (p.y)(pos + v), tint(series.at(j).color))
              pos += v
            } else {
              _vbar((p.x)(i), p.slot * 0.55, (p.y)(neg), (p.y)(neg + v), tint(series.at(j).color))
              neg += v
            }
          }
          if totals { _label((p.x)(i), (p.y)(pos), num(pos + neg, digits: digits)) }
        } else {
          let bw = p.slot * 0.8 / k
          for j in range(k) {
            let v = vals.at(j).at(i)
            let x = (p.x)(i) - p.slot * 0.4 + bw * (j + 0.5)
            _vbar(x, bw * 0.92, (p.y)(0), (p.y)(v), tint(series.at(j).color))
            if labels { _label(x, (p.y)(v), num(v, digits: digits), above: v >= 0) }
          }
        }
      }
    }))
    let items = series.map(s => (s.name, s.color, "box"))
    if legend == "top" {
      place(top + center, dy: 0.5mm, _legend(items))
    } else if legend == "top-left" {
      place(dx: 18mm, dy: 3mm, _legend(items, dir: ttb))
    }
  })
}

#let combo-chart(
  w, h, cats, bar, line-series,
  div: 10000, y-label: none, y2-label: none, line-zero: true, cat-size: TICK-SIZE, faded: (),
) = {
  let bv = bar.values.map(v => v / div)
  let lv = line-series.values.map(v => v / div)
  let ax = _axis(calc.min(0, ..bv), calc.max(..bv), pad: 0.12)
  let ax2 = _axis(calc.min(..lv), calc.max(..lv), zero: line-zero, pad: 0.15)
  box(width: w, height: h, {
    place(_frame(w, h, cats, ax, ax2: ax2, y-label: y-label, y2-label: y2-label, mr: 17mm, cat-size: cat-size, p => {
      for (i, v) in bv.enumerate() { _vbar((p.x)(i), p.slot * 0.55, (p.y)(0), (p.y)(v), if i in faded { bar.color.lighten(55%) } else { bar.color }) }
      for i in range(lv.len() - 1) {
        place(line(start: ((p.x)(i), (p.y2)(lv.at(i))), end: ((p.x)(i + 1), (p.y2)(lv.at(i + 1))),
          stroke: 1.6pt + line-series.color))
      }
      for (i, v) in lv.enumerate() {
        place(dx: (p.x)(i) - 1.1mm, dy: (p.y2)(v) - 1.1mm, circle(radius: 1.1mm, fill: line-series.color))
      }
    }))
    place(dx: 18mm, dy: 3mm, _legend(((bar.name, bar.color, "box"), (line-series.name, line-series.color, "line")), dir: ttb))
  })
}

#let line-chart(
  w, h, cats, values,
  color: ACCENT, div: 10000, digits: 1, y-label: none, marks: (), cat-size: TICK-SIZE,
) = {
  let vs = values.map(v => v / div)
  let ax = _axis(calc.min(..vs), calc.max(..vs), zero: false, pad: 0.2)
  _frame(w, h, cats, ax, y-label: y-label, cat-size: cat-size, p => {
    let pts = vs.enumerate().map(((i, v)) => ((p.x)(i), (p.y)(v)))
    let base = (p.y)(ax.at(0))
    place(polygon(fill: color.lighten(92%), stroke: none, (pts.first().at(0), base), ..pts, (pts.last().at(0), base)))
    for i in range(pts.len() - 1) { place(line(start: pts.at(i), end: pts.at(i + 1), stroke: 1.6pt + color)) }
    for (x, y) in pts { place(dx: x - 1.1mm, dy: y - 1.1mm, circle(radius: 1.1mm, fill: color)) }
    for i in marks.filter(i => i < pts.len()) {
      let (x, y) = pts.at(i)
      _label(x, y - 1mm, num(vs.at(i), digits: digits, trim: true))
    }
  })
}

#let hbar-chart(
  w, h, cats, series,
  div: 10000, digits: 0, x-label: none, ml: 30mm, legend: "bottom-right",
) = {
  let vals = series.map(s => s.values.map(v => v / div))
  let n = cats.len()
  let k = series.len()
  let (lo, hi, step) = _axis(0, calc.max(..vals.flatten()), pad: 0.12)
  let mr = 4mm
  let mt = 2mm
  let mb = if x-label == none { 7mm } else { 12mm }
  let pw = w - ml - mr
  let ph = h - mt - mb
  let xm(v) = ml + pw * (v - lo) / (hi - lo)
  let slot = ph / n
  box(width: w, height: h, {
    set text(size: TICK-SIZE, fill: MUTED)
    let d = _tick-digits(step)
    let t = lo
    while t <= hi + step * 1e-6 {
      let x = xm(t)
      if t > lo + step * 1e-6 { place(dx: x, dy: mt, line(length: ph, angle: 90deg, stroke: 0.5pt + CHART-GRID)) }
      place(dx: x, dy: mt + ph, line(length: 1mm, angle: 90deg, stroke: 0.6pt + CHART-AXIS))
      place(dx: x - 10mm, dy: mt + ph + 1.4mm, box(width: 20mm, align(center, num(t, digits: d))))
      t += step
    }
    place(dx: ml, dy: mt, line(length: ph, angle: 90deg, stroke: 0.6pt + CHART-AXIS))
    place(dx: ml, dy: mt + ph, line(length: pw, stroke: 0.6pt + CHART-AXIS))
    if x-label != none {
      place(dx: ml, dy: mt + ph + 6.5mm, box(width: pw, align(center, text(size: LABEL-SIZE, x-label))))
    }
    for (i, c) in cats.enumerate() {
      let yc = mt + slot * (i + 0.5)
      place(dy: yc - 2.5mm, box(width: ml - 2.5mm, height: 5mm, align(right + horizon, text(size: LABEL-SIZE, c))))
      place(dx: ml - 1mm, dy: yc, line(length: 1mm, stroke: 0.6pt + CHART-AXIS))
      let bh = slot * 0.8 / k
      for j in range(k) {
        let v = vals.at(j).at(i)
        let y = yc - slot * 0.4 + bh * j
        place(dx: ml, dy: y + bh * 0.04, rect(width: xm(v) - ml, height: bh * 0.92, fill: series.at(j).color))
        place(dx: xm(v) + 1.5mm, dy: y, box(height: bh, align(left + horizon, num(v, digits: digits))))
      }
    }
    if legend == "bottom-right" {
      place(dx: w - mr - 28mm, dy: mt + ph - 12mm, _legend(series.map(s => (s.name, s.color, "box")), dir: ttb))
    }
  })
}

#let return-chart(w, h, cats, series, ratios, faded: (), div: 10000, y-label: "家族還元（万円）", y2-label: "還元性向（％）", cat-size: TICK-SIZE, ratio-labels: true) = {
  let vals = series.map(s => s.values.map(v => v / div))
  let totals = range(cats.len()).map(i => vals.map(v => v.at(i)).sum())
  let known = ratios.filter(r => r != none).map(r => r * 100)
  let ax = _axis(0, calc.max(1, ..totals), pad: 1.0)
  let ax2 = _axis(0, calc.max(10, ..known), pad: 0)
  let digits = if calc.max(0, ..totals) < 20 { 1 } else { 0 }
  box(width: w, height: h, {
    place(_frame(w, h, cats, ax, ax2: ax2, y-label: y-label, y2-label: y2-label, mr: 17mm, mt: 10mm, cat-size: cat-size, p => {
      for i in range(cats.len()) {
        let base = 0
        for (j, s) in series.enumerate() {
          let v = vals.at(j).at(i)
          let fill = if i in faded { s.color.lighten(55%) } else { s.color }
          _vbar((p.x)(i), p.slot * 0.5, (p.y)(base), (p.y)(base + v), fill)
          base += v
        }
        _label((p.x)(i), (p.y)(base), text(fill: INK, num(base, digits: digits)))
      }
      let points = ratios.enumerate().map(((i, r)) => if r == none { none } else { ((p.x)(i), (p.y2)(r * 100)) })
      for i in range(points.len() - 1) {
        if points.at(i) != none and points.at(i + 1) != none {
          place(line(start: points.at(i), end: points.at(i + 1), stroke: (paint: NEGATIVE, thickness: 1.4pt, dash: if i + 1 in faded { "dashed" } else { "solid" })))
        }
      }
      for (i, point) in points.enumerate() {
        if point != none {
          let (x, y) = point
          place(dx: x - 1.1mm, dy: y - 1.1mm, circle(radius: 1.1mm, fill: NEGATIVE))
          if ratio-labels { _label(x, y - 0.6mm, text(size: 9.5pt, fill: NEGATIVE, num(ratios.at(i) * 100) + "％")) }
        }
      }
    }))
    place(top + center, dy: 0.5mm, _legend(series.map(s => (s.name, s.color, "box")) + (("還元性向（右軸）", NEGATIVE, "line"),)))
  })
}

#let allocation-chart(w, h, sources, uses, div: 10000) = {
  let total = calc.max(1, sources.map(x => x.at(1)).sum(default: 0), uses.map(x => x.at(1)).sum(default: 0))
  let top = 9mm
  let ph = h - top - 2mm
  let bw = w * 0.18
  let label-w = w * 0.27
  let label-h = 10mm
  let source-colors = (ACCENT, CHART-BASE, CHART-PREV, INK)
  let use-colors = ("return": SERIES.at(2), "retain": ACCENT, "repay": CHART-BASE, "cash": CHART-PREV, "shortfall": NEGATIVE)
  let column(items, x, on-left, title, color-of) = {
    place(dx: x, dy: 0mm, box(width: bw, align(center, text(size: 11pt, fill: MUTED, title))))
    let y = top
    let centers = ()
    for (name, value, kind) in items {
      let height = ph * value / total
      place(dx: x, dy: y, rect(width: bw, height: height, fill: color-of(kind), stroke: 0.8pt + PAPER))
      centers.push(y + height / 2 - 4.5mm)
      y += height
    }
    let floor = top
    let positions = ()
    for at in centers {
      positions.push(calc.max(floor, at))
      floor = positions.last() + label-h
    }
    let ceiling = h - label-h
    for i in range(positions.len()).rev() {
      positions.at(i) = calc.min(positions.at(i), ceiling)
      ceiling = positions.at(i) - label-h
    }
    for ((name, value, kind), at) in items.zip(positions) {
      place(dx: if on-left { x - label-w - 3mm } else { x + bw + 3mm }, dy: at, box(width: label-w, align(if on-left { right } else { left }, {
        set par(leading: 0.45em, spacing: 0.4em)
        text(size: 10pt, fill: MUTED, name)
        linebreak()
        text(size: 11pt, weight: "bold", fill: INK, num(value / div, digits: 1) + "万円")
      })))
    }
  }
  box(width: w, height: h, {
    column(sources, w * 0.5 - bw - 4mm, true, "資金の源泉", i => source-colors.at(i))
    column(uses, w * 0.5 + 4mm, false, "資金の使い道", kind => use-colors.at(kind))
  })
}
