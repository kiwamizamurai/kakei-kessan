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

from=""
for prev in $(list_periods); do
  if [ "$(period_kind "$prev")" = "$kind" ] && [[ "$prev" < "$id" ]]; then from="$prev"; fi
done

require_typst
[ -f "$PERIODS/profile.yaml" ] || die "periods/profile.yaml がありません。Fix: init.sh で作業フォルダを作る"

write_skeleton() {
  local year="${id%%-*}" part="${id#*-}"
  case "$kind" in
    monthly) part="$((10#$part))" ;;
    quarterly) part="${part#Q}" ;;
    annual) part=0 ;;
  esac
  typst eval --root "$ROOT" --pretty "{ import \"/lib/skeleton.typ\": skeleton; skeleton(\"$kind\", $year, $part) }" >"$1"
}

starter=0
if [ "$full" = 0 ] && [ "$kind" != annual ]; then
  if [ -z "$from" ] || [ -f "$PERIODS/$from/comments.yaml" ]; then starter=1; fi
fi

if [ "$starter" = 1 ]; then
  year="${id%%-*}"
  part="${id#*-}"
  if [ "$kind" = monthly ]; then part="$((10#$part))"; else part="${part#Q}"; fi
  previous="${from:+/periods/$from}"
  mkdir -p "$dest"
  typst eval --root "$ROOT" --pretty "{ import \"/lib/skeleton.typ\": starter; starter(\"$kind\", $year, $part, \"$previous\") }" >"$dest/data.yaml"
  printf 'summary: ""\nincome: ""\nexpense: ""\nbalance: ""\nnext: ""\n' >"$dest/comments.yaml"
  for pair in earnings-report:starter-report presentation:starter-slides; do
    printf '#import "/lib/starter.typ": %s\n#%s(yaml("../profile.yaml"), yaml("data.yaml"), yaml("comments.yaml"))\n' "${pair#*:}" "${pair#*:}" >"$dest/${pair%:*}.typ"
  done
  echo "periods/$id を作成しました（簡易版${from:+。前回 ${from} の値を前期として引き継ぎ}）"
  echo "  periods/$id/data.yaml に pl.current と bs.current を、comments.yaml に文章を入れて build.sh $id"
  exit 0
fi

source_data=""
if [ "$convert" = 1 ]; then
  mkdir -p "$dest/starter"
  for f in data.yaml comments.yaml earnings-report.typ presentation.typ; do
    if [ -f "$dest/$f" ]; then mv "$dest/$f" "$dest/starter/$f"; fi
  done
  source_data="/periods/$id/starter/data.yaml"
elif [ "$full" = 1 ] && [ -n "$from" ] && [ -f "$PERIODS/$from/comments.yaml" ]; then
  source_data="/periods/$from/data.yaml"
fi

if [ -n "$source_data" ]; then
  mkdir -p "$dest"
  for d in $(docs_for_kind "$kind"); do cp "$TEMPLATES/$kind/$d.typ" "$dest/$d.typ"; done
  year="${id%%-*}"
  part="${id#*-}"
  if [ "$kind" = monthly ]; then part="$((10#$part))"; else part="${part#Q}"; fi
  typst eval --root "$ROOT" --pretty "{ import \"/lib/skeleton.typ\": promote; promote(\"$kind\", $year, $part, \"$source_data\") }" >"$dest/data.yaml"
  echo "periods/$id を通常版にしました（簡易版の金額を引き継ぎ$([ "$convert" = 1 ] && echo "。元のファイルは periods/$id/starter/")）"
  echo "  data.yaml の残りのキー（data-keys.md）と、書類の〔…〕を埋めて build.sh ${id}。使わない書類の .typ は消す"
  exit 0
fi

mkdir -p "$dest"
if [ -n "$from" ]; then
  src="$PERIODS/$from"
  [ -f "$src/data.yaml" ] || die "$(rel "$src")/data.yaml がありません"
  cp "$src/data.yaml" "$dest/data.yaml"
  for d in $(docs_for_kind "$kind"); do
    if [ -f "$src/$d.typ" ]; then
      cp "$src/$d.typ" "$dest/$d.typ"
    else
      cp "$TEMPLATES/$kind/$d.typ" "$dest/$d.typ"
    fi
  done
  echo "periods/$id を作成しました（コピー元: 前回の ${from}）"
  echo "  periods/$id/data.yaml"
  for d in $(docs_for_kind "$kind"); do echo "  periods/$id/$d.typ"; done
  echo "data.yaml の数値と、書類の文章を書き換えたら: build.sh $id"
else
  for d in $(docs_for_kind "$kind"); do
    [ -f "$TEMPLATES/$kind/$d.typ" ] || die "$(rel "$TEMPLATES/$kind/$d.typ") がありません"
    cp "$TEMPLATES/$kind/$d.typ" "$dest/$d.typ"
  done
  echo "periods/$id を作成しました（この種類の最初の期間。書類を templates/$kind からコピー）"
  for d in $(docs_for_kind "$kind"); do echo "  periods/$id/$d.typ"; done
  write_skeleton "$dest/data.yaml"
  echo "  periods/$id/data.yaml（profile の科目から作った雛形。値はすべて 0）"
  echo "用意できたら: build.sh $id"
fi
