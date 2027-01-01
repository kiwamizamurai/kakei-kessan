---
paths:
  - "skills/kakei-kessan/assets/templates/**/*.typ"
  - "skills/kakei-kessan/assets/examples/**/*.typ"
  - "skills/kakei-kessan/assets/lib/**/*.typ"
---

# Typst の書き方とレイアウト

## 共通

- コードにコメントを書かない（`//` も `/* */` も）。説明が必要ならドキュメントに書く。
- 外部の Typst パッケージ（`@preview/...`）を使わない。部品は `lib/` に自前で書く。
- lib の import はルートからの絶対パス（`#import "/lib/report.typ": *`）。profile と data は相対パスで YAML を読む（`#let (household, accounts) = yaml("../profile.yaml")`、`#let (period, pl, …) = yaml("data.yaml")`）。期間フォルダにコピーしてもそのまま動くようにするため。
- ページ設定は `#show: report.with(...)`（A4 書類）か `#show: slides`（スライド）で行う。書類に `#set page` を直接書かない。
- 命名は kebab-case。略語（`gt`、`hdr` など）を作らない。
- フォントは `lib/theme.typ` の `SERIF`（短信・有報）と `SANS`（説明資料）。
- 編集したら `mise run check` で、警告もエラーも出ないことを確かめる。

## 短信・有報（`earnings-report.typ`、`securities-report.typ`）

- 表は `grid-table`（数値表。文字だけの表は `numeric: false`）、財務諸表は `statement` と `line-item` `section-row` `subtotal-row` `total-row`。
- 財務諸表の科目行は `account-lines` / `grouped-lines` / `cash-flow-rows` で木から生成する。
- 見出しの番号体系（`1．`、`（1）`、`第1【…】`、`1【…】`）は実際の様式の書き方をなぞっている。崩さない。
- 本文は「であります」「しております」調。

## 説明資料（`presentation.typ`）

- 部品は `lib/slides.typ`、グラフは `lib/chart.typ`。画像ファイルを貼らない。グラフの値は円で渡し、表示は万円になる。
- レイアウトは `place(dx:, dy:)` の mm 指定による絶対配置。スライドは 338.66mm × 190.5mm（16:9）。本文域は概ね x 15–325mm、y 40–175mm。
- ページ番号は自動。スライドを足したら目次だけ直す。
- スライドタイトルは「論点：結論」の形。
- 文字量を増やしたら `mise run preview` の PNG で、はみ出しや重なりを確認する。
