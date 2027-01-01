---
title: kakei-kessan
description: 家計を上場企業の開示書類の様式で書く Typst テンプレート集
sidebar:
  label: 概要
---

家計を、決算短信・決算説明資料・有価証券報告書や、月次情報などのお知らせの様式で締めるための Typst テンプレート集です。自分用にコピーして、毎月・四半期・年度ごとに自宅で使います。

## しくみ

| ファイル | 中身 | 書き換える頻度 |
| --- | --- | --- |
| `profile.yaml` | 世帯の情報、勘定科目の木、明細の取得元 | 最初に 1 回 |
| `data.yaml` | その期間の金額だけ | 毎期 |
| `*.typ`（書類） | 文章とレイアウト | 毎期（文章） |

書類は特定の科目を知らず、`profile.yaml` の科目の木から表とグラフを組み立てます。合計・比率・増減率は計算で出すので、数値が食い違いません。フリーランスでも会社員でも、科目を定義すれば同じ書類が使えます。

## 書類

| 書類 | 作る期間 |
| --- | --- |
| [決算短信](documents/earnings-report/) | 毎月・四半期 |
| [決算説明資料](documents/presentation/) | 毎月・四半期 |
| [有価証券報告書](documents/securities-report/) | 年度 |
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
