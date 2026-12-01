#!/usr/bin/env bash
# Suite: lint over the deeper-prompt skill's rule for one unambiguous goal inside the workflow: .agents/skills/deeper-prompt/SKILL.md.
# Covers: JRN-004 (spec 00024, one goal, one question), the skill's part: inside the workflow the skill names the case of
#   one unambiguous goal and points to the questioning loop's 0.3.19, which decides when the agreement rides in its single
#   question; the skill keeps no copy of that merge rule, so the loop stays its one home; standalone, the skill still asks
#   for agreement itself. Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

DEEPER=$AGENTS_SRC/skills/deeper-prompt/SKILL.md
DEEPER_TEXT=$(cat "$DEEPER")
RESTATE_SECTION=$(md_section "$DEEPER" "3. ")

ONE_GOAL='unambiguous goal|no decision question|one clear goal'

echo "== JRN-004 deeper-prompt: one goal, one question"
check "JRN-004 inside the workflow, deeper-prompt names the case of one unambiguous goal" \
  'has_line "$DEEPER_TEXT" "inside the workflow" "$ONE_GOAL"'
check "JRN-004 with one unambiguous goal, deeper-prompt points to the loop's 0.3.19 for the single question" \
  'has_line "$DEEPER_TEXT" "$ONE_GOAL" "0\.3\.19" "(one|single|same) question"'
check "JRN-004 deeper-prompt keeps no copy of the merge with the settled-design summary" \
  '! has_line "$DEEPER_TEXT" "settled.design summary"'
check "JRN-004 standalone, deeper-prompt still asks for agreement itself" \
  'has_line "$RESTATE_SECTION" "standalone" "ask it now"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
