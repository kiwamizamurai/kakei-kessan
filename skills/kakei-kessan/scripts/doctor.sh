#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

status=0
ok() { echo "OK   $*"; }
ng() {
  echo "NG   $*"
  status=1
}

if command -v typst >/dev/null; then
  version="$(typst --version | awk '{print $2}')"
  case "$version" in
    0.15.* | 0.1[6-9].*) ok "typst $version" ;;
    *) ng "typst $version は古いです。Fix: 0.15 以上に更新する" ;;
  esac
  fonts="$(typst fonts)"
  for font in "Noto Sans CJK JP" "Noto Serif CJK JP"; do
    if grep -qx "$font" <<<"$fonts"; then ok "$font"; else ng "$font がありません。Fix: brew install --cask font-noto-sans-cjk-jp font-noto-serif-cjk-jp（Linux は fonts-noto-cjk）"; fi
  done
else
  ng "typst がありません。Fix: brew install typst"
fi
if command -v pdftoppm >/dev/null; then ok "pdftoppm"; else ng "pdftoppm がありません（PNG での確認に必要）。Fix: brew install poppler"; fi

if [ -f "$ROOT/kakei.yaml" ]; then
  have="$(sed -n 's/^version: "\(.*\)"$/\1/p' "$ROOT/kakei.yaml")"
  if [ "$have" = "$(skill_version)" ]; then ok "作業フォルダ ${ROOT}（${have}）"; else ng "作業フォルダは ${have}、スキルは $(skill_version) です。Fix: upgrade.sh"; fi
else
  echo "--   作業フォルダはまだありません（init.sh <フォルダ> <世帯型>）"
fi
exit $status
