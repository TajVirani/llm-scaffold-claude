#!/usr/bin/env bash
# Suite: lint over the target preflight text in feature-workflow: verification-setup 1.1, the Targets table of
#   assets/verification-plan.md and implementation-waves 3.16.
# Covers: Spec 00025: JRN-001 the 1.1 section launches review-targets with `mode: preflight`, fixes a failing target command
#   and runs the preflight again, and gives a row that still cannot run its reason, all before 1.2; JRN-005 the Targets
#   template header has Baseline and Depends on columns, and 3.16 runs the first check of a target whose dependency now
#   exists. Also: 1.1 says a preflight never blocks the spec and blocks it nowhere, 1.1 and 3.16 never let review reuse
#   the preflight result in place of the 4.3 measurement, 1.1 copies rather than renames the earlier preflight file before
#   a rerun, and 2.5 names a target row by its Depends on, not a task id.
#   Reads the repo only.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

VSETUP=$FW_SKILL/modules/verification-setup.md
PLAN_TEMPLATE=$FW_SKILL/assets/verification-plan.md
WAVES=$FW_SKILL/modules/implementation-waves.md

SETUP_11=$(md_section "$VSETUP" "1.1 ")
TARGETS_HEADER=$(md_section "$PLAN_TEMPLATE" "Targets" | grep -m 1 '^| *Target')
MERGE_316=$(md_section "$WAVES" "3.16 ")
BREAKDOWN_25=$(md_section "$FW_SKILL/modules/task-breakdown.md" "2.5 ")

CANNOT_RUN="(cannot|can't|does not|doesn't|will not|won't) (yet )?run|not_runnable"
RERUN='again|re-?run|relaunch'

echo "== JRN-001 1.1 runs the preflight"
check "JRN-001 1.1 launches review-targets with mode: preflight" \
  'grep -q "review-targets" <<<"$SETUP_11" && grep -q "mode: preflight" <<<"$SETUP_11"'
check "JRN-001 1.1 fixes a failing target command and runs the preflight again" \
  'has_line "$SETUP_11" "preflight" "fix" "$RERUN"'
check "JRN-001 1.1 gives a target that still cannot run its reason" 'has_line "$SETUP_11" "$CANNOT_RUN" "reason"'
check "1.1 copies, never renames, the earlier preflight file before a rerun, so a rerun naming rows can copy the rest" \
  'has_line "$SETUP_11" "$RERUN" "cop(y|ies)" "review-targets-r<k>" &&
   ! has_line "$SETUP_11" "renam(e|es|ing) the earlier (preflight )?file"'

echo "== JRN-005 Targets template and the wave merge"
check "JRN-005 the Targets table header has a Baseline column" 'grep -qE "\| *Baseline[^|]*\|" <<<"$TARGETS_HEADER"' "$TARGETS_HEADER"
check "JRN-005 the Targets table header has a Depends on column" 'grep -qE "\| *Depends on[^|]*\|" <<<"$TARGETS_HEADER"' "$TARGETS_HEADER"
check "JRN-005 3.16 runs the first check of a target whose dependency now exists" \
  'has_line "$MERGE_316" "depend" "target|preflight"'

echo "== the preflight never blocks the spec and never stands in for the 4.3 measurement"
check "1.1 says a preflight never blocks the spec" 'has_line "$SETUP_11" "preflight" "never blocks"'
check "1.1 blocks the spec nowhere" '! has_line "$SETUP_11" "status-transition\.sh status" "blocked"'
check "1.1 and 3.16 never let review reuse the preflight result" \
  '! has_line "$SETUP_11" "4\.3|review-triage|review triage|targets lens" "reuse|skip" &&
   ! has_line "$MERGE_316" "4\.3|review-triage|review triage|targets lens" "reuse|skip"'
check "2.5 names the target row by its Depends on, never by a task id" \
  'has_line "$BREAKDOWN_25" "preflight for target <row>" "Depends on" && ! has_line "$BREAKDOWN_25" "preflight for target T"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
