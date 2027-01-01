#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

build_example_dir() {
  local src="$1" out_dir="$2" label_prefix="$3" status=0
  [ -f "$src/profile.yaml" ] || die "$(rel "$src")/profile.yaml がありません"
  for kind in "${KINDS[@]}"; do
    [ -f "$src/$kind/period.yaml" ] || continue
    compile_dir "$src/$kind" "$kind" "$out_dir" "$label_prefix-$kind" "$ASSETS" || status=1
  done
  return $status
}

build_examples() {
  local status=0
  [ -d "$EXAMPLES" ] || return 0
  for ex in "$EXAMPLES"/*/; do
    local name
    name="$(basename "$ex")"
    build_example_dir "${ex%/}" "$DISCLOSURES/examples/$name" "$name" || status=1
  done
  return $status
}

build_period() {
  local id="$1"
  require_period "$id"
  [ -f "$PERIODS/profile.yaml" ] || die "periods/profile.yaml がありません（init.sh で作成）"
  [ -d "$PERIODS/$id" ] || die "periods/$id がありません（new.sh $id で作成）"
  compile_dir "$PERIODS/$id" "$(period_kind "$id")" "$DISCLOSURES/$id" "$id"
}

require_typst
for t in "$@"; do
  [ "$t" = examples ] || require_workspace
done
[ $# -gt 0 ] || require_workspace

targets=("$@")
if [ ${#targets[@]} -eq 0 ]; then
  while read -r id; do targets+=("$id"); done < <(list_periods)
  if [ ${#targets[@]} -eq 0 ]; then
    echo "periods/ に期間がありません。new.sh <期間ID> で作ってください。"
    exit 0
  fi
fi

status=0
for t in "${targets[@]}"; do
  case "$t" in
    examples) build_examples || status=1 ;;
    *) build_period "$t" || status=1 ;;
  esac
done
exit $status
