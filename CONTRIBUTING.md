# コントリビューションガイド

Issue と Pull Request を歓迎します。対象はスキル（`skills/kakei-kessan/`：指示、スクリプト、ひな形、見本、共通部品）、サイト（`docs/`）、ドキュメントです。

## 開発環境

```sh
mise install
mise run fonts
mise run build                   # disclosures/ に見本をビルド
cd docs && npm install && npm run dev   # サイト
```

フォントの入れ方は README の「環境を用意する」を見てください。

## Pull Request の前に

- `mise run check` が警告なしで通ること（CI と同じ確認です）。
- 共通部品やひな形を変えた場合は、変更前後の PDF を見比べ、意図しない差分がないことを確かめてください。`mise run preview` の PNG を PR に貼ってもらえると助かります。
- 科目に依存する変更は、会社員の例（`mise run build`）でも崩れないことを確かめてください。
- 設計の方針は [`.claude/rules/architecture.md`](.claude/rules/architecture.md) にあります。書類に科目名や科目キーを直書きせず、科目の木か役割（`role`）で参照してください。
- 表記（`△`、全角 `％`、`―` など）は [`number-format` の表](skills/kakei-kessan/references/writing.md) に合わせてください。
- コードにはコメントを書かないでください。説明が必要なら README、サイト、`.claude/rules/` に書きます。
- 外部の Typst パッケージは使わない方針です。

## 守ってほしいこと

- ひな形と見本には架空の数値と伏せ字（`○○`、`△△`）だけを使い、実在の個人・企業の情報を入れないでください。
- 自分の決算のデータを PR に含めないでください。

## スキルを直す場合

指示を変えたら `evals/` の依頼文で、迷わず進めるかを確かめてください。

## リリース

`skills/kakei-kessan/SKILL.md` の `metadata.version` を上げて main に取り込み、`gh skill publish --tag v<版>` を実行します。
