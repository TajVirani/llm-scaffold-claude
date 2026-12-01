#!/usr/bin/env bash
# Suite: lint over sign-off and discovered work asking no veto question and the report listing the assumptions:
#   feature-workflow's modules/sign-off.md (5.4, 5.5), modules/discovered-work.md (00.22, 00.25) and assets/report.md.
# Covers: JRN-006 (spec 00024, no veto at sign-off or discovered work): 5.5, 00.22 and 00.25 hold no veto question and
#   offer no assumptions; 5.4 writes an Assumptions section built from every design-log Assumed entry with its reason, and
#   the report template has that section, each assumption with its reason. JRN-003 for 00.25: the breakdown quiz is no
#   longer named among the blocking asks that carry the batched question. Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

SIGN_OFF=$FW_SKILL/modules/sign-off.md
DISCOVERED_WORK=$FW_SKILL/modules/discovered-work.md
REPORT=$FW_SKILL/assets/report.md

S54=$(md_section "$SIGN_OFF" "5.4 ")
S55=$(md_section "$SIGN_OFF" "5.5 ")
S0022=$(md_section "$DISCOVERED_WORK" "00.22 ")
S0025=$(md_section "$DISCOVERED_WORK" "00.25 ")
REPORT_ASSUMPTIONS=$(md_section "$REPORT" "Assumptions")

VETO_ASK='veto|keep these assumptions|assumptions (not yet )?offered'

echo "== JRN-006 no veto question at sign-off or discovered work"
check "JRN-006 5.5 asks no veto question" '[ -n "$S55" ] && ! grep -qiE "$VETO_ASK" <<<"$S55"' \
  "$(grep -iE "$VETO_ASK" <<<"$S55" | cut -c1-200)"
check "JRN-006 00.22 opens with no assumptions for veto" '[ -n "$S0022" ] && ! grep -qiE "$VETO_ASK" <<<"$S0022"' \
  "$(grep -iE "$VETO_ASK" <<<"$S0022" | cut -c1-200)"
check "JRN-006 00.25 asks no veto question" '[ -n "$S0025" ] && ! grep -qiE "$VETO_ASK" <<<"$S0025"' \
  "$(grep -iE "$VETO_ASK" <<<"$S0025" | cut -c1-200)"
check "JRN-003 00.25 no longer names the breakdown quiz among the blocking asks" \
  '[ -n "$S0025" ] && ! grep -qi "breakdown quiz" <<<"$S0025"' "$(grep -i "breakdown quiz" <<<"$S0025" | cut -c1-200)"

echo "== JRN-006 the report lists the assumptions"
check "JRN-006 5.4 writes an Assumptions section from every design-log Assumed entry with its reason" \
  'has_line "$S54" "assumptions" "assumed" "reason|why safe"'
check "JRN-006 report.md has an Assumptions section" 'grep -q "^## Assumptions" "$REPORT"'
check "JRN-006 the report's Assumptions section gives each assumption with its reason" \
  'has_line "$REPORT_ASSUMPTIONS" "assum" "reason|why safe"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
