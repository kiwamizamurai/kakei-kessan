# kakei-kessan

家計を、上場企業の開示書類（決算短信・有価証券報告書・決算説明資料）の様式で書く Typst テンプレート集。利用者が自分用にコピーし、月次・四半期・年度ごとに決算を作り続ける前提。概要・企業版との対応表・参考文献は @README.md を参照。

## 構成

- `templates/`：書類の空のひな形（`monthly/` `quarterly/` `annual/` の `.typ` だけ。表・グラフはデータ駆動、文章は `〔…〕` のプレースホルダ）
- `examples/`：世帯の見本（`freelance/` 個人事業主・`employee/` 会社員の共働き・`single/` 会社員の単身・`single-income/` 会社員の片働き・子あり・`student/` 学生の一人暮らし。各 `profile.yaml`・種類ごとの `data.yaml`・専用の書類（`.typ`。文章は世帯ごとに書き下ろし））
- `lib/`：共通部品（theme・format・period・ledger・report・chart・slides）
- `periods/`：利用者の決算（git 管理外）
- `disclosures/`：出力 PDF・PNG（git 管理外）
- `docs/`：GitHub Pages のサイト（Astro + Starlight）

profile と data は YAML（`profile.yaml`、`data.yaml`）、書類は Typst。

設計は `.claude/rules/architecture.md`、期間 ID・ファイル名・出力先は `.claude/rules/periods-and-outputs.md`。

## コマンド

```sh
mise run new <期間ID>                       # 期間フォルダを作る（例 2026-12、2026-Q4、2026-FY）
mise run build [期間ID…|sample|examples]    # disclosures/ に PDF
mise run watch <期間ID> <書類名>            # 保存ごとに再ビルド
mise run preview <期間ID|sample> [書類名]   # PNG（レイアウト確認用）
mise run check                              # 見本・例・全期間を警告もエラー扱いで（CI と同じ）
cd docs && npm run dev                      # サイトの開発サーバー
```

## 作業の進め方

- 明細を集めて data.yaml を埋める依頼は `/collect-statements`、決算を作る依頼は `/kessan-close`、数値の確認は `/figure-check` の手順で進める。
- 利用者への確認は AskUserQuestion で行う。銀行やカードのサイトでは、ログインを利用者に任せ、読むだけにする。
- 利用者の決算は `periods/` で作る。`templates/` と `lib/` を変えるのは、ひな形そのものを改善するときだけ。
- 書類に科目名や科目キーを直書きしない。科目の木の走査か役割（`role`）で参照する。
- lib や templates を変えたら、`mise run check` に加えて、変更前後の PDF の本文テキストと画像を比べ、意図しない差分がないことを確かめる。
- 見た目を変えたら PNG を Read で開いて確認する。ビルドが通っただけで「直った」と報告しない。
- 様式の根拠を調べるときは README の参考文献（一次情報）を優先する。

## やらないこと

- コードにコメントを書かない（`.typ`、スクリプト、`mise.toml`、CI の YAML、サイトの設定すべて）。説明はドキュメントに書く。
- 一回きりの作業用スクリプトをリポジトリに置かない（scratchpad で実行する）。
- `periods/` と `disclosures/` の中身を commit・push・外部送信しない。
- 実在の個人・企業の名前や数値を `templates/` `examples/` に入れない（伏せ字は `○○` `△△`）。
- 外部の Typst パッケージを足さない。
- 書類の様式を「法定様式どおり」と説明しない。あくまでパロディ。
