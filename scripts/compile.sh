#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

stage_and_compile() {
  local name="$1" out_dir="$2" label_prefix="$3" status=0
  local src="$EXAMPLES/$name"
  [ -f "$src/profile.yaml" ] || die "$(rel "$src")/profile.yaml がありません"
  for kind in "${KINDS[@]}"; do
    [ -f "$src/$kind/data.yaml" ] || continue
    local stage="$WORK/$label_prefix"
    mkdir -p "$stage/$kind"
    cp "$src/profile.yaml" "$stage/profile.yaml"
    cp "$TEMPLATES/$kind"/*.typ "$stage/$kind/"
    cp "$src/$kind/data.yaml" "$stage/$kind/data.yaml"
    compile_dir "$stage/$kind" "$kind" "$out_dir" "$label_prefix-$kind" || status=1
  done
  return $status
}

build_sample() {
  stage_and_compile "$DEFAULT_EXAMPLE" "$DISCLOSURES/sample" "sample"
}

build_examples() {
  local status=0
  [ -d "$EXAMPLES" ] || return 0
  for ex in "$EXAMPLES"/*/; do
    local name
    name="$(basename "$ex")"
    stage_and_compile "$name" "$DISCLOSURES/examples/$name" "$name" || status=1
  done
  return $status
}

build_period() {
  local id="$1"
  require_period "$id"
  [ -f "$PERIODS/profile.yaml" ] || die "periods/profile.yaml がありません（mise run new <期間ID> で作成）"
  [ -d "$PERIODS/$id" ] || die "periods/$id がありません（mise run new $id で作成）"
  compile_dir "$PERIODS/$id" "$(period_kind "$id")" "$DISCLOSURES/$id" "$id"
}

targets=("$@")
if [ ${#targets[@]} -eq 0 ]; then
  while read -r id; do targets+=("$id"); done < <(list_periods)
  if [ ${#targets[@]} -eq 0 ]; then
    echo "periods/ に期間がありません。mise run new <期間ID> で作るか、mise run build sample で見本をビルドしてください。"
    exit 0
  fi
fi

status=0
for t in "${targets[@]}"; do
  case "$t" in
    sample) build_sample || status=1 ;;
    examples) build_examples || status=1 ;;
    *) build_period "$t" || status=1 ;;
  esac
done
exit $status
