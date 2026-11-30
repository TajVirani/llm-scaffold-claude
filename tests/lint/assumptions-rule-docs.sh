#!/usr/bin/env bash
# Suite: lint over the rule that routine assumptions are shown and stand: the "Asking the stakeholder" section of
#   feature-workflow's references/conventions.md and the Assumed, Breakdown and Sign-off shapes in assets/design-log.md.
# Covers: JRN-001 (spec 00024, assumptions shown and standing): conventions says a new assumption is shown with its reason
#   in the next stakeholder update and stands unless the stakeholder objects, and holds no "Keep these assumptions?"
#   question or Offered for veto line; the Assumed shape has a Shown line naming what was objected and no longer says the
#   next blocking ask offers it for veto; the Breakdown and Sign-off shapes name no Offered for veto, and the Breakdown
#   shape keeps its Size line; design-log.md holds no "Keep these assumptions?". JRN-002 (the blocking list): one statement
#   of the blocking rule names observable behaviour, acceptance criteria, scope and publication, and hard-to-reverse
#   actions. Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

CONVENTIONS=$FW_SKILL/references/conventions.md
DESIGN_LOG=$FW_SKILL/assets/design-log.md

ASKING=$(md_section "$CONVENTIONS" "Asking the stakeholder")
ASSUMED_SHAPE=$(md_section "$DESIGN_LOG" "YYYY-MM-DD Assumed:")
# The prefix matches the shape under its old name, Breakdown quiz, as well as its new one.
BREAKDOWN_SHAPE=$(md_section "$DESIGN_LOG" "YYYY-MM-DD Breakdown")
SIGN_OFF_SHAPE=$(md_section "$DESIGN_LOG" "YYYY-MM-DD Sign-off")

VETO_ASK='keep these assumptions|keep them all|offer every assumption|offered for veto'

echo "== JRN-001 conventions: assumptions are shown with their reasons and stand"
check "JRN-001 conventions has an Asking the stakeholder section" '[ -n "$ASKING" ]'
check "JRN-001 conventions: a new assumption is shown with its reason in the next stakeholder update" \
  'has_line "$ASKING" "assum" "reason" "next" "update"'
check "JRN-001 conventions: a shown assumption stands unless the stakeholder objects" \
  'has_line "$ASKING" "assum" "stand" "unless" "object"'
check "JRN-001 conventions asks no Keep these assumptions? question and logs no Offered for veto line" \
  '! grep -qiE "$VETO_ASK" "$CONVENTIONS"' "$(grep -niE "$VETO_ASK" "$CONVENTIONS" | cut -c1-200)"

echo "== JRN-001 design-log shapes: a Shown line instead of a veto"
check "JRN-001 the Assumed shape has a Shown line naming what was objected" \
  'grep -qiE "^- Shown:.*objected" <<<"$ASSUMED_SHAPE"'
check "JRN-001 the Assumed shape no longer says the next blocking ask offers it for veto" \
  '[ -n "$ASSUMED_SHAPE" ] && ! grep -qiE "next blocking ask offers|offers it for veto" <<<"$ASSUMED_SHAPE"' \
  "$(grep -iE "next blocking ask offers|offers it for veto" <<<"$ASSUMED_SHAPE")"
check "JRN-001 the Breakdown shape keeps the Size line 2.5 and 2.6 read" 'grep -q "^- Size:" <<<"$BREAKDOWN_SHAPE"'
check "JRN-001 the Breakdown shape names no Offered for veto" \
  '[ -n "$BREAKDOWN_SHAPE" ] && ! grep -qi "offered for veto" <<<"$BREAKDOWN_SHAPE"' \
  "$(grep -i "offered for veto" <<<"$BREAKDOWN_SHAPE")"
check "JRN-001 the Sign-off shape names no Offered for veto" \
  '[ -n "$SIGN_OFF_SHAPE" ] && ! grep -qi "offered for veto" <<<"$SIGN_OFF_SHAPE"' \
  "$(grep -i "offered for veto" <<<"$SIGN_OFF_SHAPE" | cut -c1-200)"
check "JRN-001 design-log.md holds no Keep these assumptions? question" '! grep -qi "keep these assumptions" "$DESIGN_LOG"'

echo "== JRN-002 the blocking rule"
check "JRN-002 the blocking rule names observable behaviour, acceptance criteria, scope and publication" \
  'has_line "$ASKING" "block" "observable behaviou?r" "acceptance criteria" "scope" "publication|what (is|gets) published"'
check "JRN-002 the same blocking rule still names hard-to-reverse actions" \
  'has_line "$ASKING" "block" "observable behaviou?r" "acceptance criteria" "hard to reverse"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
