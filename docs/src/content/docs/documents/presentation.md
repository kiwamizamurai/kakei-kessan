---
title: 決算説明資料
description: 月次・四半期の決算説明資料のスライド構成と、各スライドがどこから作られるか
sidebar:
  order: 2
---

上場企業の決算説明会資料をまねた 16:9 のスライドです。月次（`monthly/presentation.typ`、13 枚）と四半期（`quarterly/presentation.typ`、27 枚）があります。表・KPI・グラフは data から作り、スライドのタイトルと箇条書きは毎期書きます。

![表紙](../../../assets/screenshots/monthly-cover.png)

## 月次（13 枚）

| # | スライド | 中身 | 元になるもの |
| --- | --- | --- | --- |
| 1 | 表紙 | 期間、資料名、世帯名 | `period`、`household` |
| 2 | 目次 | | 文章 |
| 3 | ハイライト | 当月剰余・貯蓄率・純資産の KPI と要点 | `pl` `bs`、**要点は文章** |
| 4 | 収支サマリー | 前月・予算・当月の収入・支出・剰余、収入比、前月比・予算比 | `pl.previous` `pl.budget` `pl.current` |
| 5 | 剰余の増減要因 | 前月剰余から当月剰余への増減ブリッジ | `pl.previous` `pl.current` |
| 6 | 収入の内訳 | 収入科目ごとの前月・当月と、12 か月の積み上げ棒 | 収入科目、`history.income-by` |
| 7 | 支出の明細 | 支出科目ごとの前月・予算・当月 | 支出科目、`pl` |
| 8 | 月次推移 | 12 か月の収入（棒）と剰余（折れ線） | `history` |
| 9 | 財政状態 | 前月末・当月末の資産・負債・純資産と純資産の推移 | `bs`、`history.net-assets` |
| 10 | キャッシュ・フロー | 剰余から現金の増減まで | `cf` |
| 11 | 年間計画の進捗 | 年累計・通期予想・進捗率・着地見込み | `pl.ytd` `forecast` `pl.next-budget` |
| 12 | 翌月の計画 | 翌月の予算と予定 | `pl.next-budget`、文章 |
| 13 | 参考資料 | 12 か月のデータと KPI | `history` |

![ハイライト](../../../assets/screenshots/monthly-highlight.png)

![収支サマリー](../../../assets/screenshots/monthly-summary.png)

![剰余の増減要因](../../../assets/screenshots/monthly-bridge.png)

![月次推移](../../../assets/screenshots/monthly-trend.png)

![年間計画の進捗](../../../assets/screenshots/monthly-progress.png)

## 四半期（27 枚）

4 つの章に中扉を入れた構成です。

![中扉](../../../assets/screenshots/quarterly-divider.png)

| # | スライド | 元になるもの |
| --- | --- | --- |
| 1〜3 | 表紙、目次、ハイライト | `period`、`household`、`pl` `bs` |
| 4〜8 | **決算概要**：損益サマリー（前年・計画・当期）、剰余の増減分析、財政状態、キャッシュ・フロー | `pl` `bs` `cf` |
| 9〜13 | **収入の状況**：収入源別、継続契約の内訳、スポット開発の案件別、配当と投資残高 | 収入科目、`history.income-by`、見本固有の表 |
| 14〜17 | **支出の状況**：支出内訳、生活費の明細、税金・事業経費の明細 | 支出科目、`pl` |
| 18〜25 | **計画と見通し**：四半期推移、計画の進捗、外部要因、重点施策、リスク、積立、3 ヶ年計画と KPI | `history` `forecast` `saving`、文章 |
| 26〜27 | 参考資料：四半期データ、月次データ | `history` `monthly` |

![キャッシュ・フロー](../../../assets/screenshots/quarterly-cash-flow.png)

![収入源別](../../../assets/screenshots/quarterly-income.png)

継続契約の内訳（11 枚目）、スポット開発の案件別（12 枚目）、配当と投資残高（13 枚目）、税金・事業経費の明細（17 枚目）、外部要因・施策・リスク・3 ヶ年計画（21〜25 枚目）は、フリーランスの見本に固有の内容です。自分の科目と状況に合わせて作り替えるか、削除してください。

## 毎期書くもの

- スライドのタイトル（「論点：結論」の形。例「ハイライト：剰余19.6万円、受注残115万円を確保」）
- 箇条書き、読み方、見方、コメント欄
- 翌期の計画・施策・リスク

タイトルや箇条書きの数値は手書きです。表やグラフの数値と食い違わないように確かめてください。
