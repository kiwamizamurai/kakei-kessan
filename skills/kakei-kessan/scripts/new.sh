#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

full=0
if [ "${1:-}" = "--full" ]; then
  full=1
  shift
fi
[ $# -eq 1 ] || die "使い方: new.sh [--full] <期間ID>（例: 2026-12、2026-Q4、2026-FY）"
require_workspace
id="$1"
require_period "$id"
kind="$(period_kind "$id")"

dest="$PERIODS/$id"
convert=0
if [ -e "$dest" ]; then
  [ "$full" = 1 ] && [ -f "$dest/comments.yaml" ] || die "$(rel "$dest") はすでにあります"
  convert=1
fi

require_typst
for f in profile.yaml records.yaml plans.yaml; do
  [ -f "$PERIODS/$f" ] || die "periods/$f がありません。Fix: init.sh で作業フォルダを作る"
done

from=""
for prev in $(list_periods); do
  if [ "$(period_kind "$prev")" = "$kind" ] && [[ "$prev" < "$id" ]]; then from="$prev"; fi
done

year="${id%%-*}"
part="${id#*-}"

add_month() {
  grep -q "^  \"$id\":" "$PERIODS/records.yaml" && return 0
  local block
  block="$(typst eval --root "$ROOT" "{ import \"/lib/model.typ\": month-block; month-block(yaml(\"/periods/profile.yaml\").accounts, \"$id\") }")"
  block="$(printf '%b' "$block" | sed 's/^"//; s/"$//; s/\\"/"/g')"
  BLOCK="$block" awk '
    /^years:/ && !done { print ENVIRON["BLOCK"]; done = 1 }
    { print }
    END { if (!done) print ENVIRON["BLOCK"] }
  ' "$PERIODS/records.yaml" >"$PERIODS/records.yaml.tmp"
  mv "$PERIODS/records.yaml.tmp" "$PERIODS/records.yaml"
  echo "periods/records.yaml に $id の枠を足しました"
}

write_period() {
  mkdir -p "$dest"
  local next_year="$year" next_month
  case "$kind" in
    monthly) next_month=$((10#$part + 1)) ;;
    quarterly) next_month=$((${part#Q} * 3 + 1)) ;;
    annual)
      printf 'id: "%s"\nsubmitted: "%s年2月○日"\n' "$id" "$((year + 1))" >"$dest/period.yaml"
      return
      ;;
  esac
  if [ "$next_month" -gt 12 ]; then
    next_month=1
    next_year=$((year + 1))
  fi
  printf 'id: "%s"\npublished: "%s年%s月○日"\nannual-report-due: "%s年2月○日"\n' "$id" "$next_year" "$next_month" "$((year + 1))" >"$dest/period.yaml"
}

copy_docs() {
  local source="$1" d
  for d in $(docs_for_kind "$kind"); do
    if [ -n "$source" ] && [ -f "$source/$d.typ" ]; then
      cp "$source/$d.typ" "$dest/$d.typ"
    else
      cp "$TEMPLATES/$kind/$d.typ" "$dest/$d.typ"
    fi
  done
}

if [ "$kind" = monthly ]; then add_month; fi

if [ "$convert" = 1 ]; then
  mkdir -p "$dest/starter"
  for f in comments.yaml earnings-report.typ presentation.typ; do
    if [ -f "$dest/$f" ]; then mv "$dest/$f" "$dest/starter/$f"; fi
  done
  copy_docs ""
  echo "periods/$id を通常版にしました（元の文章は periods/$id/starter/）"
  echo "  書類の〔…〕を埋め、必要な見通しを periods/plans.yaml に入れて build.sh ${id}。使わない書類の .typ は消す"
  exit 0
fi

starter=0
if [ "$full" = 0 ] && [ "$kind" != annual ]; then
  if [ -z "$from" ] || [ -f "$PERIODS/$from/comments.yaml" ]; then starter=1; fi
fi

write_period

if [ "$starter" = 1 ]; then
  printf 'summary: ""\nincome: ""\nexpense: ""\nbalance: ""\nnext: ""\n' >"$dest/comments.yaml"
  model='model(yaml("../profile.yaml"), yaml("../records.yaml"), yaml("../plans.yaml"), yaml("period.yaml") + (starter: true))'
  for pair in earnings-report:starter-report presentation:starter-slides; do
    printf '#import "/lib/model.typ": model\n#import "/lib/starter.typ": %s\n#%s(yaml("../profile.yaml"), %s, yaml("comments.yaml"))\n' "${pair#*:}" "${pair#*:}" "$model" >"$dest/${pair%:*}.typ"
  done
  echo "periods/$id を作成しました（簡易版）"
  if [ "$kind" = monthly ]; then
    echo "  periods/records.yaml の $id に pl と bs を、periods/$id/comments.yaml に文章を入れて build.sh $id"
  else
    echo "  periods/$id/comments.yaml に文章を入れて build.sh ${id}（金額は records.yaml の月の記録から集計）"
  fi
  exit 0
fi

previous=""
if [ -n "$from" ] && [ ! -f "$PERIODS/$from/comments.yaml" ]; then previous="$PERIODS/$from"; fi
copy_docs "$previous"
if [ -n "$previous" ]; then
  echo "periods/$id を作成しました（前回 ${from} の書類を複製）"
else
  echo "periods/$id を作成しました（通常版のひな形）"
fi
for d in $(docs_for_kind "$kind"); do echo "  periods/$id/$d.typ"; done
echo "書類の文章を書き換え、金額が records.yaml にそろっていることを check.sh $id で確かめて build.sh $id"
