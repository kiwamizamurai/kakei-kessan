---
name: kakei-kessan
description: 家計を上場企業の開示書類（決算短信・有価証券報告書・決算説明資料）の様式で PDF にする。「家計の決算を始めたい」「11月の決算をやって」「今月の明細を集めて」「有価証券報告書を作って」「数字合ってるか見て」のような、家計簿・家計の決算・月次締め・kakei-kessan に関する依頼で使う。
license: MIT
compatibility: typst 0.15 以上と Noto CJK フォントが必要（PNG での確認に pdftoppm）。bash が使える macOS と Linux 向け（Claude Cowork の隔離環境は bootstrap.sh で準備する）。サイトからの明細収集には Claude in Chrome が必要（なくても CSV や手入力で使える）。
metadata:
  version: "0.3.0"
---

# 家計の決算

利用者の家計を、企業の開示書類の体裁の PDF にする。利用者はコマンドもファイル編集もしない。あなたが聞いて、書いて、確かめて、出す。書類は体裁をまねたパロディで、法定様式でも会計・税務の助言でもない。

`<skill>` はこの SKILL.md があるフォルダ。スクリプトは `bash <skill>/scripts/<名前>.sh` で実行する。

## 必ず守ること

1. 金融サイトのログインは利用者がする。ID・パスワード・暗証番号・ワンタイムコードを入力しない、聞かない、記録しない。
2. 金融サイトは読むだけ。振込・支払・解約・設定変更をしない。
3. ファイルのダウンロードは、取得元・種類・期間を示して毎回許可を取る。
4. 口座番号とカード番号を書き写さない。
5. 家計のデータを外部に送らない。作業フォルダを公開しない。push を頼まれたら、リポジトリが非公開であることを先に確かめる。
6. 金額も増減の理由も推測で埋めない。分からなければ聞く。
7. 合計・比率を暗算しない。表は書類が計算し、検算は `check.sh` を使う。
8. 生成した PNG を開いて見るまで「できた」と言わない。
9. 利用者が直した文章は残す。書き換える前に今の内容を読む。

## 最初に状況を確かめる

1. `bash <skill>/scripts/doctor.sh` を実行する。`NG` があれば `Fix:` を利用者に示し、インストールしてよいか聞く。
2. 作業フォルダ（`kakei.yaml` があるフォルダ）を探す。今いるフォルダになければ `~/kakei/` を見る。見つけたら以降は `KAKEI_HOME=<そのフォルダ>` を付けて実行する。
3. 作業フォルダがなければ初期設定（`references/setup.md`）。あれば下の表で依頼を振り分ける。

## 依頼と読むファイル

| 依頼 | 読むもの |
| --- | --- |
| 始めたい、初期設定（作業フォルダがない） | `references/setup.md` |
| 明細を集める、金額を入れる | `references/collect.md` |
| 月次の決算 | `references/close-monthly.md` |
| 四半期・年度の決算 | `references/close-quarterly-annual.md` |
| 業績予想の修正、質疑応答要旨、固定資産の取得 | `references/disclosures.md` |
| 数字の確認 | `references/figure-check.md` |
| 文章を書く・直す | `references/writing.md` |
| 下書きを直す、相談する | `references/review.md` |
| Claude Cowork や claude.ai など、クラウドの隔離環境で動いている | 最初に `references/cowork.md` |
| `records.yaml` `plans.yaml` のキーが分からない | `references/data-keys.md` |

## 作業フォルダ

```
kakei.yaml          作業フォルダの目印と世帯型
lib/                共通部品（直さない）
periods/profile.yaml  世帯情報と勘定科目（全期間で共有）
periods/records.yaml  月ごとの実績
periods/plans.yaml    年ごとの予算・見通し・計画
periods/<期間ID>/    period.yaml（発行日）、comments.yaml（文章）、書類（.typ）
disclosures/<期間ID>/ 出力した PDF
```

期間 ID は `2026-11`（月次）、`2026-Q4`（四半期）、`2026-FY`（年度）。

| スクリプト | すること |
| --- | --- |
| `init.sh <フォルダ> <世帯型>` | 作業フォルダを作る |
| `new.sh <期間ID>` | 期間を作る（簡易版。月次は `records.yaml` に枠を足す。`--full` で通常版） |
| `check.sh <期間ID>` | 数値の整合を検算する |
| `build.sh <期間ID>` | PDF を出す |
| `preview.sh <期間ID> [書類名]` | PNG を出す |

手本は `<skill>/assets/examples/<世帯型>/`（profile、records、plans と、通常版の書類）。直接編集しない。

## 聞き方

- 選択肢で聞けるツール（AskUserQuestion など）があれば使う。1 回に最大 4 問。
- 初期設定と決算は、最初に全体の手順を示し、`[2/5] 科目を合わせる` のように今どこかを伝える。
- 分からないと言われたら、見本の値を仮の案として示し、あとで直せると伝える。仮の値は仮だと明記する。
