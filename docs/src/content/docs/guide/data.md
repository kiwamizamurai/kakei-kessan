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
| 前月・前期 ＝ 前回の当月・当期 | `previous` |

## キー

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
| `forecast` `last-fiscal-year` | `income` `expense` |
| `basics` | `members` `bank-accounts`（`current` `fiscal-year-start`） |
| `segment` | `allocated`（配分する支出科目）、`cost`（列ごとの直接費） |
| `history` | 12 か月の `labels` `rows` `income` `surplus` `net-assets` `income-by` |

### 四半期

| キー | 中身 |
| --- | --- |
| `period` | `year` `quarter` `published` `annual-report-due` |
| `pl` | `ytd` `ytd-last-year` `quarter` `quarter-last-year`（`<科目>`）、`plan-ytd` |
| `other-comprehensive` | `ytd` `ytd-last-year` |
| `bs` | `current` `fiscal-year-start` `last-year-quarter-end` |
| `cf` | `ytd` `ytd-last-year` |
| `saving` | `two-years-ago` `last-year` `this-year` `next-year` |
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
| `history` | 5 期分の `years` `income` `surplus` `other-comprehensive` `net-assets` `total-assets` `cash-flow` `cash-end` `living-cost` `saving` `members` |
| `segment` | `allocated`、`cost.current` |
| `securities-detail` | `name` `cost` `valuation` |
| `borrowings` | `name` `opening` `closing` `rate` `due` |
| `details` | 科目キーごとの口座・カード別の `name` `amount`（合計は `bs` と一致させる） |
| `equipment` | `category` `name` `acquired` `cost` `account` `form` `note` |
| `equipment-plans` | `name` `timing` `budget` `funding` `note` |
