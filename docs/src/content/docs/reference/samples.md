---
title: 見本の世帯
description: 5 つの見本世帯の紹介と、CI でビルドした PDF
sidebar:
  order: 1
---

`examples/` には、収入の形も家族構成も異なる 5 つの見本世帯があります。いずれも架空の世帯で、勘定科目の木（`profile.yaml`）、各期間の金額（`data.yaml`）、状況説明の文章（`.typ`）を世帯ごとに書き下ろしています。自分の家計に近い世帯を手本に、`profile.yaml` をコピーして使えます。

PDF は main ブランチの最新のテンプレートから CI がビルドしたものです。**数値はすべて架空**です。

## 5 世帯の比較

同じ様式で、黒字の世帯も、赤字で純資産が負になる世帯も表現できます。年度（2026年度）の主な指標は次のとおりです（架空）。

| 見本 | 類型 | 年間収入 | 貯蓄率 | 純資産比率 |
| --- | --- | --- | --- | --- |
| `freelance` | 個人事業主 | 約659万円 | 17.8％ | 92.7％ |
| `employee` | 会社員の共働き | 約970万円 | 38.5％ | 38.1％ |
| `single` | 会社員の単身 | 約455万円 | 27.6％ | 60.2％ |
| `single-income` | 会社員の片働き・子あり | 約677万円 | 7.4％ | 68.6％ |
| `student` | 学生の一人暮らし | 約154万円 | △10.6％ | △58.7％ |

## 個人事業主（`freelance`）

フリーランスで働く世帯です。収入は継続契約（顧問・保守）とスポット開発、受取配当・利子等から成り、これを報告セグメントとしています。事業に使う車両を見積時価で資産に計上し、時価の変動は固定資産評価差額として純資産で受けます。借入が少なく、繰越剰余金を積み上げた自己資本の厚い家計です。

| 書類 | PDF |
| --- | --- |
| 月次決算短信 | [freelance-monthly_earnings-report.pdf](/kakei-kessan/samples/freelance-monthly_earnings-report.pdf) |
| 月次決算説明資料 | [freelance-monthly_presentation.pdf](/kakei-kessan/samples/freelance-monthly_presentation.pdf) |
| 月次情報 | [freelance-monthly_monthly-report.pdf](/kakei-kessan/samples/freelance-monthly_monthly-report.pdf) |
| 四半期決算短信 | [freelance-quarterly_earnings-report.pdf](/kakei-kessan/samples/freelance-quarterly_earnings-report.pdf) |
| 四半期決算説明資料 | [freelance-quarterly_presentation.pdf](/kakei-kessan/samples/freelance-quarterly_presentation.pdf) |
| 通期業績予想の修正に関するお知らせ | [freelance-quarterly_forecast-revision.pdf](/kakei-kessan/samples/freelance-quarterly_forecast-revision.pdf) |
| 質疑応答要旨 | [freelance-quarterly_qa-summary.pdf](/kakei-kessan/samples/freelance-quarterly_qa-summary.pdf) |
| 固定資産の取得に関するお知らせ | [freelance-quarterly_acquisition-notice.pdf](/kakei-kessan/samples/freelance-quarterly_acquisition-notice.pdf) |
| 有価証券報告書 | [freelance-annual_securities-report.pdf](/kakei-kessan/samples/freelance-annual_securities-report.pdf) |

## 会社員の共働き（`employee`）

夫婦ともに会社員の世帯です。収入は世帯主・配偶者それぞれの給与に、賞与・副業収入・受取配当・利子等が加わります。住宅ローンを抱え、住宅を見積時価で資産に計上しています。収入が大きく貯蓄率も高い一方、住宅ローンの残高があるため純資産比率は中程度です。家計は配偶者が担当し、意思決定は家族会議で行います。

