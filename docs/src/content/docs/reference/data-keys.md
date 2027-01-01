---
title: データのキー一覧
description: records.yaml と plans.yaml の全キー
---

作業フォルダの数値は 2 つのファイルにまとまっている。月ごとの実績は `periods/records.yaml`、年ごとの予算や計画は `periods/plans.yaml`。前月・累計・前年・推移は書類が計算するので書かない。手本は `skills/kakei-kessan/assets/examples/<世帯型>/` の同名ファイル。金額は円の整数、マイナスは負の数。YAML にコメントを書かない。

`<期間ID>/period.yaml` は AI が期間を始めるときに作る（`id` と発行日）。年の途中から始めて月平均の分母を変えたいときだけ `months` を足す。

## records.yaml の `months."YYYY-MM"`

| キー | 中身 |
| --- | --- |
| `pl` | 末端の収入・支出の科目キーと金額。合計は書かない |
| `bs` | 月末残高（末端の資産・負債の科目キー）。`null` は未確認、持っていなければ 0。純資産の科目は省くと資産−負債になる |
| `cf`（任意） | 生活活動以外のキャッシュ・フローの末端科目。最初の月は `opening`（期首の現金） |
| `oci`（任意） | 評価差額の科目ごとの増減 |
| `saving`（任意） | 当月の積立額 |
| `segment-cost`（任意） | 収入の区分ごとの直接費 |
| `one-offs`（任意） | 一過性と期ずれの `label` `amount`。収入は正、支出は負（例：賞与 300000、年払いの保険料 -60000）。除いた剰余が併記される |
| `status`（任意） | `preliminary` を書くと月次情報に速報の印が付く |
| `counts`（任意） | `plans.yaml` の `counts` の名前ごとに `amount` `count` |
| `fixed-costs`（任意） | 契約ごとの `name` `year-start` `current`（月額。解約は `current` を 0） |
| `basics`（任意） | `members` `bank-accounts`。変わった月だけでよい |
| `benefits`（任意） | ふるさと納税の返礼品の `name` `donation` `value` `arrival` |

## records.yaml の `years."YYYY"`

月の記録がない過去の年は `pl` `oci` `bs`（`assets` `equity` `cash`）`cf` `saving` `members` をまとめて書く。指標用の role（`tax` `interest` `borrowing`）が付いた科目は、`pl` と `bs` にその科目キーの金額も書くと、過去の年の指標が埋まる。年度の決算で使う内訳もここに置く：`securities-detail`（`name` `cost` `valuation`）、`borrowings`（`name` `opening` `closing` `rate` `due`）、`details`（科目キーごとの `name` `amount`。合計は `bs` と一致させる）、`equipment`（`category` `name` `acquired` `cost` `account` `form` `note`）。

## plans.yaml の `"YYYY"`

すべて任意。ないものは、対応する欄やスライドが出ないか「該当事項はありません」になる。

| キー | 中身 |
| --- | --- |
| `budget` | `monthly`（科目ごと）と、月で違う場合の `months."12"` |
| `plan-ytd` | `"1"`〜`"4"` の四半期累計の計画 `income` `expense` |
| `forecast` | 見通しの一覧。`as-of`（`YYYY-MM`）`income` `expense` `announced`。改定は書き換えずに足す。修正理由は `reasons`（`label` `amount` `note`）、残りの見込みは `remaining`（収入の科目キー、`expense` `one-off`） |
| `saving` | `monthly` `plan`、任意で `balance` |
| `allocation` | 資金配分の計画の一覧。`label` `original` `latest` `accounts`（実績を集計する科目キー）`note` |
| `return-plan` | 家族還元の年間予定額 |
| `allocated` | 収入の区分に配分する支出の科目キー |
| `counts` | 回数と単価を追う支出の `label` `unit` |
| `assumptions` | `label` `value`、前回から変えた項目は `previous` |
| `sensitivity` | `label` `account`（科目キー）`rate`（変化率） |
| `acquisition` | `name` `cost` `scheduled` `useful-years` `running-change` `funding`（`label` `amount` `from-cash`） |
| `equipment-plans` | `name` `timing` `budget` `funding` `note` |
| `filing` | `basis` `inspection-place` |
| `long-term` | 当年以降の `surplus` `initial-surplus` `return-by`（還元の科目キーごと） |
| `initial-surplus` | その年の当初の剰余の見通し |
