---
paths:
  - "skills/kakei-kessan/assets/templates/**/*.typ"
  - "skills/kakei-kessan/assets/examples/**/*.typ"
  - "skills/kakei-kessan/assets/lib/**/*.typ"
  - "skills/kakei-kessan/assets/templates/**/*.yaml"
  - "skills/kakei-kessan/assets/examples/**/*.yaml"
---

# 設計：profile・records/plans・書類・lib

利用者ごとに仕事も科目も違う（フリーランス、会社員、共働き、副業あり…）。書類は特定の科目を知らず、利用者が定義した勘定科目の木だけに依存する。

## 4 つの層

| 層 | ファイル | 責務 | 変える人・頻度 |
| --- | --- | --- | --- |
| profile | `examples/<名前>/profile.yaml`、`periods/profile.yaml` | 世帯情報（`household`）、勘定科目の木（`accounts`）、明細の取得元（`sources`） | 利用者が最初に 1 回 |
| records | `records.yaml` | 月ごとの実績（`months`）と、月の記録がない年の要約（`years`）。科目キーと金額 | 毎月 |
| plans | `plans.yaml` | 年ごとの予算・見通し・積立と還元の計画・前提 | 年初と改定時 |
| 書類 | `<期間>/period.yaml`、`<期間>/earnings-report.typ` など | 期間 ID と発行日、文章とレイアウト。表は科目の木から生成する | 毎期（文章） |
| lib | `lib/*.typ` | 組み立て・計算・書式・部品。書類からだけ使われる | ひな形の改善時 |

書類は `model(profile, records, plans, info)` で当期の辞書を受け取る。前月・累計・前年・推移は `model` が計算するので、データに重複して持たせない。

依存の向きは「書類 → profile・records・plans・lib」の一方向だけ。lib は YAML を読まず引数で受け取る（例外は検算の `check.typ`）。書類が `yaml()` で読む。YAML にコメントを書かない。

## 簡易版と通常版

月次と四半期の期間は、2 つの形がある。期間フォルダに `comments.yaml` があれば簡易版。

| | 簡易版 | 通常版 |
| --- | --- | --- |
| 書類 | `starter.typ` を呼ぶ 2 行 | `templates/` の複製 |
| 毎期直すもの | `records.yaml` と `comments.yaml` | `records.yaml` と書類の文章 |
| 欠けた値 | 項目ごと出さない。残高の `null` は未確認 | 0 か「―」になる |

年度は通常版だけ。簡易版に項目を足すときは、`.typ` を書き換えずに records・plans のキーで出し分ける。

決算の進め方は `skills/kakei-kessan/references/` にある。以下のパスは `skills/kakei-kessan/assets/` または利用者の作業フォルダからの相対。

## lib の責務

| モジュール | 責務 |
| --- | --- |
| `theme.typ` | 色・フォント・判型の定数だけ |
| `format.typ` | 数値と文字列の書式（`yen` `signed` `pct` `rate` `man` `change` `join-ja` など） |
| `period.typ` | 年月・日付の計算と表記 |
| `model.typ` | records と plans から当期の辞書を組み立てる。`records.yaml` の月の枠も作る。描画はしない |
| `ledger.typ` | 勘定科目の木と計算（`amount` `growth` `share` `by-role` `book` など）。描画はしない |
| `returns.typ` | 家族還元の表・判定・スライド部品 |
| `report.typ` | A4 書類の枠（`report`）と表部品（`grid-table` `statement` `account-lines` `cash-flow-rows` `segment-table` など） |
| `disclosure.typ` | 月次情報・固定費・感応度・逆ツリー・予想の修正・固定資産の取得の表と図 |
| `chart.typ` | グラフ |
| `check.typ` | records の整合の検算 |
| `slides.typ` | スライドの枠（`slides`）と部品（`slide-header` `kpi` `data-table` など） |
| `starter.typ` | 簡易版の短信とスライド。データがある項目だけを出す |

新しい処理は、責務が合うモジュールに置く。2 つ以上の書類で同じ処理が必要になったら、書類内に重複させず lib に移す。

## 勘定科目の木（profile の `accounts`）

- `income`、`expense`、`assets`、`liabilities`、`equity`、`cash-flow` の 6 本。節は `key` `label` と、必要なら `short` `role` `oci` `children`。
- 純資産の科目のうち、その他の包括収支を受けるもの（評価差額）には `oci` に包括収支計算書での表示名を書く。記録の `oci` は、この科目キーごとに金額を持つ。
- 車両・住宅など長く使う資産は、見積時価で資産に計上し、時価の変動を `oci` のある純資産の科目（固定資産評価差額）で受ける。剰余には入れない。
- 上位の科目の金額は、記録に値がなければ子の合計になる。値が 1 つもない科目は表に出ない。
- 書類が意味で参照する科目は、キーではなく役割（`role`）で引く。役割は次のとおり。profile には、任意と書いたもの以外を必ず 1 つずつ置く。

| 役割 | 意味 | サンプルのキー |
| --- | --- | --- |
| `cash` | 現金及び預金等（CF の期末残高・流動性） | `cash` |
| `investments` | 投資有価証券（積立・評価） | `securities` |
| `retained-earnings` | 繰越剰余金 | `retained` |
| `valuation` | 評価差額等（その他の包括収支） | `valuation` |
| `living-cost` | 生活費（流動性の分母） | `living` |
| `stable-income` | 安定収入（継続比率の分子） | `recurring` |
| `family-return` | 家族還元（任意。なければ家族還元の節を出さない） | `family-return` |
| `tax` | 税金・社会保険料（任意。EBITDA に足し戻す） | `tax` |
| `interest` | 支払利息（任意。EBITDA に足し戻す） | `interest` |
| `borrowing` | 借入金（任意。複数可。有利子負債の指標） | `mortgage` `loan` |

## 書類の書き方

- 冒頭で `#let (income, expense, surplus, …) = book(accounts)` と受け取り、計算はこの関数で行う。
- 表・KPI・グラフ・定型文の数値は `model` と計算から作る。手で数字を書かない。
- 科目を参照するときは、木の走査（`account-lines` `leaves` など）か `role(...)` を使う。`find(accounts…, "spot")` のようなキー直書きは、サンプル固有のスライド（案件別・配当・費目明細など、利用者が書き換える前提の箇所）に限る。
- 状況説明の文章は文字列で書く（利用者が毎期書き直す）。