| 書類 | PDF |
| --- | --- |
| 月次決算短信 | [employee-monthly_earnings-report.pdf](/kakei-kessan/samples/employee-monthly_earnings-report.pdf) |
| 月次決算説明資料 | [employee-monthly_presentation.pdf](/kakei-kessan/samples/employee-monthly_presentation.pdf) |
| 月次情報 | [employee-monthly_monthly-report.pdf](/kakei-kessan/samples/employee-monthly_monthly-report.pdf) |
| 四半期決算短信 | [employee-quarterly_earnings-report.pdf](/kakei-kessan/samples/employee-quarterly_earnings-report.pdf) |
| 四半期決算説明資料 | [employee-quarterly_presentation.pdf](/kakei-kessan/samples/employee-quarterly_presentation.pdf) |
| 通期業績予想の修正に関するお知らせ | [employee-quarterly_forecast-revision.pdf](/kakei-kessan/samples/employee-quarterly_forecast-revision.pdf) |
| 質疑応答要旨 | [employee-quarterly_qa-summary.pdf](/kakei-kessan/samples/employee-quarterly_qa-summary.pdf) |
| 固定資産の取得に関するお知らせ | [employee-quarterly_acquisition-notice.pdf](/kakei-kessan/samples/employee-quarterly_acquisition-notice.pdf) |
| 有価証券報告書 | [employee-annual_securities-report.pdf](/kakei-kessan/samples/employee-annual_securities-report.pdf) |

## 会社員の単身（`single`）

賃貸で一人暮らしをする会社員の世帯です。収入は給与・賞与・受取配当・利子等。大きな固定資産を持たず、奨学金の返済を続けながら、NISA で資産形成を進める身軽な家計です。固定費が小さいため貯蓄率が高く、純資産を着実に積み上げています。

| 書類 | PDF |
| --- | --- |
| 月次決算短信 | [single-monthly_earnings-report.pdf](/kakei-kessan/samples/single-monthly_earnings-report.pdf) |
| 月次決算説明資料 | [single-monthly_presentation.pdf](/kakei-kessan/samples/single-monthly_presentation.pdf) |
| 月次情報 | [single-monthly_monthly-report.pdf](/kakei-kessan/samples/single-monthly_monthly-report.pdf) |
| 四半期決算短信 | [single-quarterly_earnings-report.pdf](/kakei-kessan/samples/single-quarterly_earnings-report.pdf) |
| 四半期決算説明資料 | [single-quarterly_presentation.pdf](/kakei-kessan/samples/single-quarterly_presentation.pdf) |
| 通期業績予想の修正に関するお知らせ | [single-quarterly_forecast-revision.pdf](/kakei-kessan/samples/single-quarterly_forecast-revision.pdf) |
| 質疑応答要旨 | [single-quarterly_qa-summary.pdf](/kakei-kessan/samples/single-quarterly_qa-summary.pdf) |
| 固定資産の取得に関するお知らせ | [single-quarterly_acquisition-notice.pdf](/kakei-kessan/samples/single-quarterly_acquisition-notice.pdf) |
| 有価証券報告書 | [single-annual_securities-report.pdf](/kakei-kessan/samples/single-annual_securities-report.pdf) |

## 会社員の片働き・子あり（`single-income`）

配偶者が家計を担当する片働き・子育て世帯です。収入は世帯主の給与・賞与に、児童手当等が加わります。教育費や自動車ローンの負担が大きく、賞与も家族の支出で相殺されるため、収入の割に貯蓄率は低めです。

| 書類 | PDF |
| --- | --- |
| 月次決算短信 | [single-income-monthly_earnings-report.pdf](/kakei-kessan/samples/single-income-monthly_earnings-report.pdf) |
| 月次決算説明資料 | [single-income-monthly_presentation.pdf](/kakei-kessan/samples/single-income-monthly_presentation.pdf) |
| 月次情報 | [single-income-monthly_monthly-report.pdf](/kakei-kessan/samples/single-income-monthly_monthly-report.pdf) |
| 四半期決算短信 | [single-income-quarterly_earnings-report.pdf](/kakei-kessan/samples/single-income-quarterly_earnings-report.pdf) |
| 四半期決算説明資料 | [single-income-quarterly_presentation.pdf](/kakei-kessan/samples/single-income-quarterly_presentation.pdf) |
| 通期業績予想の修正に関するお知らせ | [single-income-quarterly_forecast-revision.pdf](/kakei-kessan/samples/single-income-quarterly_forecast-revision.pdf) |
| 質疑応答要旨 | [single-income-quarterly_qa-summary.pdf](/kakei-kessan/samples/single-income-quarterly_qa-summary.pdf) |
| 固定資産の取得に関するお知らせ | [single-income-quarterly_acquisition-notice.pdf](/kakei-kessan/samples/single-income-quarterly_acquisition-notice.pdf) |
| 有価証券報告書 | [single-income-annual_securities-report.pdf](/kakei-kessan/samples/single-income-annual_securities-report.pdf) |

