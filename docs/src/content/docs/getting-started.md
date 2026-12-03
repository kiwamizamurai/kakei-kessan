---
title: はじめかた
description: 自分用のリポジトリを作り、最初の決算を出すまで
---

## 1. 非公開リポジトリを作る

**GitHub の fork は公開されます。** 「Use this template」か clone で非公開リポジトリを作ってください。自分の決算（`periods/`）と出力（`disclosures/`）は `.gitignore` で除外しています。

## 2. 環境を用意する

```sh
brew install --cask font-noto-serif-cjk-jp font-noto-sans-cjk-jp   # macOS
sudo apt-get install fonts-noto-cjk                                   # Ubuntu / Debian

mise install
mise run build sample   # 見本を disclosures/sample/ にビルド
```

## 3. 最初の決算

```sh
mise run new 2026-11      # periods/2026-11/ に書類（.typ）ができる
```

最初の 1 回だけ、見本をもとに自分の `profile.yaml` と最初の `data.yaml` を用意します。

```sh
cp examples/freelance/profile.yaml periods/profile.yaml            # 世帯情報と勘定科目
cp examples/freelance/monthly/data.yaml periods/2026-11/data.yaml  # その月の金額
```

1. `periods/profile.yaml` に自分の科目を書く（[profile.yaml](../guide/profile/)）
2. `periods/2026-11/data.yaml` に金額を書く（[data.yaml](../guide/data/)）
3. 書類の文章を書き換える
4. `mise run build 2026-11` で `disclosures/2026-11/` に PDF ができる

翌月からは `mise run new 2026-12` が前月の `data.yaml` と書類を複製します（`periods/profile.yaml` は全期間で共有）。Claude Code を使うと、2 と 3 を任せられます（[AI で決算する](../guide/ai/)）。

## コマンド

| コマンド | 内容 |
| --- | --- |
| `mise run new <期間ID>` | 期間フォルダを作る（`2026-11`、`2026-Q3`、`2026-FY`） |
| `mise run build [期間ID…]` | PDF を出力。引数なしで全期間、`sample` で見本 |
| `mise run watch <期間ID> <書類名>` | 保存のたびに再ビルド |
| `mise run preview <期間ID>` | PNG を出力 |
| `mise run check` | 警告もエラー扱いでビルド（CI と同じ） |
