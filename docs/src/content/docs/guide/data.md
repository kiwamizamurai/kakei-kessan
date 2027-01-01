---
title: data.yaml
description: 期間の金額と、全キー
sidebar:
  order: 2
---

その期間の金額だけを書きます。合計・剰余・比率・増減率は書類が計算します。

```yaml
pl:
  current: {salary-1: 380000, salary-2: 240000, food: 85000, tax: 160000}
  last-year: {income: 610000, expense: 450000}
other-comprehensive:
  current: {valuation: 10000, revaluation: -15000}
```

- 金額は円の整数。マイナスは負の数
- 末端の科目に書けば上位は自動で合計。内訳がない列は `income` `expense` `assets` `equity` などに合計だけでもよい
- 値のない科目は表に出ない
- `other-comprehensive` は `oci` を持つ科目ごとに書く

## 確かめる関係

| 関係 | 対象 |
| --- | --- |
| 資産 ＝ 負債 ＋ 純資産 | `bs` の各列 |
| 純資産の増減 ＝ 剰余 ＋ その他の包括収支 | `bs`、`other-comprehensive` |
| 期首の現金 ＋ CF ＝ 期末の現金 | `cf.*.opening`、`bs` |
| 家族還元の四半期・年ごとの内訳の合計 ＝ `pl` の家族還元 | `returns`、`long-term`、`history.return-by` |
| 前月・前期 ＝ 前回の当月・当期 | `previous` |

## キー

profile に `family-return` の役割がある場合は、`pl` の各列に還元の金額を科目キーで入れ、下の表の `returns` `long-term` `history.return-by` を足します。役割がなければ不要です。

`<科目>` は末端の科目キーと金額の辞書です。見本は `examples/freelance/<種類>/data.yaml` にあります。

### 月次

| キー | 中身 |
| --- | --- |
| `period` | `year` `month` `published` `annual-report-due` |
| `pl` | `current` `previous` `budget` `ytd` `ytd-last-year`（`<科目>`）、`next-budget` `last-year`（`income` `expense`） |
| `other-comprehensive` | `current` `previous` `ytd` `ytd-last-year` |
| `bs` | `current` `previous`（`<科目>`）、`fiscal-year-start`（`assets` `equity`） |
| `cf` | `current` `previous`（`<科目>` と `opening`） |
| `saving` | `this-year` `last-year`（`monthly` `current` `ytd` `plan`） |
| `returns`（任意） | `plan`（年間の還元予定額）、`last-year-total` |
| `forecast` `last-fiscal-year` | `income` `expense` |
| `basics` | `members` `bank-accounts`（`current` `fiscal-year-start`） |
| `segment` | `allocated`（配分する支出科目）、`cost`（列ごとの直接費） |
| `history` | 12 か月の `labels` `rows` `income` `surplus` `net-assets` `income-by`、任意で `return-by`（還元の科目キーごとに 12 か月分） |

### 四半期

| キー | 中身 |
| --- | --- |
| `period` | `year` `quarter` `published` `annual-report-due` |
| `pl` | `ytd` `ytd-last-year` `quarter` `quarter-last-year`（`<科目>`）、`plan-ytd` |
| `other-comprehensive` | `ytd` `ytd-last-year` |
| `bs` | `current` `fiscal-year-start` `last-year-quarter-end` |
| `cf` | `ytd` `ytd-last-year` |
| `saving` | `two-years-ago` `last-year` `this-year` `next-year` |
| `returns`（任意） | `plan`、`quarters.this-year` `quarters.last-year`（還元の科目キーごとの四半期の金額） |
| `long-term`（任意） | `years` `surplus` `initial-surplus` `return-by`。当年以降は予想・計画 |
| `forecast` | `income` `expense` `remaining` |
| `last-fiscal-year` `basics` `segment` | 月次と同じ（`segment.cost` は `ytd` `ytd-last-year`） |
| `history` | 7 四半期の `quarters` `income-by` `expense` |
| `monthly` | 月ごとの `income` `surplus` `net-assets` |

### 年度

| キー | 中身 |
| --- | --- |
| `period` | `year` `submitted` |
| `filing` | `basis` `inspection-place` |
| `pl` `other-comprehensive` `bs` `cf` | `current` `previous` |
| `history` | 5 期分の `years` `income` `surplus` `other-comprehensive` `net-assets` `total-assets` `cash-flow` `cash-end` `living-cost` `saving` `members`、任意で `return-by`（還元の科目キーごとに 5 期分） |
| `segment` | `allocated`、`cost.current` |
| `securities-detail` | `name` `cost` `valuation` |
| `borrowings` | `name` `opening` `closing` `rate` `due` |
| `details` | 科目キーごとの口座・カード別の `name` `amount`（合計は `bs` と一致させる） |
| `equipment` | `category` `name` `acquired` `cost` `account` `form` `note` |
| `equipment-plans` | `name` `timing` `budget` `funding` `note` |

### 任意の開示

次のキーは任意です。ないときは、対応するスライドが出ないか、書類が「該当事項はありません」などの文面になります。

| 置く data | キー | 中身 |
| --- | --- | --- |
| 月次 | `history.expense-by` | 支出の区分ごとの 12 か月の金額。各月の合計は `income − surplus` |
| 月次 | `history.last-year` | 前年の同じ 12 か月の `income` と `expense-by` |
| 月次 | `counts` | `label` `unit` と、`amount` `count` `amount-last-year` `count-last-year`（各 12 か月） |
| 月次 | `fixed-costs` | 契約ごとの `name` `year-start` `current`（月額） |
| 四半期 | `previous-forecast` | 前回発表の `income` `expense` と発表日 `announced` |
| 四半期 | `assumptions` | `label` `value` の一覧 |
| 四半期 | `sensitivity` | `label` `account`（科目キー）`rate`（変化率） |
| 四半期 | `acquisition` | `name` `cost` `scheduled` `useful-years` `running-change`（年間の維持費の増減）と `funding`（`label` `amount` `from-cash`） |
| 四半期・年度 | `benefits` | ふるさと納税の返礼品ごとの `name` `donation`（寄附額）`value`（返礼品の目安額）`arrival`（届く時期） |
