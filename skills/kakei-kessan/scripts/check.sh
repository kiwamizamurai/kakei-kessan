#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

[ $# -eq 1 ] || die "使い方: check.sh <期間ID>"
require_typst
require_workspace
require_period "$1"
[ -f "$PERIODS/$1/data.yaml" ] || die "periods/$1/data.yaml がありません"
result="$(typst eval --root "$ROOT" "{ import \"/lib/check.typ\": check; check(\"/periods/$1\") }")"
printf '%b\n' "$result" | sed 's/^"//; s/"$//'
case "$result" in *"NG   "*) exit 1 ;; esac
