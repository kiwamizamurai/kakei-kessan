# kakei-kessan

家計を、上場企業の開示書類（決算短信・有価証券報告書・決算説明資料）の様式で書く Typst テンプレートと、それを配布する Agent Skill。利用者は AI エージェントにスキルを入れて話しかける。このリポジトリは開発用。概要・企業版との対応表・参考文献は @README.md を参照。

## 構成

- `skills/kakei-kessan/`：配布するスキル。`SKILL.md`、`references/`、`scripts/`、`assets/`
- `skills/kakei-kessan/assets/lib/`：共通部品（theme・format・period・ledger・report・returns・disclosure・chart・slides・starter・skeleton・check）
- `skills/kakei-kessan/assets/templates/`：書類の空のひな形（文章は `〔…〕`）
- `skills/kakei-kessan/assets/examples/`：世帯の見本（架空）。`assets/` が Typst のルート
- `docs/`：GitHub Pages のサイト（Astro + Starlight）

設計と書き方は `.claude/rules/`（該当するファイルを触ると読み込まれる）。

## コマンド

```sh
mise run build              # 見本を disclosures/examples/ に PDF
mise run preview [書類名]   # PNG（レイアウト確認用）
mise run check              # 見本を警告もエラー扱いで（CI と同じ）
cd docs && npm run dev      # サイトの開発サーバー
```

## 作業の進め方

- 書類に科目名や科目キーを直書きしない。科目の木の走査か役割（`role`）で参照する。
- lib や templates を変えたら、`mise run check` に加えて、変更前後の PDF の本文テキストと画像を比べ、意図しない差分がないことを確かめる。過去データのない初月（`init.sh` → `new.sh` → `build.sh`）も確かめる。
- data や profile のキー、lib の関数を互換性なく変えるときは、版の MAJOR を上げ、`references/upgrade.md` に移行手順を書く。
- 見た目を変えたら PNG を Read で開いて確認する。
- 様式の根拠を調べるときは README の参考文献（一次情報）を優先する。

## やらないこと

- コードにコメントを書かない（`.typ`、スクリプト、`mise.toml`、CI の YAML、サイトの設定すべて）。
- 一回きりの作業用スクリプトをリポジトリに置かない（scratchpad で実行する）。
- 利用者の決算データをリポジトリに置かない。
- 実在の個人・企業の名前や数値をひな形・見本に入れない（伏せ字は `○○` `△△`）。
- 外部の Typst パッケージを足さない。
- 書類の様式を「法定様式どおり」と説明しない。あくまでパロディ。
