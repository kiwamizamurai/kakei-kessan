---
title: 業績予想の修正
description: 通期の見通しを変えたときのお知らせ
sidebar:
  order: 5
---

通期の見通しを前回の発表から変えたときに出す、A4 縦のお知らせです。ファイルは `quarterly/forecast-revision.typ` です。見本では、剰余の見通しが 10％以上動いたときに作る決まりにしています。

![通期業績予想の修正に関するお知らせ](../../../assets/screenshots/forecast-revision.png)

## 中身

| 欄 | 中身 | 使うデータ |
| --- | --- | --- |
| 通期業績予想の修正 | 前回予想、今回予想、増減額、増減率、前期実績 | `previous-forecast` `forecast` `last-fiscal-year` |
| 修正の理由 | 収入と支出の見通しが変わった理由 | 文章 |
| 家族還元予想 | 還元の予想を変えるかどうか | 文章 |

`previous-forecast` がないときは「修正はありません」と表示します。使わない四半期は、ファイルを消せばビルドされません。
