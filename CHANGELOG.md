# Changelog

このプロジェクトの利用者に影響する変更を記録します。形式は [Keep a Changelog](https://keepachangelog.com/ja/1.1.0/) にもとづき、版は [Semantic Versioning](https://semver.org/lang/ja/) に従います。1.0.0 より前は、MINOR の更新にも互換性のない変更が入ります。

## [Unreleased]

## [0.4.0] - 2027-01-02

### 追加

- 年度の書類に、家計規約の見本。有価証券報告書の根拠条文は第5条を指す
- 有価証券報告書の主要指標に、ROA、EBITDA と EBITDA マージン、フリー・キャッシュ・フロー、有利子負債、ネット有利子負債、D/E レシオ、ネット有利子負債／EBITDA
- 指標用の任意の `role`：`tax`、`interest`、`borrowing`
- 四半期の決算説明資料に、主な財務指標のスライド
- 借入のある見本 4 世帯に支払利息の科目、見本の過去の年に税金・支払利息・借入金の内訳

## [0.3.0] - 2027-01-02

### 追加

- 月次情報に、当年累計の列、純資産と現金及び預金等の月末残高、速報の印、貯蓄率の前年差
- 一過性と期ずれの収支（`one-offs`）を除いた巡航剰余
- 業績予想の修正に、主な修正項目と前提の表
- 支出の増減を回数と単価に分けるスライド
- 資金配分の当初計画・最新計画・実績のスライド
- 有価証券報告書の主要指標に、1 人当たり純資産と純資産成長率

### 変更

- **互換性なし**：数値の持ち方を、期間ごとの `data.yaml` から `periods/records.yaml`（月の実績）と `periods/plans.yaml`（年の予算と計画）に変えました
- 前月比、累計、前年同期、推移を、月の記録から自動で計算します
- 見本 5 世帯の数値の一部。月次・四半期・年度の食い違いを解消しました

## [0.2.0] - 2027-01-01

### 追加

- Claude Cowork で使うための準備（`bootstrap.sh`）と手順（試験的）

## [0.1.0] - 2027-01-01

### 追加

- 最初の版

[Unreleased]: https://github.com/kiwamizamurai/kakei-kessan/compare/v0.4.0...HEAD
[0.4.0]: https://github.com/kiwamizamurai/kakei-kessan/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/kiwamizamurai/kakei-kessan/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/kiwamizamurai/kakei-kessan/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/kiwamizamurai/kakei-kessan/releases/tag/v0.1.0
