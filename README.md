<p align="center">
  <img src="docs/src/assets/brand/logo-light.svg#gh-light-mode-only" alt="kakei-kessan" width="330">
  <img src="docs/src/assets/brand/logo-dark.svg#gh-dark-mode-only" alt="kakei-kessan" width="330">
</p>

<p align="center">
  <a href="https://github.com/kiwamizamurai/kakei-kessan/actions/workflows/build.yml"><img src="https://github.com/kiwamizamurai/kakei-kessan/actions/workflows/build.yml/badge.svg" alt="build"></a>
  <a href="https://kiwamizamurai.github.io/kakei-kessan/getting-started/"><img src="https://img.shields.io/badge/Claude_Desktop-%E3%81%A7%E5%A7%8B%E3%82%81%E3%82%8B-D97757?logo=claude&logoColor=white" alt="Claude Desktop で始める"></a>
  <a href="https://kiwamizamurai.github.io/kakei-kessan/getting-started/"><img src="https://img.shields.io/badge/Claude_Code-%E3%81%A7%E5%A7%8B%E3%82%81%E3%82%8B-37352F?logo=claude&logoColor=white" alt="Claude Code で始める"></a>
  <a href="https://kiwamizamurai.github.io/kakei-kessan/getting-started/"><img src="https://img.shields.io/badge/Claude_Cowork-%E8%A9%A6%E9%A8%93%E7%9A%84-8A8984?logo=claude&logoColor=white" alt="Claude Cowork で始める（試験的）"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-37352F" alt="License: MIT"></a>
  <a href="https://typst.app/"><img src="https://img.shields.io/badge/typst-0.15-239DAD" alt="Typst 0.15"></a>
</p>

<p align="center">
  <a href="https://kiwamizamurai.github.io/kakei-kessan/"><img src="docs/src/assets/screenshots/demo.gif" alt="AI に頼むと、明細を読み取って家計の決算書類ができる 15 秒のデモ" width="720"></a>
  <br>
  <a href="https://kiwamizamurai.github.io/kakei-kessan/demo/kakei-kessan.mp4">使い方の紹介動画（94 秒）</a>
</p>

家計を上場企業の開示書類の様式で書く Typst テンプレート集です。決算短信、有価証券報告書、決算説明資料に加えて、月次情報や業績予想の修正などのお知らせの体裁をまねて、世帯の収支・資産・キャッシュ・フローを「決算」としてまとめます。

家族のお金の話を、楽しく、会計の考え方にもとづいてできるのが狙いです。収支は損益計算書、財産は貸借対照表、旅行やプレゼントは株主還元の考え方で整理するので、使ううちに会計やファイナンスの言葉が身につきます。

AI エージェントに話しかけて、毎月・四半期・年度ごとに自宅で決算を締める使い方を想定しています。フリーランスでも会社員でも、自分の収入・支出の科目を一度定義すれば、あとは毎期の金額を入れるだけで、財務諸表・前年比・予算比・増減要因・グラフまで自動で組み上がります。

## はじめかた

