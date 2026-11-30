#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

[ $# -ge 1 ] || die "使い方: mise run preview <期間ID|sample> [書類名]"
target="$1"
command -v pdftoppm >/dev/null || die "pdftoppm がありません（brew install poppler / apt install poppler-utils）"
"$(dirname "$0")/compile.sh" "$target"

dir="$DISCLOSURES/$target"
mkdir -p "$dir/preview"
for pdf in "$dir"/*.pdf; do
  [ -f "$pdf" ] || continue
  name="$(basename "$pdf" .pdf)"
  if [ $# -ge 2 ] && [[ "$name" != *"_$2" ]]; then continue; fi
  pdftoppm -png -r 60 "$pdf" "$dir/preview/$name"
done
echo "PNG: $(rel "$dir/preview")/"
