---
title: 勘定科目
description: 世帯情報と勘定科目を定義する profile.yaml
sidebar:
  order: 3
---

`profile.yaml` は全期間で共有する世帯の定義です。初期設定で AI が質問しながら作ります。あとから「科目を足して」と頼んで変えられます。

## household

世帯名・コード番号・代表者・所在地など、表紙とヘッダーに入る情報です。見本の項目をそのまま書き換えてください。

## accounts

`income`、`expense`、`assets`、`liabilities`、`equity`、`cash-flow` の 6 本の木です。並び順がそのまま表の順になります。

```yaml
accounts:
  income:
    - key: "salary"
      label: "給与収入"
      role: "stable-income"
      children:
        - key: "salary-1"
          label: "世帯主 給与"
        - key: "salary-2"
          label: "配偶者 給与"
  equity:
    - key: "revaluation"
      label: "固定資産評価差額"
      oci: "固定資産評価差額"
```

| 項目 | 意味 |
| --- | --- |
| `key` | `records.yaml` で使うキー（英小文字とハイフン、重複不可） |
| `label` | 表に出る名前 |
| `short` | 凡例などの短い名前（省略可） |
| `role` | 書類が意味で参照する科目の目印（下の表） |
| `oci` | 純資産のうち、その他の包括収支を受ける科目。包括収支計算書での表示名 |
| `children` | 内訳。上位の科目の金額は子の合計になる |

次の 6 つの `role` を、それぞれ 1 つの科目に付けてください。

| role | 科目 |
| --- | --- |
| `cash` | 現金及び預金等 |
| `investments` | 投資有価証券 |
| `retained-earnings` | 繰越剰余金 |
| `valuation` | 評価差額等 |
| `living-cost` | 生活費 |
| `stable-income` | 安定収入 |

### 指標用の role（任意）

| role | 科目 | 出る指標 |
| --- | --- | --- |
| `tax` | 税金・社会保険料 | EBITDA、EBITDA マージン |
| `interest` | 支払利息 | EBITDA に足し戻す |
| `borrowing` | 借入金（複数可） | 有利子負債、ネット有利子負債、D/E レシオ |

### 家族還元（任意）

外食・贈り物・旅行を「株主還元」として扱う場合は、支出に `role: "family-return"` の区分を作り、内訳を子にします。この役割がなければ、書類に家族還元の節は出ません。

```yaml
return-policy:
  payout-floor: 0.3
  liquidity-floor: 6
accounts:
  expense:
    - key: "family-return"
      label: "家族還元"
      role: "family-return"
      children:
        - key: "return-ordinary"
          label: "普通配当（外食・こづかい）"
          short: "普通配当"
        - key: "return-memorial"
          label: "記念配当（プレゼント）"
          short: "記念配当"
        - key: "return-special"
          label: "特別配当（旅行・帰省）"
          short: "特別配当"
```

`return-policy` は、還元性向の下限（`payout-floor`、0.3 は 30％）と、特別配当を実施する流動性の下限（`liquidity-floor`、生活費の月数）です。単身なら呼び名を「自己還元」にするなど、`label` は自由に変えられます。生活費とは別の区分にするので、流動性の分母に旅行代は入りません。

車両・住宅は見積時価で `assets` に載せ、時価の変動は `oci` のある純資産の科目で受けます。家電・家具などは買ったときに支出にします。

## sources

明細の取得元です。明細を集めるときに使います。

```yaml
sources:
  - name: "○○銀行 普通預金"
    kind: "bank"
    url: null
    feeds: ["cash"]
```

`feeds` は残高を入れる科目キーです。ID・パスワード・口座番号は書きません。