[はじめかたのページ](https://kiwamizamurai.github.io/kakei-kessan/getting-started/)のボタンを押すと、指示文が入った状態で Claude Desktop か Claude Code が開きます。手で渡す場合は、AI エージェントに次の 1 行を渡します。

```
https://github.com/kiwamizamurai/kakei-kessan の kakei-kessan スキルをインストールして、家計の決算を始めて
```

あとは質問に答えるだけのウィザードで、最初の PDF まで進みます。コマンドを打ったり、ファイルを編集したりする必要はありません。

1. 環境の確認（Typst とフォント。足りなければ入れ方を案内します）
2. 近い世帯型と作業フォルダを選ぶ
3. 収入・支出・資産の科目を合わせる
4. 最初の月の金額を入れる（サイトから収集、CSV、口頭のどれでも）
5. 文章を書いて PDF を出す

最初にできるのは簡易版（決算短信と説明資料のスライド）です。翌月からは「11月の決算をやって」と頼むと、前月比と推移が増えます。下の出力の例にある通常版は、データがたまってから頼めます。

Claude Cowork で使う場合は、[kakei-kessan.zip](https://github.com/kiwamizamurai/kakei-kessan/releases/latest/download/kakei-kessan.zip) を claude.ai/plugins にアップロードします（試験的。[手順](https://kiwamizamurai.github.io/kakei-kessan/getting-started/)）。

自分でインストールする場合（`gh skill` は GitHub CLI のプレビュー機能です）：

```sh
gh skill install kiwamizamurai/kakei-kessan kakei-kessan --agent claude-code --scope user
```

決算のデータは手元の作業フォルダ（既定は `~/kakei/`）に置かれます。このリポジトリを clone する必要はありません。

**ドキュメント：https://kiwamizamurai.github.io/kakei-kessan/**

## 出力の例

| 月次決算短信 | 月次決算説明資料 | 有価証券報告書 |
| --- | --- | --- |
| ![月次決算短信](docs/src/assets/screenshots/monthly-earnings-report.png) | ![ハイライト](docs/src/assets/screenshots/monthly-highlight.png)<br>![月次推移](docs/src/assets/screenshots/monthly-trend.png) | ![有価証券報告書](docs/src/assets/screenshots/securities-report.png) |

| 四半期決算説明資料 | 財務諸表（月次短信の添付資料） | 会社員世帯の例 |
| --- | --- | --- |
| ![表紙](docs/src/assets/screenshots/quarterly-cover.png)<br>![剰余の増減分析](docs/src/assets/screenshots/quarterly-bridge.png) | ![財務諸表](docs/src/assets/screenshots/monthly-statements.png) | ![収入の内訳](docs/src/assets/screenshots/employee-income.png) |

| 月次情報 | 業績予想の修正 | 質疑応答要旨・固定資産の取得 |
| --- | --- | --- |
| ![月次情報](docs/src/assets/screenshots/monthly-report.png) | ![通期業績予想の修正に関するお知らせ](docs/src/assets/screenshots/forecast-revision.png) | ![質疑応答要旨](docs/src/assets/screenshots/qa-summary.png)<br>![固定資産の取得に関するお知らせ](docs/src/assets/screenshots/acquisition-notice.png) |

| 資金配分 | 家族還元の状況 | 貯蓄率の逆ツリー |
| --- | --- | --- |
| ![キャッシュ・アロケーション](docs/src/assets/screenshots/quarterly-allocation.png) | ![家族還元の状況](docs/src/assets/screenshots/quarterly-return.png) | ![貯蓄率の逆ツリー](docs/src/assets/screenshots/quarterly-ratio-tree.png) |

画像の数値はすべて架空です。

## 特徴

- **家族還元**：株主還元にあたるものを、外食とこづかい（普通配当）、プレゼント（記念配当）、旅行と帰省（特別配当）に分け、還元性向と実施条件を決算ごとに判定します。ふるさと納税の返礼品は株主優待にあたる「家族優待」として載せます。
- **分析のページ**：増減要因の滝グラフ、回数と単価の分解、資金配分の図と計画の進捗、固定費の内訳、貯蓄率の逆ツリー、予想の前提と感応度を、記録した数値から作ります。
- **財務指標と規約**：有価証券報告書と四半期の説明資料に、EBITDA、フリー・キャッシュ・フロー、ROA、有利子負債の指標が出ます。年度の書類には、金融商品取引法の条文の組み立てをまねた家計規約の見本が付きます。
- **随時の開示**：通期の見通しを変えたとき、大きな買い物を決めたときのお知らせと、決算の質疑応答要旨を出せます。

## 収録している書類

| 書類 | ファイル | 判型 | 作る期間 | 下敷きにした様式 |
| --- | --- | --- | --- | --- |
| 月次決算短信 | `monthly/earnings-report.typ` | A4 縦 | 毎月 | 公式の様式はなし。四半期決算短信を月次に置き換えたもの |
| 月次決算説明資料 | `monthly/presentation.typ` | 16:9 | 毎月 | 公式の様式はなし（一般的な IR 資料の構成） |
| 月次情報 | `monthly/monthly-report.typ` | A4 横 | 毎月 | 小売・外食の月次情報 |
| 四半期決算短信 | `quarterly/earnings-report.typ` | A4 縦 | 四半期 | 東証「四半期第2号参考様式【日本基準】（非連結）」 |
| 四半期決算説明資料 | `quarterly/presentation.typ` | 16:9 | 四半期 | 公式の様式はなし（一般的な IR 資料の構成） |
| 通期業績予想の修正に関するお知らせ | `quarterly/forecast-revision.typ` | A4 縦 | 修正があった四半期 | 業績予想の修正の適時開示 |
| 質疑応答要旨 | `quarterly/qa-summary.typ` | A4 縦 | 四半期 | 決算説明会の質疑応答要旨 |
| 固定資産の取得に関するお知らせ | `quarterly/acquisition-notice.typ` | A4 縦 | 取得を決めたとき | 固定資産の取得の適時開示 |
| 有価証券報告書 | `annual/securities-report.typ` | A4 縦 | 年度 | 開示府令「第三号様式」、財務諸表等規則 |
| 家計規約 | `annual/household-rules.typ` | A4 縦 | 年度 | 金融商品取引法の開示に関する条文の組み立て |

ファイル名は公式の英訳に合わせています（決算短信は JPX の「Earnings Report」、有価証券報告書は開示府令英訳の「Annual Securities Report」）。様式の出典は[参考文献](#参考文献)にあります。

## しくみ

1 つの決算は、役割の違うファイルに分かれています。

| ファイル | 中身 | 書き換える頻度 |
| --- | --- | --- |
| `profile.yaml` | 世帯の情報と、勘定科目の木（収入・支出・資産・負債・純資産・キャッシュ・フロー） | 最初に 1 回 |
| `records.yaml` | 月ごとの金額（科目ごと） | 毎月 |
| `plans.yaml` | 予算、見通し、積立と還元の計画 | 年初と改定時 |
| `earnings-report.typ` など | 書類の文章とレイアウト | 毎期（状況説明の文章） |

書類は特定の科目を知らず、`profile.yaml` の科目の木をたどって表とグラフを組み立てます。合計・比率・増減率はすべて計算で出すので、表の中や書類どうしで数値が食い違いません。見本は 5 世帯（個人事業主、会社員の共働き、会社員の単身、会社員の片働き・子あり、学生の一人暮らし。`skills/kakei-kessan/assets/examples/`）で、各見本は世帯ごとに書き下ろした専用の書類（`.typ`）を持ちます。収入が支出を下回り純資産が負になる学生世帯のように、黒字でない家計も様式のまま表現できます。新しい期間は、表・グラフはそのままに文章を空欄（`〔…〕`）にしたひな形から始まり、文章は AI が理由を聞きながら書きます。

## 企業版と家計版の対応表

企業の開示書類の項目を、家計では何に置き換えたかの一覧です。「―」は家計に相当するものがなく、テンプレートから外した項目です。

### 主体・手続

| 企業版 | 家計版 | 備考 |
| --- | --- | --- |
| 提出会社 | 世帯（○○家計） | |
| 証券コード | コード番号（`K0001`） | |
| 代表取締役 | 世帯主 | |
| IR 担当・問合せ先責任者 | 世帯主（兼務） | |
| 本店所在地 | 本拠の所在の場所 | |
| 縦覧に供する場所 | 自宅書斎 | |
| 株主総会・取締役会 | 世帯会議 | 提出先・意思決定の場 |
| 金融商品取引法 第24条 | 家計規約第5条 | 年度の書類に規約の見本（`household-rules.typ`）がある |
| 事業年度 | 暦年（1 月〜12 月） | |
| 有価証券報告書提出予定日 | 年次報告書提出予定日 | |
| 監査法人の監査・四半期レビュー | ― | 「第三者によるレビューの対象外」と明記 |
| 連結財務諸表 | ― | 世帯単体のみ |

### 損益

| 企業版 | 家計版 | 備考 |
| --- | --- | --- |
| 売上高 | 収入 | 事業収入＋受取配当・利子等 |
| 売上原価・販売費及び一般管理費 | 支出 | 生活費、家族還元、税金・社会保険料、事業経費 |
| 営業利益・経常利益 | ― | 段階利益は分けず、剰余 1 本 |
| 法人税等 | 税金・社会保険料 | 支出の一区分として扱う |
| 当期純利益 | 剰余（収入 − 支出） | |
| 一過性の損益を除いた利益（巡航利益など） | 巡航剰余 | 賞与や年払いのような一過性・期ずれの収支を除く |
| 包括利益 | 包括収支 | 剰余＋評価差額（投資有価証券・車両などの固定資産） |
| 売上高当期純利益率 | 貯蓄率（剰余 ÷ 収入） | 家計の主指標 |
| セグメント | 収入の末端科目 | profile で定義（サンプルは継続契約／スポット開発／配当・利子等） |
| 業績予想 | 年間見通し | |
| 中期経営計画 | 3ヶ年計画 | |

### 財政状態・キャッシュ・フロー

| 企業版 | 家計版 | 備考 |
| --- | --- | --- |
| 資本金 | 家計元本 | 元手として区分した金額 |
| 利益剰余金 | 繰越剰余金 | 剰余の蓄積 |
| その他有価証券評価差額金 | 評価差額等 | |
| 自己資本比率 | 純資産比率 | |
| 株主資本等変動計算書 | 純資産変動計算書 | |
| 包括利益計算書 | 包括収支計算書 | |
| 有形固定資産 | 車両・住宅（見積時価） | 時価の変動は固定資産評価差額。家電・家具・機材は取得時に費用処理 |
| 営業活動によるキャッシュ・フロー | 生活活動によるキャッシュ・フロー | |
| 資金配分の計画と進捗 | 資金配分の計画と進捗 | 積立・家族還元・返済などの当初計画、最新計画、実績 |

### 株式・配当

株式を発行していないので、1 株当たりの指標と株価に関わる項目はほとんどありません。

| 企業版 | 家計版 | 備考 |
| --- | --- | --- |
| 1 株当たり当期純利益（EPS） | 1 ヶ月当たり平均剰余 | 株数の代わりに月数で割る |
| 潜在株式調整後 EPS | ― | |
| 1 株当たり純資産（BPS） | 1 人当たり純資産 | 株数の代わりに世帯員数で割る |
| 自己資本利益率（ROE） | 純資産成長率 | 剰余 ÷ 前期末の純資産。前期末の純資産がゼロ以下なら「―」 |
| 総資産経常利益率（ROA） | 総資産剰余率 | 剰余 ÷ 総資産 |
| EBIT・EBITDA | EBITDA（税引・利払前剰余） | 剰余＋税金・社会保険料＋支払利息。減価償却がないので両者は同じ |
| フリー・キャッシュ・フロー | フリー・キャッシュ・フロー | 生活活動と投資活動の CF の合計 |
| 有利子負債・D/E レシオ・ネットデット／EBITDA | 同じ | 住宅ローン、自動車ローン、奨学金など |
| 株価・時価総額・PER・PBR | ― | |
| 発行済株式数 | 世帯の基礎数値 | 世帯員数、利用口座数、1 ヶ月当たり平均収入 |
| 配当 | 家族還元 | 外食・贈り物・旅行。支出のうち `family-return` の区分 |
| 普通配当・記念配当・特別配当 | 外食とこづかい・プレゼント・旅行と帰省 | |
| 配当の状況 | 家族還元の状況 | 四半期ごとの還元額と年間予想 |
| 配当支払開始予定日 | 特別配当支払開始予定日 | 次の旅行などの予定日 |
| 配当政策 | 家族還元政策 | 還元性向の下限と、特別配当の実施条件（流動性） |
| 株主優待 | 家族優待（ふるさと納税の返礼品） | 現金ではないため、収入・還元額・還元性向には含めない |
| 配当性向 | 還元性向 | 家族還元 ÷（剰余＋家族還元） |
| 純資産配当率（DOE） | 純資産配当率（DOE） | 家族還元 ÷ 純資産。純資産が負なら「―」 |
| 累進配当 | 累進配当 | 還元額を前年より下げない方針 |
| 内部留保 | 内部留保（積立） | 還元後の剰余。積立で運用する |
| 大株主の状況・自己株式 | ― | |

### 有価証券報告書の章立て

| 第三号様式 | 家計版 |
| --- | --- |
| 第一部【企業情報】 | 第一部【家計情報】 |
| 第1【企業の概況】 | 第1【家計の概況】 |
| 　4【関係会社の状況】 | 　4【関係先の状況】（主要取引先・金融機関・証券会社） |
| 　5【従業員の状況】 | 　5【世帯員の状況】 |
| 第4【提出会社の状況】 | 第4【世帯の状況】 |
| 　1【株式等の状況】 | 　1【家計元本の状況】 |
| 　3【配当政策】 | 　2【家族還元政策】（内部留保を含む） |
| 　4【コーポレート・ガバナンスの状況等】 | 　3【ガバナンスの状況等】（単一意思決定者の限界を記載） |
| 　役員の状況・監査の状況 | ― |
| 第6【提出会社の株式事務の概要】 | 第6【世帯の事務の概要】（決算スケジュール） |
| 第7【提出会社の参考情報】 | 第7【世帯の参考情報】（親会社等の情報 → 親族等の情報） |
| 第二部【提出会社の保証会社等の情報】 | 第二部【保証等の情報】（該当なし） |
| 監査報告書 | ― |

## できること

| 頼み方の例 | すること |
| --- | --- |
| 家計の決算を始めたい | 初期設定ウィザード |
| 今月の明細を集めて | 銀行・カード・証券のサイトから読み取り（Claude in Chrome。ログインは自分で） |
| 11月の決算をやって | 金額を聞き、増減の理由を聞いて文章を書き、PDF を出す |
| 数字合ってるか見て | データと文章の検算 |
| 大きな買い物を決めた | 固定資産の取得に関するお知らせ |

スキル本体は [`skills/kakei-kessan/`](skills/kakei-kessan/) にあります。版は [Releases](https://github.com/kiwamizamurai/kakei-kessan/releases) で管理します。

## 参考文献

様式の一次情報です。

**有価証券報告書**

- [金融商品取引法（昭和23年法律第25号）](https://laws.e-gov.go.jp/law/323AC0000000025)：第24条（有価証券報告書の提出）。家計規約の見本は、ほかに第1条、第24条の2、第24条の4の2、第24条の4の4、第24条の5、第25条、第193条の2の組み立てを参考にしています。e-Gov 法令検索
- [企業内容等の開示に関する内閣府令（昭和48年大蔵省令第5号）](https://laws.e-gov.go.jp/law/348M50000040005)：第15条（有価証券報告書の記載内容等）と第三号様式。e-Gov 法令検索
- [財務諸表等の用語、様式及び作成方法に関する規則（昭和38年大蔵省令第59号）](https://laws.e-gov.go.jp/law/338M50000040059)：貸借対照表・損益計算書・キャッシュ・フロー計算書の様式。e-Gov 法令検索
- [金融庁「企業情報の開示に関する情報（記述情報の充実）」](https://www.fsa.go.jp/policy/kaiji/kaiji.html)：「記述情報の開示に関する原則」。経営方針、事業等のリスク、経営者による分析（MD&A）の書き方の参考

**決算短信**

- [日本取引所グループ「決算短信作成要領・四半期決算短信作成要領」](https://www.jpx.co.jp/equities/listed-co/format/summary/)：決算短信・四半期決算短信作成要領等（2026年7月版）と、サマリー情報の参考様式（通期第2号・四半期第2号【日本基準】（非連結）など）

**決算説明資料・月次決算短信**

法令や取引所規則で決まった様式はありません。上場企業が公開している一般的な決算説明資料の構成（ハイライト、損益サマリー、増減要因、セグメント別、見通し、参考資料）をまねています。

## 注意

このリポジトリは書類の体裁をまねたパロディです。実在の法令・制度に基づく開示書類ではなく、会計や税務の助言でもありません。

## コントリビューション

[CONTRIBUTING.md](CONTRIBUTING.md) を見てください。

## ライセンス

[MIT License](LICENSE)
