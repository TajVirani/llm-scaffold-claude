#!/usr/bin/env bash
# Suite: lint over the deeper-prompt skill's rule for one unambiguous goal inside the workflow: .agents/skills/deeper-prompt/SKILL.md.
# Covers: JRN-004 (spec 00024, one goal, one question), the skill's part: inside the workflow the skill names the case of
#   one unambiguous goal (a first round with no decision question), and in that case its agreement rides in the single
#   question the questioning loop asks with the goal summary. Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

DEEPER=$AGENTS_SRC/skills/deeper-prompt/SKILL.md
DEEPER_TEXT=$(cat "$DEEPER")

ONE_GOAL='unambiguous goal|no decision question|one clear goal'

echo "== JRN-004 deeper-prompt: one goal, one question"
check "JRN-004 inside the workflow, deeper-prompt names the case of one unambiguous goal" \
  'has_line "$DEEPER_TEXT" "inside the workflow" "$ONE_GOAL"'
check "JRN-004 with one unambiguous goal, the agreement rides in the single question the loop asks" \
  'has_line "$DEEPER_TEXT" "$ONE_GOAL" "agree" "(one|single|same) question"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
