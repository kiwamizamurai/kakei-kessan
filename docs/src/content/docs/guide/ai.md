---
title: AI で決算する
description: Claude Code のスキルで明細を集め、文章を書き、検算する
sidebar:
  order: 4
---

リポジトリを Claude Code で開くと、次のスキルが使えます。確認はすべて選択式の質問で行います。

| スキル | すること |
| --- | --- |
| `/collect-statements` | Claude in Chrome で銀行・カード・証券のサイトから明細と残高を読み、科目に振り分けて `data.yaml` を埋める |
| `/kessan-close` | `data.yaml` の数値から文章を書き、PDF を出す。増減の理由は推測せずに聞く |
| `/figure-check` | data の整合と、文章中の数値を検算する |

ふだんは `/kessan-close 2026-11` と頼めば、集め方を選ぶところから進みます。

## 明細を集めるときの約束

- ログインは自分で行う。Claude は ID・パスワード・ワンタイムコードを扱わない
- サイトでは読むだけ。振込・支払・設定変更はしない
- ダウンロードは毎回許可を取る。保存先は `periods/<期間ID>/sources/`
- 口座番号やカード番号は書き写さない
