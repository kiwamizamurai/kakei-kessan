---
title: 金額のデータ
description: 期間ごとの金額を持つ data.yaml
sidebar:
  order: 4
---

期間ごとの `data.yaml` には、その期間の金額だけが入ります。AI が書き込み、合計・剰余・比率・増減率は書類が計算します。

## 書き方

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

次の関係は、AI が決算のたびに確かめます。

| 関係 | 対象 |
| --- | --- |
| 資産 ＝ 負債 ＋ 純資産 | `bs` の各列 |
| 純資産の増減 ＝ 剰余 ＋ その他の包括収支 | `bs`、`other-comprehensive` |
| 期首の現金 ＋ CF ＝ 期末の現金 | `cf.*.opening`、`bs` |
| 家族還元の四半期・年ごとの内訳の合計 ＝ `pl` の家族還元 | `returns`、`long-term`、`history.return-by` |
| 前月・前期 ＝ 前回の当月・当期 | `previous` |

期間の種類ごとのキーは [data.yaml のキー一覧](/kakei-kessan/reference/data-keys/) にまとめています。
