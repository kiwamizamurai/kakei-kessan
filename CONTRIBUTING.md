# コントリビューションガイド

Issue と Pull Request を歓迎します。対象はひな形（`templates/`）、例（`examples/`）、部品（`lib/`）、スクリプト、サイト（`docs/`）、ドキュメントです。

## 開発環境

```sh
mise install
mise run fonts
mise run build sample examples   # disclosures/ に見本と例をビルド
cd docs && npm install && npm run dev   # サイト
```

フォントの入れ方は README の「環境を用意する」を見てください。

## Pull Request の前に

- `mise run check` が警告なしで通ること（CI と同じ確認です）。
- `lib/` や `templates/` を変えた場合は、変更前後の PDF を見比べ、意図しない差分がないことを確かめてください。`mise run preview sample` の PNG を PR に貼ってもらえると助かります。
- 科目に依存する変更は、会社員の例（`mise run build examples`）でも崩れないことを確かめてください。
- 設計の方針は [`.claude/rules/architecture.md`](.claude/rules/architecture.md) にあります。書類に科目名や科目キーを直書きせず、科目の木か役割（`role`）で参照してください。
- 表記（`△`、全角 `％`、`―` など）は [`.claude/rules/number-format.md`](.claude/rules/number-format.md) に合わせてください。
- コードにはコメントを書かないでください。説明が必要なら README、サイト、`.claude/rules/` に書きます。
- 外部の Typst パッケージは使わない方針です。

## 守ってほしいこと

- `templates/` と `examples/` には架空の数値と伏せ字（`○○`、`△△`）だけを使い、実在の個人・企業の情報を入れないでください。
- 自分の決算（`periods/`、`disclosures/`）を PR に含めないでください。

## Claude Code を使う場合

`CLAUDE.md`、`.claude/rules/`、`.claude/skills/` を置いています。Claude Code で開くとルールが自動で読み込まれます。
