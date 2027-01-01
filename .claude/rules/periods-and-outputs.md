# 期間・ディレクトリ・ファイル名の規約

このリポジトリは、利用者が自分用にコピーして、毎月・四半期・年度ごとに決算書類を作り続けることを前提にしている。

## ディレクトリの役割

| ディレクトリ | 中身 | git |
| --- | --- | --- |
| `templates/` | 書類のひな形（種類ごとの `monthly/` `quarterly/` `annual/` の `.typ` だけ） | 管理する |
| `lib/` | 共通部品 | 管理する |
| `examples/<名前>/` | 世帯の見本（架空）。`profile.yaml`・種類ごとの `data.yaml`・専用の書類（`.typ`） | 管理する |
| `periods/` | 利用者自身の決算。`profile.yaml` と期間ごとのフォルダ | 既定で管理外（`.gitkeep` のみ） |
| `disclosures/` | ビルドした PDF と PNG | 管理外（`.gitkeep` のみ） |

- 利用者の決算は `periods/` で作る。`templates/`（ひな形の書類）を直接書き換えて自分の決算にしない。
- `periods/` と `disclosures/` には実在の家計の数値が入る。中身を commit・push・外部送信しない。ユーザーが明示的に頼んだ場合も、リポジトリが非公開かどうかを先に確認する。

## 期間 ID と書類

| 種類 | 期間 ID | 例 | フォルダの中身 |
| --- | --- | --- | --- |
| 月次 | `YYYY-MM` | `2026-11` | `data.yaml`、`earnings-report.typ`（決算短信）、`presentation.typ`（決算説明資料）、`monthly-report.typ`（月次情報） |
| 四半期 | `YYYY-QN` | `2026-Q3` | `data.yaml`、`earnings-report.typ`、`presentation.typ`、`forecast-revision.typ`（業績予想の修正）、`qa-summary.typ`（質疑応答要旨）、`acquisition-notice.typ`（固定資産の取得） |
| 年度 | `YYYY-FY` | `2026-FY` | `data.yaml`、`securities-report.typ`（有価証券報告書） |

- 年は暦年。月は 2 桁ゼロ埋め。
- 書類のファイル名は公式英訳に合わせている（決算短信 = JPX の Earnings Report、有価証券報告書 = 開示府令英訳の Annual Securities Report）。名前を変えない。ビルドスクリプトがこの名前で探す。
- `periods/profile.yaml` は全期間で共有する。最初に利用者が用意する（見本の `examples/freelance/profile.yaml` が手本）。`mise run new` は作らない。

## 出力ファイル名

| 対象 | 出力 |
| --- | --- |
| 期間 | `disclosures/<期間ID>/<期間ID>_<書類名>.pdf`（例 `disclosures/2026-11/2026-11_earnings-report.pdf`） |
| 見本 | `disclosures/sample/sample-<種類>_<書類名>.pdf` |
| 例 | `disclosures/examples/<名前>/<名前>-<種類>_<書類名>.pdf` |
| PNG | 各フォルダの `preview/` |

出力先やファイル名を手で変えず、必ず `mise run build` / `mise run preview` を使う。

## コマンド

| やること | コマンド |
| --- | --- |
| 新しい期間を始める | `mise run new <期間ID>`（同じ種類の直前の期間を複製。最初の期間は書類を `templates/<種類>/` からコピーし、`profile`・`data` は利用者が用意） |
| PDF を作る | `mise run build [<期間ID>…\|sample\|examples]`（引数なしで全期間） |
| 保存ごとに再ビルド | `mise run watch <期間ID> <書類名>` |
| 見た目を確認 | `mise run preview <期間ID\|sample> [書類名]` |
| CI と同じ検査 | `mise run check`（見本・例・全期間を警告もエラー扱いで） |

`typst compile` を直接使うときは `--root` にリポジトリのルートを渡す。
