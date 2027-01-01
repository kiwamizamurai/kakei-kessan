# 本体の更新

スキルを新しくする（利用者に確認してから）：

```sh
gh skill update kakei-kessan
```

次に作業フォルダの `lib/` を更新する：

```sh
bash <skill>/scripts/upgrade.sh
```

全期間をビルドし直し、失敗すれば元の `lib/` に戻る。`periods/` の data と書類は書き換えない。

## 版ごとの移行

版は `MAJOR.MINOR.PATCH`。MAJOR は data・profile のキーや lib の関数に互換性のない変更があり、ここに移行手順を書く。

| 版 | 移行 |
| --- | --- |
| 0.1.0 | 最初の版 |
| 0.2.0 | 移行は不要（Claude Cowork 用の準備を追加） |
