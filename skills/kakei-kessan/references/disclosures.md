# 臨時の開示

どれも通常版の書類で、四半期の期間フォルダに置く。簡易版の期間では、先に `new.sh --full <期間ID>` で通常版にする（金額は引き継がれ、元のファイルは `starter/` に残る）。月次情報（`monthly-report.typ`）も同じで、月の期間を通常版にする。月次情報は 12 か月分の値が要るので、そろっていなければそう伝える。該当しない期は、その `.typ` を期間フォルダから消す。

| 書類 | 使うとき | data のキー |
| --- | --- | --- |
| `forecast-revision.typ` | 通期の剰余の見通しが前回発表から 10％以上動くとき、または利用者が望むとき | `previous-forecast`（前回の `income` `expense` `announced`）と `forecast` |
| `acquisition-notice.typ` | 大きな買い物（固定資産の取得）を決めたとき | `acquisition` |
| `qa-summary.typ` | 家族会議などで出た質問と答えを残すとき | なし（文章のみ） |

理由と質問・回答は利用者に聞く。作らない。
