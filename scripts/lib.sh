#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATES="$ROOT/templates"
PERIODS="$ROOT/periods"
DISCLOSURES="$ROOT/disclosures"
EXAMPLES="$ROOT/examples"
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
  local src="$1" pdf="$2" log
  mkdir -p "$(dirname "$pdf")"
  echo "== $(rel "$pdf")"
  if ! log=$(typst compile --root "$ROOT" "$src" "$pdf" 2>&1); then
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
  local src_dir="$1" kind="$2" out_dir="$3" label="$4" status=0
  for d in $(docs_for_kind "$kind"); do
    [ -f "$src_dir/$d.typ" ] || continue
    compile_doc "$src_dir/$d.typ" "$out_dir/${label}_$d.pdf" || status=1
  done
  return $status
}
