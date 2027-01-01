---
name: kessan-close
description: 月次・四半期・年度の決算を締めて、periods/<期間ID>/ の data と書類を更新し、disclosures/ に PDF を出す。「11月の決算をやって」「2026-Q4 を作って」「この明細で今月の短信を書いて」のような依頼で使う。
---

# 決算を締める

設計は [`.claude/rules/architecture.md`](../../rules/architecture.md)、ディレクトリ・期間 ID・ファイル名は [`.claude/rules/periods-and-outputs.md`](../../rules/periods-and-outputs.md) に従う。

## 1. 期間を決める

- 依頼から期間 ID を決める（`2026-11`、`2026-Q4`、`2026-FY`）。曖昧なら 1 回だけ確認する。
- `periods/<期間ID>/` がなければ `mise run new <期間ID>` で作る。同じ種類の直前の期間があればそこから複製される。最初の期間は書類（`.typ`）だけが `templates/<種類>/` からコピーされ、`data.yaml` は作られない。どちらになったかを伝える。
- `periods/profile.yaml` がなければ、先に利用者と一緒に用意する（見本の `examples/freelance/profile.yaml` が手本。世帯情報と勘定科目を利用者の科目に書き換える）。
- 最初の期間は `data.yaml` が無いので、金額を集めて作る（手本は `examples/freelance/<種類>/data.yaml`）。
- すでに期間フォルダがある場合は、それを更新する。作り直さない。

## 2. 入力を集める

まず AskUserQuestion で集め方を選んでもらう。

- **ブラウザで集める**：`/collect-statements` の手順で、銀行・カード・証券のサイトから明細と残高を読み、data.yaml を埋める。終わったら手順 4 に進む。
- **数値を渡す**：利用者が金額を伝える。
- **前回から引き継ぐ**：変わらない値（予算、計画など）を直前の期間の data.yaml から写す。

数値を渡してもらう場合は、`periods/profile.yaml` の勘定科目（末端の科目キー）に沿って、足りないものだけを AskUserQuestion でまとめて尋ねる。推測で埋めない。

- 収入・支出の末端科目ごとの金額
- 期末残高（資産・負債・純資産の科目）
- キャッシュ・フローの科目（未収金・未払金の増減、積立、返済など）と期首の現金
- 前回の値は `periods/` の直前の期間の data から取る。予算・計画・前年同期で `periods/` にないものだけを尋ねる

## 3. data.yaml を書く

`periods/<期間ID>/data.yaml` だけを編集し、金額だけを入れる。合計・比率・期末残高は書かない。

1. `period` の年月と公表日。
2. `previous` を前回の `current` で置き換え、`current` に今回の金額を入れる。
3. 年累計（`ytd`）と、グラフ用の `history`（窓を 1 つ進める）を更新する。profile に `family-return` の役割があれば、`returns` `long-term` `history.return-by` も更新する。月次は `history.expense-by` `history.last-year` `counts` `fixed-costs`、四半期は `assumptions` `sensitivity` も更新する。剰余の見通しが前回発表から 10％以上動くときは `previous-forecast` に前回の値を残し、固定資産の取得を決めたときは `acquisition` を書く。該当しない期は、`forecast-revision.typ` `acquisition-notice.typ` を期間フォルダから消す。
4. [`.claude/rules/figure-consistency.md`](../../rules/figure-consistency.md) の関係（資産＝負債＋純資産、期首の現金＋CF＝期末の現金など）を `python3` で確かめ、結果を表で見せる。

## 4. 文章を書く

`periods/<期間ID>/` の書類の、状況説明の文章（概況、箇条書き、スライドタイトル、リスク、見通し）を、data.yaml の数値に基づいて書く。表・KPI・グラフの数値は data から自動で出るので、書類側では触らない。

1. 前の期間と比べて大きく動いた科目（増減率が大きいもの、予算との差が大きいもの）を `python3` で洗い出す。
2. 動いた理由は data からは分からない。推測で書かず、AskUserQuestion で利用者に聞く。1 回に最大 4 問、選択肢には考えられる理由を並べる（例：「食費 +12％ の主な理由は？」→「外食が増えた」「まとめ買い」「値上げ」）。
3. 聞いた理由と data の数値で文章を書く。文章中の数値は data と食い違わないようにする。「前回の宿題への回答」は、直前の期間の書類で掲げた課題と施策を読み、今回の結果と判定を書く。
4. 書いた文章の要点を見せ、AskUserQuestion で「このままでよい」「直したい」を選んでもらう。

- 表記は [`.claude/rules/number-format.md`](../../rules/number-format.md) に従う。コードにコメントを書かない。
- `templates/` は触らない。

## 5. 確認して出力する

1. `mise run build <期間ID>` で警告・エラーがないこと。
2. `/figure-check <期間ID>` で検算する。
3. `mise run preview <期間ID>` の PNG を Read で開き、はみ出し・重なりを確認する。
4. 出力したファイルを `disclosures/<期間ID>/<期間ID>_<書類名>.pdf` の形で一覧にして伝える。

`periods/` と `disclosures/` の中身は commit しない。頼まれた場合は、リポジトリが非公開であることを確かめてからにする。
