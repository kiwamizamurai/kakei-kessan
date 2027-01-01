---
title: 見本の比較
description: 5 つの見本世帯の紹介と、CI でビルドした PDF
sidebar:
  order: 0
---

`skills/kakei-kessan/assets/examples/` には、収入の形も家族構成も異なる 5 つの見本世帯があります。いずれも架空の世帯で、勘定科目の木（`profile.yaml`）、月ごとの金額（`records.yaml`）、年の予算と計画（`plans.yaml`）、状況説明の文章（`.typ`）を世帯ごとに書き下ろしています。自分の家計に近い世帯を手本に、`profile.yaml` をコピーして使えます。

PDF は main ブランチの最新のテンプレートから CI がビルドしたものです。**数値はすべて架空**です。

## 5 世帯の比較

同じ様式で、黒字の世帯も、赤字で純資産が負になる世帯も表現できます。年度（2026年度）の主な指標は次のとおりです（架空）。

| 見本 | 類型 | 年間収入 | 貯蓄率 | 純資産比率 |
| --- | --- | --- | --- | --- |
| [`freelance`](../../samples/freelance/) | 個人事業主 | 約659万円 | 17.8％ | 92.7％ |
| [`employee`](../../samples/employee/) | 会社員の共働き | 約970万円 | 38.5％ | 38.1％ |
| [`single`](../../samples/single/) | 会社員の単身 | 約455万円 | 27.6％ | 60.2％ |
| [`single-income`](../../samples/single-income/) | 会社員の片働き・子あり | 約677万円 | 7.4％ | 68.6％ |
| [`student`](../../samples/student/) | 学生の一人暮らし | 約154万円 | △10.6％ | △58.7％ |

## 空のひな形

`skills/kakei-kessan/assets/templates/` の空のひな形をそのままビルドしたものです。表・グラフはデータ駆動のまま、文章は空欄（`〔…〕`）になっています。新しい期間を始めると、ここから書類がコピーされます。

| 書類 | PDF |
| --- | --- |
| 月次決算短信 | [sample-monthly_earnings-report.pdf](/kakei-kessan/samples/freelance-monthly_earnings-report.pdf) |
| 月次決算説明資料 | [sample-monthly_presentation.pdf](/kakei-kessan/samples/freelance-monthly_presentation.pdf) |
| 月次情報 | [sample-monthly_monthly-report.pdf](/kakei-kessan/samples/freelance-monthly_monthly-report.pdf) |
| 四半期決算短信 | [sample-quarterly_earnings-report.pdf](/kakei-kessan/samples/freelance-quarterly_earnings-report.pdf) |
| 四半期決算説明資料 | [sample-quarterly_presentation.pdf](/kakei-kessan/samples/freelance-quarterly_presentation.pdf) |
| 通期業績予想の修正に関するお知らせ | [sample-quarterly_forecast-revision.pdf](/kakei-kessan/samples/freelance-quarterly_forecast-revision.pdf) |
| 質疑応答要旨 | [sample-quarterly_qa-summary.pdf](/kakei-kessan/samples/freelance-quarterly_qa-summary.pdf) |
| 固定資産の取得に関するお知らせ | [sample-quarterly_acquisition-notice.pdf](/kakei-kessan/samples/freelance-quarterly_acquisition-notice.pdf) |
| 有価証券報告書 | [sample-annual_securities-report.pdf](/kakei-kessan/samples/freelance-annual_securities-report.pdf) |
| 家計規約 | [sample-annual_household-rules.pdf](/kakei-kessan/samples/freelance-annual_household-rules.pdf) |
