---
paths:
  - "templates/**/*.typ"
  - "periods/**/*.typ"
  - "examples/**/*.typ"
  - "lib/**/*.typ"
  - "templates/**/*.yaml"
  - "periods/**/*.yaml"
  - "examples/**/*.yaml"
---

# 設計：profile・data・書類・lib

利用者ごとに仕事も科目も違う（フリーランス、会社員、共働き、副業あり…）。書類は特定の科目を知らず、利用者が定義した勘定科目の木だけに依存する。

## 4 つの層

| 層 | ファイル | 責務 | 変える人・頻度 |
| --- | --- | --- | --- |
| profile | `examples/<名前>/profile.yaml`、`periods/profile.yaml` | 世帯情報（`household`）、勘定科目の木（`accounts`）、明細の取得元（`sources`） | 利用者が最初に 1 回 |
| data | `<期間>/data.yaml` | その期間の金額だけ（科目キーごと） | 毎期 |
| 書類 | `<期間>/earnings-report.typ` など | 文章とレイアウト。表は科目の木から生成する | 毎期（文章） |
| lib | `lib/*.typ` | 計算・書式・部品。書類からだけ使われる | ひな形の改善時 |

依存の向きは「書類 → profile・data・lib」の一方向だけ。lib は profile も data も import しない（引数で受け取る）。profile と data は YAML で、書類が `yaml()` で読む。YAML にコメントを書かない。

## 決算の流れ

1. **集める**：`/collect-statements` が Claude in Chrome で銀行・カード・証券のサイトから明細と残高を読み、利用者に AskUserQuestion で確認しながら `data.yaml` の金額を埋める。手で書いてもよい。
2. **書く**：`/kessan-close` が `data.yaml` の数値をもとに、書類の状況説明の文章を書く。増減の理由など data から分からないことは AskUserQuestion で利用者に聞く。
3. **確かめる**：`/figure-check` が data の整合と文章中の数値を検算する。
4. **出す**：`mise run build <期間ID>` で PDF を作る。

## lib の責務

| モジュール | 責務 |
| --- | --- |
| `theme.typ` | 色・フォント・判型の定数だけ |
| `format.typ` | 数値と文字列の書式（`yen` `signed` `pct` `rate` `man` `change` `join-ja` など） |
| `period.typ` | 年月・日付の計算と表記 |
| `ledger.typ` | 勘定科目の木と計算（`amount` `growth` `share` `by-role` `book` など）。描画はしない |
| `returns.typ` | 家族還元の表・判定・スライド部品 |
| `report.typ` | A4 書類の枠（`report`）と表部品（`grid-table` `statement` `account-lines` `cash-flow-rows` `segment-table` など） |
| `disclosure.typ` | 月次情報・固定費・感応度・逆ツリー・予想の修正・固定資産の取得の表と図 |
| `chart.typ` | グラフ |
| `slides.typ` | スライドの枠（`slides`）と部品（`slide-header` `kpi` `data-table` など） |

新しい処理は、責務が合うモジュールに置く。2 つ以上の書類で同じ処理が必要になったら、書類内に重複させず lib に移す。

## 勘定科目の木（profile の `accounts`）

- `income`、`expense`、`assets`、`liabilities`、`equity`、`cash-flow` の 6 本。節は `key` `label` と、必要なら `short` `role` `oci` `children`。
- 純資産の科目のうち、その他の包括収支を受けるもの（評価差額）には `oci` に包括収支計算書での表示名を書く。data の `other-comprehensive` は、この科目キーごとに金額を持つ。
- 車両・住宅など長く使う資産は、見積時価で資産に計上し、時価の変動を `oci` のある純資産の科目（固定資産評価差額）で受ける。剰余には入れない。
- 上位の科目の金額は、data に値がなければ子の合計になる。値が 1 つもない科目は表に出ない。
- 書類が意味で参照する科目は、キーではなく役割（`role`）で引く。役割は次のとおり。profile にはこれらを必ず 1 つずつ置く（`family-return` だけは任意）。

| 役割 | 意味 | サンプルのキー |
| --- | --- | --- |
| `cash` | 現金及び預金等（CF の期末残高・流動性） | `cash` |
| `investments` | 投資有価証券（積立・評価） | `securities` |
| `retained-earnings` | 繰越剰余金 | `retained` |
| `valuation` | 評価差額等（その他の包括収支） | `valuation` |
| `living-cost` | 生活費（流動性の分母） | `living` |
| `stable-income` | 安定収入（継続比率の分子） | `recurring` |
| `family-return` | 家族還元（任意。なければ家族還元の節を出さない） | `family-return` |

## 書類の書き方

- 冒頭で `#let (income, expense, surplus, …) = book(accounts)` と受け取り、計算はこの関数で行う。
- 表・KPI・グラフ・定型文の数値は data と計算から作る。手で数字を書かない。
- 科目を参照するときは、木の走査（`account-lines` `leaves` など）か `role(...)` を使う。`find(accounts…, "spot")` のようなキー直書きは、サンプル固有のスライド（案件別・配当・費目明細など、利用者が書き換える前提の箇所）に限る。
- 状況説明の文章は文字列で書く（利用者が毎期書き直す）。
