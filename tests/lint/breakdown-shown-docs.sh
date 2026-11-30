#!/usr/bin/env bash
# Suite: lint over the task breakdown being shown rather than quizzed, and the test ownership rule: feature-workflow's
#   modules/task-breakdown.md (2.1 to 2.5) and modules/verification-setup.md (1.1 and 1.2).
# Covers: JRN-003 (spec 00024, breakdown shown, not quizzed): 2.1 shows the breakdown with a reason for each choice and
#   it stands unless the stakeholder objects; 2.1 asks only an over-budget split and a hitl task, and no longer asks about
#   granularity, edges, merges or parallel_with; 2.1 to 2.3 and the opening name no quiz; task breakdown no longer waits
#   for the stakeholder to approve the breakdown; 1.2 asks no breakdown quiz and still drafts the breakdown while the build
#   runs. JRN-001 for these two files: neither offers anything for veto nor asks "Keep these assumptions?". JRN-005 (test
#   ownership is the agent's): 2.5 states that test-to-task assignment, test file placement and shared test files are the
#   agent's call; the agent decides parallel_with from predicted-file overlap and no parallel_with waits for approval.
#   Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

TASK_BREAKDOWN=$FW_SKILL/modules/task-breakdown.md
VERIFICATION_SETUP=$FW_SKILL/modules/verification-setup.md

# The opening paragraphs, before the first step heading, carry the module's done line.
OPENING=$(awk '/^## /{ exit } { print }' "$TASK_BREAKDOWN")
S21=$(md_section "$TASK_BREAKDOWN" "2.1 ")
S22=$(md_section "$TASK_BREAKDOWN" "2.2 ")
S23=$(md_section "$TASK_BREAKDOWN" "2.3 ")
S25=$(md_section "$TASK_BREAKDOWN" "2.5 ")
S12=$(md_section "$VERIFICATION_SETUP" "1.2 ")
BREAKDOWN_STEPS="$OPENING"$'\n'"$S21"$'\n'"$S22"$'\n'"$S23"

OLD_QUIZ_QUESTIONS='granularity is right|whether each edge|should merge or split|may become an approved'
WAITS_FOR_APPROVAL='stakeholder has approved|stakeholder approved|until they approve'
APPROVED_PARALLEL='approved .?parallel_with|approves running them in parallel|approved pairs'
VETO_ASK='veto|keep these assumptions'

echo "== JRN-003 2.1 shows the breakdown and asks only a split or a hitl task"
check "JRN-003 2.1 shows the breakdown with a reason for each choice" 'has_line "$S21" "breakdown" "reason" "show|present"'
check "JRN-003 the shown breakdown stands unless the stakeholder objects" 'has_line "$S21" "breakdown" "stand" "object"'
check "JRN-003 2.1 asks only an over-budget split and a hitl task" \
  'has_line "$S21" "only" "ask" "hitl" "split|over budget|over-budget"'
check "JRN-003 2.1 no longer asks about granularity, edges, merges or parallel_with" \
  '[ -n "$S21" ] && ! grep -qiE "$OLD_QUIZ_QUESTIONS" <<<"$S21"' "$(grep -oiE "$OLD_QUIZ_QUESTIONS" <<<"$S21")"
check "JRN-003 the opening and 2.1 to 2.3 name no quiz" '! grep -qiw "quiz" <<<"$BREAKDOWN_STEPS"' \
  "$(grep -iw "quiz" <<<"$BREAKDOWN_STEPS" | cut -c1-200)"
check "JRN-003 task breakdown no longer waits for the stakeholder to approve the breakdown" \
  '! grep -qiE "$WAITS_FOR_APPROVAL" "$TASK_BREAKDOWN"' "$(grep -oiE "$WAITS_FOR_APPROVAL" "$TASK_BREAKDOWN")"

echo "== JRN-003 verification setup drafts the breakdown without a quiz"
check "JRN-003 verification-setup 1.2 asks no breakdown quiz" '[ -n "$S12" ] && ! grep -qiw "quiz" <<<"$S12"' \
  "$(grep -iw "quiz" <<<"$S12" | cut -c1-200)"
check "JRN-003 1.2 still drafts the breakdown while the build runs" 'has_line "$S12" "draft" "breakdown" "while"'

echo "== JRN-001 nothing offered for veto in the breakdown or verification setup"
check "JRN-001 task-breakdown.md and verification-setup.md offer nothing for veto" \
  '! grep -qiE "$VETO_ASK" "$TASK_BREAKDOWN" "$VERIFICATION_SETUP"' \
  "$(grep -iE "$VETO_ASK" "$TASK_BREAKDOWN" "$VERIFICATION_SETUP" | sed "s|$REPO_ROOT/||" | cut -c1-200)"

echo "== JRN-005 test ownership and parallel_with are the agent's call"
check "JRN-005 2.5 states test-to-task assignment, test file placement and shared test files are the agent's call" \
  'has_line "$S25" "assign" "placement" "shared test file" "call|never ask|not ask|without asking"'
check "JRN-005 the agent decides parallel_with from predicted-file overlap" \
  'has_line "$(cat "$TASK_BREAKDOWN")" "parallel_with" "predicted" "decide|your call|agent.s call"'
check "JRN-005 no parallel_with waits for the stakeholder's approval" \
  '! grep -qiE "$APPROVED_PARALLEL" "$TASK_BREAKDOWN"' "$(grep -oiE "$APPROVED_PARALLEL" "$TASK_BREAKDOWN")"

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
