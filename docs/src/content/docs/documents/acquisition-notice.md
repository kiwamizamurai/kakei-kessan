---
title: 固定資産の取得
description: 大きな買い物を決めたときのお知らせ
sidebar:
  order: 7
---

車や住宅の設備などの取得を決めたときに出す、A4 縦のお知らせです。ファイルは `quarterly/acquisition-notice.typ` です。

![固定資産の取得に関するお知らせ](../../../assets/screenshots/acquisition-notice.png)

## 中身

| 欄 | 中身 | 使うデータ |
| --- | --- | --- |
| 取得の理由 | 買う理由 | 文章 |
| 資産の概要 | 名称、取得価額、予定時期、使用年数 | `acquisition` |
| 資金計画 | 調達の内訳 | `acquisition.funding` |
| 家計への影響 | 年間負担、手元資金の支出、流動性の変化 | `acquisition` `bs` `pl.ytd` |

`acquisition` がないときは「該当事項はありません」と表示します。
