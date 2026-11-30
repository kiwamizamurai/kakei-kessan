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
  let hi = if hi > 0 or not zero { hi + span * pad } else { hi }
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

#let bridge-chart(w, h, items, div: 10000, digits: 1, y-label: "万円") = {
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
  _frame(w, h, segs.map(s => s.at(0)), ax, y-label: y-label, p => {
    for (i, (label, a, b, kind, v)) in segs.enumerate() {
      let fill = if kind == "start" { CHART-BASE } else if kind == "end" { INK } else if v >= 0 { ACCENT } else { NEGATIVE }
      _vbar((p.x)(i), p.slot * 0.55, (p.y)(a), (p.y)(b), fill)
      _label((p.x)(i), (p.y)(calc.max(a, b)),
        text(size: 11pt, weight: "bold", fill: INK, num(v, digits: digits, sign: kind == "delta")))
    }
  })
}

#let column-chart(
  w, h, cats, series,
  stacked: false, totals: false, labels: false,
  div: 10000, digits: 0, y-label: none, legend: "top", cat-size: TICK-SIZE,
) = {
  let vals = series.map(s => s.values.map(v => v / div))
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
        if stacked {
          let pos = 0
          let neg = 0
          for j in range(k) {
            let v = vals.at(j).at(i)
            if v >= 0 {
              _vbar((p.x)(i), p.slot * 0.55, (p.y)(pos), (p.y)(pos + v), series.at(j).color)
              pos += v
            } else {
              _vbar((p.x)(i), p.slot * 0.55, (p.y)(neg), (p.y)(neg + v), series.at(j).color)
              neg += v
            }
          }
          if totals { _label((p.x)(i), (p.y)(pos), num(pos + neg, digits: digits)) }
        } else {
          let bw = p.slot * 0.8 / k
          for j in range(k) {
            let v = vals.at(j).at(i)
            let x = (p.x)(i) - p.slot * 0.4 + bw * (j + 0.5)
            _vbar(x, bw * 0.92, (p.y)(0), (p.y)(v), series.at(j).color)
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
  div: 10000, y-label: none, y2-label: none, line-zero: true, cat-size: TICK-SIZE,
) = {
  let bv = bar.values.map(v => v / div)
  let lv = line-series.values.map(v => v / div)
  let ax = _axis(calc.min(0, ..bv), calc.max(..bv), pad: 0.12)
  let ax2 = _axis(calc.min(..lv), calc.max(..lv), zero: line-zero, pad: 0.15)
  box(width: w, height: h, {
    place(_frame(w, h, cats, ax, ax2: ax2, y-label: y-label, y2-label: y2-label, mr: 17mm, cat-size: cat-size, p => {
      for (i, v) in bv.enumerate() { _vbar((p.x)(i), p.slot * 0.55, (p.y)(0), (p.y)(v), bar.color) }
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
    for i in marks {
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
