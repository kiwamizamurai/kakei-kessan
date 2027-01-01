---
title: 月次情報
description: 前年同月比を 12 か月並べる 1 枚の開示
sidebar:
  order: 4
---

小売や外食の企業が毎月出す月次情報をまねた、A4 横の 1 枚です。ファイルは `monthly/monthly-report.typ` です。

![月次情報](../../../assets/screenshots/monthly-report.png)

## 中身

| 欄 | 中身 | 使うデータ |
| --- | --- | --- |
| 収支 | 収入・支出・支出の区分ごとの前年同月比 | `history.income` `history.expense-by` `history.last-year` |
| 貯蓄率 | 当年と前年 | 同上 |
| 回数と単価 | 金額を回数と 1 回当たりの単価に分けた前年同月比 | `counts` |
| トピックス | 当月の動きの理由 | 文章 |

データがないときは、その旨を表示します。書き方は [data.yaml のキー一覧](/kakei-kessan/reference/data-keys/) を見てください。
