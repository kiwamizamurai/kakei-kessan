# コントリビューションガイド

Issue と Pull Request を歓迎します。対象はスキル（`skills/kakei-kessan/`：指示、スクリプト、ひな形、見本、共通部品）、サイト（`docs/`）、ドキュメントです。

## 開発環境

```sh
mise install
mise run fonts
mise run build                   # disclosures/ に見本をビルド
cd docs && npm install && npm run dev   # サイト
```

フォント（Noto Sans/Serif CJK JP）は、macOS なら `brew install --cask font-noto-sans-cjk-jp font-noto-serif-cjk-jp`、Linux なら `fonts-noto-cjk` で入ります。

## Pull Request の前に

- `mise run check` が警告なしで通ること（CI では確かめないので手元で実行します）。
- 共通部品やひな形を変えた場合は、変更前後の PDF を見比べ、意図しない差分がないことを確かめてください。`mise run preview` の PNG を PR に貼ってもらえると助かります。
- 科目に依存する変更は、会社員の例（`mise run build`）でも崩れないことを確かめてください。
- 設計の方針は [`.claude/rules/architecture.md`](.claude/rules/architecture.md) にあります。書類に科目名や科目キーを直書きせず、科目の木か役割（`role`）で参照してください。
- 表記（`△`、全角 `％`、`―` など）は [表記の表](skills/kakei-kessan/references/writing.md) に合わせてください。
- コードにはコメントを書かないでください。説明が必要なら README、サイト、`.claude/rules/` に書きます。
- 外部の Typst パッケージは使わない方針です。

## 守ってほしいこと

- ひな形と見本には架空の数値と伏せ字（`○○`、`△△`）だけを使い、実在の個人・企業の情報を入れないでください。
- 自分の決算のデータを PR に含めないでください。

## スキルを直す場合

指示やスクリプトの決まりと、試す依頼文は [`.claude/rules/skill.md`](.claude/rules/skill.md) にあります。

## リリース

`skills/kakei-kessan/SKILL.md` の `metadata.version` を上げるときは、[CHANGELOG.md](CHANGELOG.md) の `Unreleased` の内容を新しい版の節に移します。main に取り込んだら、Cowork 用の ZIP を添付して Release を作ります。ZIP がないと、サイトのダウンロードリンクが切れます。

```sh
(cd skills && zip -qr /tmp/kakei-kessan.zip kakei-kessan -x '*.DS_Store')
gh release create v<版> /tmp/kakei-kessan.zip --target main --generate-notes
```
