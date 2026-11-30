#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

[ $# -eq 1 ] || die "使い方: mise run new <期間ID>（例: 2026-12、2026-Q4、2026-FY）"
id="$1"
require_period "$id"
kind="$(period_kind "$id")"

dest="$PERIODS/$id"
[ ! -e "$dest" ] || die "$(rel "$dest") はすでにあります"

if [ ! -f "$PERIODS/profile.yaml" ]; then
  mkdir -p "$PERIODS"
  cp "$TEMPLATES/profile.yaml" "$PERIODS/profile.yaml"
  echo "periods/profile.yaml を作成しました（世帯情報と勘定科目。最初に自分用に書き換えてください）"
fi

from=""
for prev in $(list_periods); do
  if [ "$(period_kind "$prev")" = "$kind" ] && [[ "$prev" < "$id" ]]; then from="$prev"; fi
done

if [ -n "$from" ]; then
  src="$PERIODS/$from"
  label="前回の $from"
else
  src="$TEMPLATES/$kind"
  label="templates/$kind"
fi

mkdir -p "$dest"
for f in data.yaml $(docs_for_kind "$kind" | sed "s/\([^ ]*\)/\1.typ/g"); do
  [ -f "$src/$f" ] || die "$(rel "$src")/$f がありません"
  cp "$src/$f" "$dest/$f"
done

echo "periods/$id を作成しました（コピー元: ${label}）"
echo "  periods/$id/data.yaml"
for d in $(docs_for_kind "$kind"); do echo "  periods/$id/$d.typ"; done
echo "data.yaml の数値と、書類の文章を書き換えたら: mise run build $id"
