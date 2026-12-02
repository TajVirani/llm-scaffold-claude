#!/usr/bin/env bash
# Suite: lint over a blocked start in a review-targets preflight rerun: .agents/agents/review-targets.md, the P3 step
#   of its Preflight section.
# Covers: Spec 00025: JRN-011 when a rerun's task line names targets, P1 copies the other rows from the existing result
#   file; on a blocked start P3 marks `not_runnable` only the rows this run checks, and the copied rows keep their
#   entries (said on the P3 line or the line after it). Reads the repo only.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

TARGETS_AGENT=$AGENTS_SRC/agents/review-targets.md
PREFLIGHT=$(md_section "$TARGETS_AGENT" "Preflight")
P3_LINE=$(grep -E '^ *- \*\*P3\.' <<<"$PREFLIGHT")
P3_AND_NEXT_LINE=$(awk '/^ *- \*\*P3\./ { print; getline; print; exit }' <<<"$PREFLIGHT")

ONLY_CHECKED_ROWS='this run check(s|ed)|checked rows|rows (it|this run) check(s|ed)'
COPIED_ROWS='cop(y|ies|ied)'
KEEP_ENTRIES='keep|unchanged'

echo "== JRN-011 a blocked start in a rerun leaves the copied rows alone"
check "JRN-011 the P3 line marks not_runnable only the rows this run checks" \
  '[ -n "$P3_LINE" ] && has_line "$P3_LINE" "not_runnable" "$ONLY_CHECKED_ROWS"' \
  "$(cut -c1-300 <<<"$P3_LINE")"
check "JRN-011 the P3 line or the line after it says the copied rows keep their entries" \
  '[ -n "$P3_AND_NEXT_LINE" ] && has_line "$P3_AND_NEXT_LINE" "$COPIED_ROWS" "$KEEP_ENTRIES"' \
  "$(cut -c1-300 <<<"$P3_AND_NEXT_LINE")"

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
