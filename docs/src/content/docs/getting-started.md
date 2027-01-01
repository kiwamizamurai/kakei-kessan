---
title: はじめかた
description: AI に 1 行頼んで、最初の決算を出すまで
---

## ボタンで始める

指示文が入った状態で Claude が開きます。内容を確かめて、送信してください（自動では実行されません）。

<p>
  <a class="open-claude" href="claude://code/new?q=https%3A%2F%2Fgithub.com%2Fkiwamizamurai%2Fkakei-kessan%20%E3%81%AE%20kakei-kessan%20%E3%82%B9%E3%82%AD%E3%83%AB%E3%82%92%E3%82%A4%E3%83%B3%E3%82%B9%E3%83%88%E3%83%BC%E3%83%AB%E3%81%97%E3%81%A6%E3%80%81%E5%AE%B6%E8%A8%88%E3%81%AE%E6%B1%BA%E7%AE%97%E3%82%92%E5%A7%8B%E3%82%81%E3%81%A6">Claude Desktop で始める</a>
  <a class="open-claude" href="claude-cli://open?q=https%3A%2F%2Fgithub.com%2Fkiwamizamurai%2Fkakei-kessan%20%E3%81%AE%20kakei-kessan%20%E3%82%B9%E3%82%AD%E3%83%AB%E3%82%92%E3%82%A4%E3%83%B3%E3%82%B9%E3%83%88%E3%83%BC%E3%83%AB%E3%81%97%E3%81%A6%E3%80%81%E5%AE%B6%E8%A8%88%E3%81%AE%E6%B1%BA%E7%AE%97%E3%82%92%E5%A7%8B%E3%82%81%E3%81%A6">ターミナルの Claude Code で始める</a>
</p>

- **Claude Desktop**：Code の画面が開きます。作業するフォルダを聞かれたら選んでください。
- **ターミナル**：一度も Claude Code とやり取りしていないと、リンクは反応しません。
- ボタンが反応しないときは、下の 1 行をコピーして渡してください。

## Claude Cowork で始める（試験的）

Cowork は、上のボタンや 1 行の指示ではスキルが入りません。先にアップロードします。

1. [kakei-kessan.zip をダウンロード](https://github.com/kiwamizamurai/kakei-kessan/releases/latest/download/kakei-kessan.zip)する。
2. [claude.ai/plugins](https://claude.ai/plugins) で「Add」→「Upload plugin」を選び、ZIP を渡す。
3. Cowork で、家計データを置く空のフォルダを接続する。
4. 下のボタンを押して、内容を確かめて送信する。

<p>
  <a class="open-claude" href="claude://cowork/new?q=kakei-kessan%20%E3%82%B9%E3%82%AD%E3%83%AB%E3%81%A7%E3%80%81%E5%AE%B6%E8%A8%88%E3%81%AE%E6%B1%BA%E7%AE%97%E3%82%92%E5%A7%8B%E3%82%81%E3%81%A6">Claude Cowork で始める</a>
</p>

Cowork では処理がクラウドで行われます。読んだ明細や金額は Anthropic のサーバーで扱われるので、金額は口頭か CSV で渡すことをおすすめします。

何も入っていない Linux で PDF が出るところまでは確認していますが、Cowork の上ではまだ確かめていません。うまく動かないときは [Issue](https://github.com/kiwamizamurai/kakei-kessan/issues) で知らせてください。

## 1 行で始める

AI エージェント（Claude Desktop の Code か、ターミナルの Claude Code を想定）に、次の 1 行を渡します。

```text wrap
https://github.com/kiwamizamurai/kakei-kessan の kakei-kessan スキルをインストールして、家計の決算を始めて
```

自分でインストールする場合は次のとおりです（`gh skill` は GitHub CLI のプレビュー機能です）。

```sh wrap
gh skill install kiwamizamurai/kakei-kessan kakei-kessan --agent claude-code --scope user
```

インストール後にスキルが見つからないときは、Claude Code を開き直して「家計の決算を始めたい」と話しかけます。

## ウィザードの流れ

| 段階 | 聞かれること |
| --- | --- |
| 1. 環境 | Typst と Noto CJK フォントが足りなければ、入れてよいか |
| 2. 世帯型 | 個人事業主・共働き・単身・片働き・学生のどれに近いか、作業フォルダの場所 |
| 3. 科目 | 収入の種類、支出の区分、資産と負債 |
| 4. 金額 | 最初に締める月と、金額の集め方（サイトから・CSV・口頭） |
| 5. PDF | 増減の理由やトピック |

過去の月のデータがなくても始められます。

## 最初にできる書類

最初は**簡易版**です。決算短信（サマリーと財務諸表）と、決算説明資料のスライドができます。聞かれるのは、その月の収支と月末の残高だけです。残高が分からない科目は「未確認」として注記されます。翌月からは、前月比と推移が自動で増えます。

予算、前年同期、通期の見通し、キャッシュ・フロー、有価証券報告書まで載せる[通常版](../documents/earnings-report/)は、データがたまってから「通常版で作って」と頼みます。

## 相談しながら仕上げる

最初の PDF は下書きです。AI が今月の要点と仮に置いた扱いを伝え、「直すところや足したい情報はあるか」を聞きます。「これで完成」と答えるまで、作り直します。

| 足せる情報 | 書類の変化 |
| --- | --- |
| 未確認の残高 | 注記が消え、純資産に入る |
| 支出の理由、来月の予定 | 説明文と「今後の予定」が出る |
| 前の月の明細 | 前月比と推移が出る |
| 当月の予算、年間の見通し、月額の契約 | それぞれのページが出る |
| 賞与などの一過性の収支 | それを除いた剰余が併記される |

## データの置き場所

決算は手元の作業フォルダ（既定は `~/kakei/`）に置かれます。家計の実際の数値が入るので、公開しないでください。

## 必要なもの

- Typst 0.15 以上、Noto CJK フォント、PNG の確認に poppler
- macOS か Linux
- サイトから明細を集める場合は Claude in Chrome（なくても CSV や口頭で使えます）
