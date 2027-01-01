# 四半期と年度の決算

流れは `close-monthly.md` と同じ。違いだけを書く。

- 期間 ID は `YYYY-QN` または `YYYY-FY`。金額は `records.yaml` の月の記録から自動で集計されるので、聞き直さない。記録がない月は `check.sh` が示す。
- 四半期の比較は前年同期。`plans.yaml` の `plan-ytd` `forecast` `assumptions` `sensitivity` を更新する。家族還元があれば `return-plan` `long-term` も。
- 年度は有価証券報告書 1 冊。月の記録がない過去の年は `records.yaml` の `years` に要約を書く。`details`（口座ごとの内訳）の合計は `bs` と一致させる。沿革・事業の内容・リスク・設備は、利用者に聞いて書く。聞けなかった節は「該当事項はありません。」にする。
- 過去の比較値は、分かるものだけを入れる。
- ふるさと納税の返礼品があれば、その月の `benefits` に書く。
