#let shift-month(year, month, n) = {
  let i = year * 12 + (month - 1) + n
  (year: calc.quo(i, 12), month: calc.rem(i, 12) + 1)
}

#let month-end(year, month) = {
  let next = shift-month(year, month, 1)
  (datetime(year: next.year, month: next.month, day: 1) - duration(days: 1)).day()
}

#let quarter-months(q) = (3 * q - 2, 3 * q)

#let date-ja(year, month, day) = str(year) + "年" + str(month) + "月" + str(day) + "日"

#let quarter-name(q) = "第" + str(q) + "四半期"
