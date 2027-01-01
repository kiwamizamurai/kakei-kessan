#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

[ $# -eq 1 ] || die "使い方: mise run new <期間ID>（例: 2026-12、2026-Q4、2026-FY）"
id="$1"
require_period "$id"
kind="$(period_kind "$id")"

dest="$PERIODS/$id"
[ ! -e "$dest" ] || die "$(rel "$dest") はすでにあります"

from=""
for prev in $(list_periods); do
  if [ "$(period_kind "$prev")" = "$kind" ] && [[ "$prev" < "$id" ]]; then from="$prev"; fi
done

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
  echo "data.yaml の数値と、書類の文章を書き換えたら: mise run build $id"
else
  for d in $(docs_for_kind "$kind"); do
    [ -f "$TEMPLATES/$kind/$d.typ" ] || die "$(rel "$TEMPLATES/$kind/$d.typ") がありません"
    cp "$TEMPLATES/$kind/$d.typ" "$dest/$d.typ"
  done
  echo "periods/$id を作成しました（この種類の最初の期間。書類を templates/$kind からコピー）"
  for d in $(docs_for_kind "$kind"); do echo "  periods/$id/$d.typ"; done
  [ -f "$PERIODS/profile.yaml" ] || echo "次に periods/profile.yaml を用意してください（手本: examples/$DEFAULT_EXAMPLE/profile.yaml）"
  echo "次に periods/$id/data.yaml を用意してください（手本: examples/$DEFAULT_EXAMPLE/$kind/data.yaml）"
  echo "用意できたら: mise run build $id"
fi
