#!/usr/bin/env bash
# Suite: lint over who writes a target's Depends on and where its Baseline goes, in feature-workflow: verification-setup
#   1.1 and 1.2, the Targets table of assets/verification-plan.md, sign-off 5.4, the "Targets vs measured" table of
#   assets/report.md, implementation-waves 3.16 and task-breakdown 2.5.
# Covers: Spec 00025: JRN-006 1.1 step 2 writes each Targets row with its Depends on (or `none`) before the preflight, the
#   `depends` bullet keeps the row's command, 1.2 runs the preflight again for rows its harness supplies, the template says
#   only Baseline comes from the preflight and its Targets rule names Baseline and Depends on, and 1.1 and the template give
#   the Depends on list as a command, script, file or service; JRN-007 5.4 copies Baseline and Command into "Targets vs
#   measured", which has a Baseline column; JRN-008 3.16 names the `mode: preflight` launch header when it runs the
#   preflight again, and 2.5 asks the task to run the row's command, never to run the preflight. Edge and negative
#   cases: step 2 keeps task ids out of Depends on, no 1.1 result bullet writes Depends on, a Baseline first read by a
#   later rerun names its step, and 5.4 takes Baseline from the plan's Targets rows, not the preflight file. Reads the
#   repo only.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

VSETUP=$FW_SKILL/modules/verification-setup.md
PLAN_TEMPLATE=$FW_SKILL/assets/verification-plan.md
REPORT_TEMPLATE=$FW_SKILL/assets/report.md

SETUP_11=$(md_section "$VSETUP" "1.1 ")
SETUP_12=$(md_section "$VSETUP" "1.2 ")
FILL_TARGETS_STEP=$(awk '/^2\. /{ in_step = 1 } /^3\. /{ in_step = 0 } in_step' <<<"$SETUP_11")
DEPENDS_BULLET=$(grep -E '^ *- `depends`' <<<"$SETUP_11")
RESULT_BULLETS=$(grep -E '^ *- `(baseline|runnable|depends|not_runnable)`' <<<"$SETUP_11")
TEMPLATE_TEXT=$(cat "$PLAN_TEMPLATE")
TEMPLATE_TARGETS=$(md_section "$PLAN_TEMPLATE" "Targets")
SIGNOFF_54=$(md_section "$FW_SKILL/modules/sign-off.md" "5.4 ")
REPORT_TARGETS_HEADER=$(md_section "$REPORT_TEMPLATE" "Targets vs measured" | grep -m 1 '^| *Target')
MERGE_316=$(md_section "$FW_SKILL/modules/implementation-waves.md" "3.16 ")
BREAKDOWN_25=$(md_section "$FW_SKILL/modules/task-breakdown.md" "2.5 ")

KEEPS_COMMAND='(keep|keeps|kept)( its| the)?( row.s)? command|command (stays|is kept|remains|unchanged)'
DEPENDS_ON_FROM_PREFLIGHT='Depends on (come|comes) from|Depends on[^.;,]* from the (1\.1 )?preflight'
FULL_DEPENDS_LIST='command, script, file,? or service'
SHORT_DEPENDS_LIST='command, script,? or service'
WRITES_DEPENDS_ON='(in|into) Depends on|Depends on `none`'
RUN_ROW_COMMAND='row.s command|command (of|for) (target|the row|that row)|run (its|the|that) (row.s )?command'

echo "== JRN-006 Depends on is written with the row, before the preflight"
check "JRN-006 1.1 step 2 asks for each row's Depends on, or none, when the row is written" \
  'has_line "$FILL_TARGETS_STEP" "Depends on" "none"'
check "JRN-006 the depends bullet of 1.1 keeps the row's command" 'has_line "$DEPENDS_BULLET" "$KEEPS_COMMAND"' "$DEPENDS_BULLET"
check "JRN-006 1.2 runs the preflight again for the rows whose Depends on its harness supplies" \
  'has_line "$SETUP_12" "preflight" "again|re-?run|relaunch" "Depends on|suppl"'
check "JRN-006 the Targets template says Baseline comes from the preflight and no line says Depends on does" \
  'has_line "$TEMPLATE_TARGETS" "<!--" "Baseline" "preflight" && ! has_line "$TEMPLATE_TEXT" "$DEPENDS_ON_FROM_PREFLIGHT"' \
  "$(grep -iE "$DEPENDS_ON_FROM_PREFLIGHT" "$PLAN_TEMPLATE" | cut -c1-200)"
check "JRN-006 the template's Targets rule names Baseline and Depends on" \
  'has_line "$TEMPLATE_TEXT" "^ *- Targets:" "Baseline" "Depends on"'
check "JRN-006 1.1 gives the Depends on list as a command, script, file or service" \
  'has_line "$SETUP_11" "$FULL_DEPENDS_LIST" && ! has_line "$SETUP_11" "$SHORT_DEPENDS_LIST"'
check "JRN-006 the Targets template gives the Depends on list as a command, script, file or service" \
  'has_line "$TEMPLATE_TARGETS" "$FULL_DEPENDS_LIST" && ! has_line "$TEMPLATE_TARGETS" "$SHORT_DEPENDS_LIST"'

echo "== JRN-007 the report shows Baseline"
check "JRN-007 5.4 copies Baseline and Command into Targets vs measured" \
  'has_line "$SIGNOFF_54" "Targets vs measured" "Baseline" "command"'
check "JRN-007 the report's Targets vs measured table has a Baseline column" \
  'grep -qE "\| *Baseline[^|]*\|" <<<"$REPORT_TARGETS_HEADER"' "$REPORT_TARGETS_HEADER"

echo "== JRN-008 the 3.16 relaunch and the 2.5 criterion"
check "JRN-008 3.16 names the mode: preflight launch header when it checks dependent targets" \
  'has_line "$MERGE_316" "depend" "preflight" "mode: preflight|launch header"'
check "JRN-008 2.5 asks the supplying task to run the row's command, never to run the preflight" \
  'has_line "$BREAKDOWN_25" "Depends on" "$RUN_ROW_COMMAND" &&
   ! has_line "$BREAKDOWN_25" "run the preflight" && ! has_line "$BREAKDOWN_25" "target T[0-9]"' \
  "$(grep -iE "run the preflight" <<<"$BREAKDOWN_25" | cut -c1-200)"

echo "== edge and negative cases"
check "1.1 step 2 keeps task ids out of Depends on, since tasks exist only from 2.5" \
  'has_line "$FILL_TARGETS_STEP" "Depends on" "task id"'
check "no 1.1 result bullet writes Depends on: only Baseline comes from the preflight" \
  '[ -n "$RESULT_BULLETS" ] && ! has_line "$RESULT_BULLETS" "$WRITES_DEPENDS_ON"' \
  "$(grep -iE "$WRITES_DEPENDS_ON" <<<"$RESULT_BULLETS" | cut -c1-200)"
check "1.1 says a Baseline first read by a rerun names its step, such as (3.16)" \
  'has_line "$SETUP_11" "Baseline" "\(3\.16\)"'
check "5.4 takes Baseline from the Targets rows of verification-plan.md, never from the preflight file" \
  'has_line "$SIGNOFF_54" "Baseline" "verification-plan" && ! has_line "$SIGNOFF_54" "targets-preflight"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
