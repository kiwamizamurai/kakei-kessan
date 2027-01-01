# 四半期と年度の決算

流れは `close-monthly.md` と同じ。違いだけを書く。

- 期間 ID は `YYYY-QN` または `YYYY-FY`。金額は月次の data があれば `python3` で集計し、聞き直さない。
- 四半期は `pl.ytd`（年初からの累計）と `pl.quarter`（当四半期）。比較は前年同期。`assumptions` `sensitivity`、家族還元があれば `returns.quarters` `long-term` も更新する。
- 年度は有価証券報告書 1 冊。`history` は年の並び。`details`（口座ごとの内訳）の合計は `bs` と一致させる。沿革・事業の内容・リスク・設備は、利用者に聞いて書く。聞けなかった節は「該当事項はありません。」にする。
- 最初の四半期・年度は雛形が 0 なので、分かる比較値だけを入れる。
- ふるさと納税の返礼品があれば `benefits` に書く。
