#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

[ $# -eq 2 ] || die "使い方: mise run watch <期間ID> <書類名>（例: 2026-11 earnings-report）"
id="$1"
doc="$2"
require_period "$id"
src="$PERIODS/$id/$doc.typ"
[ -f "$src" ] || die "$(rel "$src") がありません（書類名: $(docs_for_kind "$(period_kind "$id")")）"
mkdir -p "$DISCLOSURES/$id"
exec typst watch --root "$ROOT" "$src" "$DISCLOSURES/$id/${id}_$doc.pdf"
