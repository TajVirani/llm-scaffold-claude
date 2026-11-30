#!/usr/bin/env bash
# Suite: lint over the questioning loop confirming one unambiguous goal in one question: the Entry and Settle the goal
#   (0.3.19) sections of feature-workflow's modules/questioning-loop.md.
# Covers: JRN-004 (spec 00024, one goal, one question), the loop's part: 0.3.19 states the merge condition, a first
#   round with no decision question, and that the deeper prompt and the settled-design summary are then one question; a
#   correction still reopens the frontier. The rule has one home: Entry points to One goal in 0.3.19 by name and does not
#   restate the condition. JRN-001 for this file: questioning-loop.md offers nothing for veto and asks no "Keep these
#   assumptions?". Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

QLOOP=$FW_SKILL/modules/questioning-loop.md

ENTRY=$(md_section "$QLOOP" "Entry")
SETTLE=$(md_section "$QLOOP" "Settle the goal")

VETO_ASK='veto|keep these assumptions'

echo "== JRN-004 Entry: points to the one-goal rule"
check "JRN-004 Entry points to One goal in 0.3.19 by name" 'has_line "$ENTRY" "One goal" "0\.3\.19"'
check "JRN-004 Entry leaves the merge condition to 0.3.19 instead of restating it" \
  '! has_line "$ENTRY" "no decision question"' "$(grep -iF "no decision question" <<<"$ENTRY" | cut -c1-200)"

echo "== JRN-004 0.3.19: one goal, one question"
check "JRN-004 0.3.19 states the merge condition: a first round with no decision question" \
  'has_line "$SETTLE" "first round" "no decision question"'
check "JRN-004 0.3.19 then asks the deeper prompt and the settled-design summary as one question" \
  'has_line "$SETTLE" "no decision question" "deeper prompt" "summary" "(one|single) question"'
check "JRN-004 0.3.19 still lets a correction reopen the frontier" 'has_line "$SETTLE" "reopen" "frontier"'

echo "== JRN-001 nothing offered for veto in the loop"
check "JRN-001 questioning-loop.md offers nothing for veto" '! grep -qiE "$VETO_ASK" "$QLOOP"' \
  "$(grep -niE "$VETO_ASK" "$QLOOP" | cut -c1-200)"

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
