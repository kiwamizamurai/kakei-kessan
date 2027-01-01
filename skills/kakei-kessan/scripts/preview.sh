#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

[ $# -ge 1 ] || die "使い方: preview.sh <期間ID|examples> [書類名]"
target="$1"
command -v pdftoppm >/dev/null || die "pdftoppm がありません（brew install poppler / apt install poppler-utils）"
bash "$SCRIPTS/build.sh" "$target"

while IFS= read -r pdf; do
  name="$(basename "$pdf" .pdf)"
  if [ $# -ge 2 ] && [[ "$name" != *"_$2" ]]; then continue; fi
  mkdir -p "$(dirname "$pdf")/preview"
  find "$(dirname "$pdf")/preview" -name "$name-*.png" -delete
  pdftoppm -png -r 60 "$pdf" "$(dirname "$pdf")/preview/$name"
done < <(find "$DISCLOSURES/$target" -name '*.pdf' -not -path '*/preview/*')
echo "PNG: $(rel "$DISCLOSURES/$target") 内の preview/"
