---
title: 決算説明資料
description: 月次・四半期の決算説明資料のスライド構成と、各スライドがどこから作られるか
sidebar:
  order: 2
---

上場企業の決算説明会資料をまねた 16:9 のスライドです。月次（`monthly/presentation.typ`、16 枚）と四半期（`quarterly/presentation.typ`、33 枚）があります。家族還元のスライドは、profile に `family-return` の役割があるときだけ出ます。表・KPI・グラフは data から作り、スライドのタイトルと箇条書きは毎期書きます。

![表紙](../../../assets/screenshots/monthly-cover.png)

## 月次（16 枚）

| # | スライド | 中身 | 元になるもの |
| --- | --- | --- | --- |
| 1 | 表紙 | 期間、資料名、世帯名 | `period`、`household` |
| 2 | 目次 | | 文章 |
| 3 | ハイライト | 当月剰余・貯蓄率・純資産の KPI と要点 | `pl` `bs`、**要点は文章** |
| 4 | 前回の宿題への回答 | 前回掲げた目標と今回の結果 | **文章** |
| 5 | 収支サマリー | 前月・予算・当月の収入・支出・家族還元・剰余、収入比、前月比・予算比 | `pl.previous` `pl.budget` `pl.current` |
| 6 | 剰余の増減要因 | 影響の大きい科目ごとの増減ブリッジ | `pl.previous` `pl.current` |
| 7 | 収入の内訳 | 収入科目ごとの前月・当月と、12 か月の積み上げ棒 | 収入科目、`history.income-by` |
| 8 | 支出の明細 | 支出科目ごとの前月・予算・当月 | 支出科目、`pl` |
| 9 | 家族還元の状況 | 12 か月の還元の内訳と還元性向、方針の判定 | `history.return-by` `return-policy` `returns` |
| 10 | 固定費の指標 | 定額契約の月額と増減の内訳 | `fixed-costs` |
| 11 | 月次推移 | 12 か月の収入（棒）と剰余（折れ線） | `history` |
| 12 | 財政状態 | 前月末・当月末の資産・負債・純資産と純資産の推移 | `bs`、`history.net-assets` |
| 13 | キャッシュ・フロー | 剰余から現金の増減まで | `cf` |
| 14 | 年間計画の進捗 | 年累計・通期予想・進捗率・着地見込み | `pl.ytd` `forecast` `pl.next-budget` |
| 15 | 翌月の計画 | 翌月の予算と予定 | `pl.next-budget`、文章 |
| 16 | 参考資料 | 12 か月のデータと KPI | `history` |

![ハイライト](../../../assets/screenshots/monthly-highlight.png)

![収支サマリー](../../../assets/screenshots/monthly-summary.png)

![剰余の増減要因](../../../assets/screenshots/monthly-bridge.png)

![月次推移](../../../assets/screenshots/monthly-trend.png)

![年間計画の進捗](../../../assets/screenshots/monthly-progress.png)

## 四半期（33 枚）

4 つの章に中扉を入れた構成です。

![中扉](../../../assets/screenshots/quarterly-divider.png)

| # | スライド | 元になるもの |
| --- | --- | --- |
| 1〜4 | 表紙、目次、ハイライト、前回の宿題への回答 | `period`、`household`、`pl` `bs`、文章 |
| 5〜11 | **決算概要**：損益サマリー（前年・計画・当期）、剰余の増減分析、貯蓄率の逆ツリー、財政状態、キャッシュ・フロー、キャッシュ・アロケーション | `pl` `bs` `cf` |
| 12〜16 | **収入の状況**：収入源別、継続契約の内訳、スポット開発の案件別、配当と投資残高 | 収入科目、`history.income-by`、見本固有の表 |
| 17〜20 | **支出の状況**：支出内訳、生活費の明細、税金・事業経費の明細 | 支出科目、`pl` |
| 21〜31 | **計画と見通し**：四半期推移、計画の進捗、予想の前提と感応度、外部要因、重点施策、リスク、家族還元、内部留保、3 ヶ年計画と KPI、剰余の長期推移 | `history` `forecast` `sensitivity` `saving` `long-term`、文章 |
| 32〜33 | 参考資料：四半期データ、月次データ | `history` `monthly` |

![キャッシュ・フロー](../../../assets/screenshots/quarterly-cash-flow.png)

![収入源別](../../../assets/screenshots/quarterly-income.png)

継続契約の内訳（14 枚目）、スポット開発の案件別（15 枚目）、配当と投資残高（16 枚目）、税金・事業経費の明細（20 枚目）、外部要因・施策・リスク・3 ヶ年計画（25〜30 枚目）は、フリーランスの見本に固有の内容です。自分の科目と状況に合わせて作り替えるか、削除してください。

## 毎期書くもの

- スライドのタイトル（「論点：結論」の形。例「ハイライト：剰余19.6万円、受注残115万円を確保」）
- 箇条書き、読み方、見方、コメント欄
- 翌期の計画・施策・リスク

タイトルや箇条書きの数値は手書きです。表やグラフの数値と食い違わないように確かめてください。

## 分析と還元のスライド

| スライド | 資料 | 中身 | 使うデータ |
| --- | --- | --- | --- |
| 固定費の指標 | 月次 | 定額契約の月額を、新規・解約・値上げ・値下げに分ける | `fixed-costs` |
| 貯蓄率の逆ツリー | 四半期 | 貯蓄率を支出の区分と生活費の費目に分解する | `pl.ytd` `pl.ytd-last-year` |
| 予想の前提と感応度 | 四半期 | 前提の一覧と、収入・支出・資産が動いたときの影響額 | `assumptions` `sensitivity` |
| キャッシュ・アロケーション | 四半期 | 資金の源泉と使い道を 2 本の棒で示す | `cf` |
| 家族還元の状況 | 月次・四半期 | 普通・記念・特別配当と還元性向、方針の判定 | `returns` `return-policy` |
| 家族優待 | 四半期 | ふるさと納税の返礼品と寄附額 | `benefits` |

![キャッシュ・アロケーション](../../../assets/screenshots/quarterly-allocation.png)

![家族還元の状況](../../../assets/screenshots/quarterly-return.png)

![固定費の指標](../../../assets/screenshots/monthly-fixed-costs.png)

![貯蓄率の逆ツリー](../../../assets/screenshots/quarterly-ratio-tree.png)

![予想の前提と感応度](../../../assets/screenshots/quarterly-sensitivity.png)
