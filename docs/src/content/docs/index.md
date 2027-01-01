---
title: kakei-kessan
description: 家計を上場企業の開示書類の様式で書く Typst テンプレート集
sidebar:
  label: 概要
---

家計を、決算短信・決算説明資料・有価証券報告書や、月次情報などのお知らせの様式で締めるための Typst テンプレート集と、それを使う AI エージェント向けのスキルです。毎月・四半期・年度ごとに、AI に頼んで使います。

<video controls playsinline preload="metadata" poster="/kakei-kessan/demo/poster.jpg" src="/kakei-kessan/demo/kakei-kessan.mp4" style="width:100%;border-radius:8px;"></video>

ボタンを押すと、指示文が入った状態で Claude が開きます。内容を確かめて、送信してください。

<p>
  <a class="open-claude" href="claude://code/new?q=https%3A%2F%2Fgithub.com%2Fkiwamizamurai%2Fkakei-kessan%20%E3%81%AE%20kakei-kessan%20%E3%82%B9%E3%82%AD%E3%83%AB%E3%82%92%E3%82%A4%E3%83%B3%E3%82%B9%E3%83%88%E3%83%BC%E3%83%AB%E3%81%97%E3%81%A6%E3%80%81%E5%AE%B6%E8%A8%88%E3%81%AE%E6%B1%BA%E7%AE%97%E3%82%92%E5%A7%8B%E3%82%81%E3%81%A6">Claude Desktop で始める</a>
  <a class="open-claude" href="claude-cli://open?q=https%3A%2F%2Fgithub.com%2Fkiwamizamurai%2Fkakei-kessan%20%E3%81%AE%20kakei-kessan%20%E3%82%B9%E3%82%AD%E3%83%AB%E3%82%92%E3%82%A4%E3%83%B3%E3%82%B9%E3%83%88%E3%83%BC%E3%83%AB%E3%81%97%E3%81%A6%E3%80%81%E5%AE%B6%E8%A8%88%E3%81%AE%E6%B1%BA%E7%AE%97%E3%82%92%E5%A7%8B%E3%82%81%E3%81%A6">ターミナルの Claude Code で始める</a>
</p>

ボタンが反応しないときは、Claude Desktop の Code か、ターミナルの Claude Code に次の 1 行を渡してください。

```text wrap
https://github.com/kiwamizamurai/kakei-kessan の kakei-kessan スキルをインストールして、家計の決算を始めて
```

Claude Cowork で使う場合は、先にスキルをアップロードします（[はじめかた](getting-started/#claude-cowork-で始める試験的)）。

## できること

家族のお金の話を、楽しく、会計の考え方にもとづいてできます。収支は損益計算書、財産は貸借対照表、旅行やプレゼントは株主還元の考え方で整理するので、使ううちに会計やファイナンスの言葉が身につきます。

| こんな時 | 頼み方 | できるもの |
| --- | --- | --- |
| 毎月の締め | 11月の決算をやって | 決算短信と説明資料 |
| 月の動きを追う | 月次情報を作って | [月次情報](documents/monthly-report/)（通常版） |
| 四半期の区切り | 第3四半期の決算をやって | 四半期の決算短信と説明資料 |
| 年の見通しが変わった | 見通しが変わったから、お知らせを出して | [業績予想の修正](documents/forecast-revision/)（通常版） |
| 大きな買い物を決めた | バイクを買うことにした | [固定資産の取得](documents/acquisition-notice/)（通常版） |
| 家族会議のあと | 出た質問と答えをまとめて | [質疑応答要旨](documents/qa-summary/)（通常版） |
| 一年の締め | 今年の有価証券報告書を作って | [有価証券報告書](documents/securities-report/) |
| 数字が不安 | 合ってるか見て | 検算 |

銀行・カード・証券のサイトは、ログインを自分で済ませれば AI が読み取ります（Claude in Chrome）。AI はパスワードを入力しません。CSV や口頭で渡すこともできます。

## しくみ

| ファイル | 中身 | 書き換える頻度 |
| --- | --- | --- |
| `profile.yaml` | 世帯の情報、勘定科目の木、明細の取得元 | 最初に 1 回 |
| `records.yaml` | 月ごとの金額 | 毎月 |
| `plans.yaml` | 予算、見通し、積立と還元の計画 | 年初と改定時 |
| `*.typ`（書類） | 文章とレイアウト | 毎期（文章） |

書類は特定の科目を知らず、`profile.yaml` の科目の木から表とグラフを組み立てます。合計・比率・増減率は計算で出すので、数値が食い違いません。フリーランスでも会社員でも、科目を定義すれば同じ書類が使えます。

## 書類

| 書類 | 作る期間 |
| --- | --- |
| [決算短信](documents/earnings-report/) | 毎月・四半期 |
| [決算説明資料](documents/presentation/) | 毎月・四半期 |
| [有価証券報告書](documents/securities-report/) | 年度 |
| [家計規約](documents/securities-report/#家計規約) | 年度 |
| [月次情報](documents/monthly-report/) | 毎月 |
| [業績予想の修正](documents/forecast-revision/) | 見通しを変えた四半期 |
| [質疑応答要旨](documents/qa-summary/) | 四半期 |
| [固定資産の取得](documents/acquisition-notice/) | 取得を決めたとき |

支出に `family-return` の区分を作ると、旅行やプレゼントを「家族還元」として、配当にあたる形で書類に載せられます。

## 見本

数値はすべて架空です。

![月次決算短信](../../assets/screenshots/monthly-earnings-report.png)

![月次決算説明資料のハイライト](../../assets/screenshots/monthly-highlight.png)

![有価証券報告書](../../assets/screenshots/securities-report.png)

会社員世帯の例。同じ書類が別の科目で組み上がります。

![会社員世帯の収入の内訳](../../assets/screenshots/employee-income.png)

個人事業主・会社員の共働き・単身・片働き・学生の 5 世帯の紹介と全書類の PDF は、[見本の世帯](reference/samples/) にまとめています。黒字でない学生世帯も同じ様式で表現しています。