## 学生の一人暮らし（`student`）

仕送りとアルバイトで暮らす学生の世帯です。収入が生活費に届かず、不足を貸与奨学金の借入れで補うため、収支は赤字、純資産は負（債務超過）です。財務活動によるキャッシュ・フローが借入でプラスになる点が、ほかの世帯と異なります。黒字でない家計も、同じ開示様式のまま表現できることを示す例です。

| 書類 | PDF |
| --- | --- |
| 月次決算短信 | [student-monthly_earnings-report.pdf](/kakei-kessan/samples/student-monthly_earnings-report.pdf) |
| 月次決算説明資料 | [student-monthly_presentation.pdf](/kakei-kessan/samples/student-monthly_presentation.pdf) |
| 月次情報 | [student-monthly_monthly-report.pdf](/kakei-kessan/samples/student-monthly_monthly-report.pdf) |
| 四半期決算短信 | [student-quarterly_earnings-report.pdf](/kakei-kessan/samples/student-quarterly_earnings-report.pdf) |
| 四半期決算説明資料 | [student-quarterly_presentation.pdf](/kakei-kessan/samples/student-quarterly_presentation.pdf) |
| 通期業績予想の修正に関するお知らせ | [student-quarterly_forecast-revision.pdf](/kakei-kessan/samples/student-quarterly_forecast-revision.pdf) |
| 質疑応答要旨 | [student-quarterly_qa-summary.pdf](/kakei-kessan/samples/student-quarterly_qa-summary.pdf) |
| 固定資産の取得に関するお知らせ | [student-quarterly_acquisition-notice.pdf](/kakei-kessan/samples/student-quarterly_acquisition-notice.pdf) |
| 有価証券報告書 | [student-annual_securities-report.pdf](/kakei-kessan/samples/student-annual_securities-report.pdf) |

## 空のひな形

`templates/` の空のひな形をそのままビルドしたものです。表・グラフはデータ駆動のまま、文章は空欄（`〔…〕`）になっています。`mise run new` で新しい期間を始めると、ここから書類がコピーされます。

| 書類 | PDF |
| --- | --- |
| 月次決算短信 | [sample-monthly_earnings-report.pdf](/kakei-kessan/samples/sample-monthly_earnings-report.pdf) |
| 月次決算説明資料 | [sample-monthly_presentation.pdf](/kakei-kessan/samples/sample-monthly_presentation.pdf) |
| 月次情報 | [sample-monthly_monthly-report.pdf](/kakei-kessan/samples/sample-monthly_monthly-report.pdf) |
| 四半期決算短信 | [sample-quarterly_earnings-report.pdf](/kakei-kessan/samples/sample-quarterly_earnings-report.pdf) |
| 四半期決算説明資料 | [sample-quarterly_presentation.pdf](/kakei-kessan/samples/sample-quarterly_presentation.pdf) |
| 通期業績予想の修正に関するお知らせ | [sample-quarterly_forecast-revision.pdf](/kakei-kessan/samples/sample-quarterly_forecast-revision.pdf) |
| 質疑応答要旨 | [sample-quarterly_qa-summary.pdf](/kakei-kessan/samples/sample-quarterly_qa-summary.pdf) |
| 固定資産の取得に関するお知らせ | [sample-quarterly_acquisition-notice.pdf](/kakei-kessan/samples/sample-quarterly_acquisition-notice.pdf) |
| 有価証券報告書 | [sample-annual_securities-report.pdf](/kakei-kessan/samples/sample-annual_securities-report.pdf) |
