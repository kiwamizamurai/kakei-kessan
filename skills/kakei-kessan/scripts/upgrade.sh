#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

require_typst
require_workspace
from="$(sed -n 's/^version: "\(.*\)"$/\1/p' "$ROOT/kakei.yaml")"
to="$(skill_version)"
if diff -rq "$ASSETS/lib" "$ROOT/lib" >/dev/null 2>&1; then
  echo "lib は最新です（${to}）"
else
  backup="$ROOT/.backup/lib-$from-$(date +%Y%m%d%H%M%S)"
  mkdir -p "$(dirname "$backup")"
  mv "$ROOT/lib" "$backup"
  cp -R "$ASSETS/lib" "$ROOT/lib"
  if ! bash "$SCRIPTS/build.sh"; then
    mv "$ROOT/lib" "$backup.failed"
    mv "$backup" "$ROOT/lib"
    die "新しい lib でビルドできないため $from に戻しました。Fix: references/upgrade.md の移行手順を確かめる"
  fi
  echo "lib を $from から $to に更新しました（以前の lib: $(rel "$backup")）"
fi
sed "s/^version: \".*\"\$/version: \"$to\"/" "$ROOT/kakei.yaml" >"$ROOT/kakei.yaml.tmp"
mv "$ROOT/kakei.yaml.tmp" "$ROOT/kakei.yaml"
