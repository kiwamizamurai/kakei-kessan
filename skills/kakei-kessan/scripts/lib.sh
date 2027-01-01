#!/usr/bin/env bash
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL="$(cd "$SCRIPTS/.." && pwd)"
ASSETS="$SKILL/assets"
TEMPLATES="$ASSETS/templates"
EXAMPLES="$ASSETS/examples"

find_workspace() {
  if [ -n "${KAKEI_HOME:-}" ]; then
    (cd "$KAKEI_HOME" 2>/dev/null && pwd) || echo "$KAKEI_HOME"
    return
  fi
  local dir="$PWD"
  while [ "$dir" != "/" ]; do
    if [ -f "$dir/kakei.yaml" ]; then
      echo "$dir"
      return
    fi
    dir="$(dirname "$dir")"
  done
  return 1
}

TOOLS="${KAKEI_TOOLS:-$HOME/.kakei-tools}"
if [ -d "$TOOLS/bin" ]; then PATH="$TOOLS/bin:$PATH"; fi
if [ -d "$TOOLS/fonts" ]; then export TYPST_FONT_PATHS="$TOOLS/fonts${TYPST_FONT_PATHS:+:$TYPST_FONT_PATHS}"; fi

ROOT="$(find_workspace || echo "$PWD")"
PERIODS="$ROOT/periods"
DISCLOSURES="$ROOT/disclosures"
KINDS=(monthly quarterly annual)
DEFAULT_EXAMPLE="freelance"

period_kind() {
  case "$1" in
    [0-9][0-9][0-9][0-9]-0[1-9] | [0-9][0-9][0-9][0-9]-1[0-2]) echo monthly ;;
    [0-9][0-9][0-9][0-9]-Q[1-4]) echo quarterly ;;
    [0-9][0-9][0-9][0-9]-FY) echo annual ;;
    *) return 1 ;;
  esac
}

docs_for_kind() {
  case "$1" in
    monthly) echo "earnings-report presentation monthly-report" ;;
    quarterly) echo "earnings-report presentation forecast-revision qa-summary acquisition-notice" ;;
    annual) echo "securities-report" ;;
  esac
}

die() {
  echo "error: $*" >&2
  exit 1
}

require_workspace() {
  [ -f "$ROOT/kakei.yaml" ] || die "作業フォルダが見つかりません。Fix: 作業フォルダの中で実行するか KAKEI_HOME を指定する。まだなければ init.sh <フォルダ> <世帯型>"
}

require_typst() {
  command -v typst >/dev/null || die "typst がありません。Fix: brew install typst（その他の OS は https://github.com/typst/typst）"
}

skill_version() {
  sed -n 's/^ *version: *"\{0,1\}\([0-9][0-9.]*\)"\{0,1\} *$/\1/p' "$SKILL/SKILL.md" | head -1
}

rel() {
  echo "${1#"$ROOT"/}"
}

require_period() {
  period_kind "$1" >/dev/null || die "期間 ID が不正です: $1（例: 2026-11、2026-Q3、2026-FY）"
}

list_periods() {
  [ -d "$PERIODS" ] || return 0
  find "$PERIODS" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; | while read -r id; do
    period_kind "$id" >/dev/null 2>&1 && echo "$id"
  done | sort
}

compile_doc() {
  local src="$1" pdf="$2" root="${3:-$ROOT}" log
  mkdir -p "$(dirname "$pdf")"
  echo "== $(rel "$pdf")"
  if ! log=$(typst compile --root "$root" "$src" "$pdf" 2>&1); then
    echo "$log" >&2
    return 1
  fi
  if [ -n "$log" ]; then
    echo "$log" >&2
    [ "${STRICT:-0}" = 1 ] && return 1
  fi
  return 0
}

compile_dir() {
  local src_dir="$1" kind="$2" out_dir="$3" label="$4" root="${5:-$ROOT}" status=0
  for d in $(docs_for_kind "$kind"); do
    [ -f "$src_dir/$d.typ" ] || continue
    compile_doc "$src_dir/$d.typ" "$out_dir/${label}_$d.pdf" "$root" || status=1
  done
  return $status
}
