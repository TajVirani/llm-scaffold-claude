#!/usr/bin/env bash
# Suite: lint over the target preflight text: verification-setup 1.1, the review-targets agent definition, the Targets table
#   of assets/verification-plan.md and implementation-waves 3.16.
# Covers: Spec 00025: JRN-001 the 1.1 section launches review-targets with `mode: preflight`, fixes a failing target command
#   and runs the preflight again, and gives a row that still cannot run its reason, all before 1.2; JRN-004 review-targets.md
#   has a preflight section and takes `mode: preflight`, names prerequisites and the output format, reads the Depends on
#   column, names the results runnable, baseline, depends and not_runnable, writes
#   artifacts/targets-preflight/review-targets.yaml, starts services itself through `rules-setting.sh services_up`, and no
#   longer says the 3.9 gate has run services_up or tells the lens to start no service; JRN-005 the Targets template header
#   has Baseline and Depends on columns, and 3.16 runs the first check of a target whose dependency now exists.
#   Reads the repo only.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

VSETUP=$FW_SKILL/modules/verification-setup.md
TARGETS_AGENT=$AGENTS_SRC/agents/review-targets.md
PLAN_TEMPLATE=$FW_SKILL/assets/verification-plan.md
WAVES=$FW_SKILL/modules/implementation-waves.md

SETUP_11=$(md_section "$VSETUP" "1.1 ")
AGENT_TEXT=$(cat "$TARGETS_AGENT")
TARGETS_HEADER=$(md_section "$PLAN_TEMPLATE" "Targets" | grep -m 1 '^| *Target')
MERGE_316=$(md_section "$WAVES" "3.16 ")

CANNOT_RUN="(cannot|can't|does not|doesn't|will not|won't) (yet )?run|not_runnable"
RERUN='again|re-?run|relaunch'

echo "== JRN-001 1.1 runs the preflight"
check "JRN-001 1.1 launches review-targets with mode: preflight" \
  'grep -q "review-targets" <<<"$SETUP_11" && grep -q "mode: preflight" <<<"$SETUP_11"'
check "JRN-001 1.1 fixes a failing target command and runs the preflight again" \
  'has_line "$SETUP_11" "preflight" "fix" "$RERUN"'
check "JRN-001 1.1 gives a target that still cannot run its reason" 'has_line "$SETUP_11" "$CANNOT_RUN" "reason"'

echo "== JRN-004 review-targets knows the preflight"
check "JRN-004 review-targets has a preflight section" 'grep -qiE "^#+ .*preflight" "$TARGETS_AGENT"'
check "JRN-004 review-targets takes a launch with mode: preflight" 'grep -q "mode: preflight" "$TARGETS_AGENT"'
check "JRN-004 review-targets checks a target's prerequisites and output format" \
  'has_line "$AGENT_TEXT" "prerequisite" && has_line "$AGENT_TEXT" "format"'
check "JRN-004 review-targets reads the Depends on column" 'grep -q "Depends on" "$TARGETS_AGENT"'
for result in runnable baseline depends not_runnable; do
  check "JRN-004 review-targets names the preflight result $result" \
    'grep -qE "(\`$result\`|result: $result)" "$TARGETS_AGENT"'
done
check "JRN-004 review-targets writes artifacts/targets-preflight/review-targets.yaml" \
  'grep -qF "artifacts/targets-preflight/review-targets.yaml" "$TARGETS_AGENT"'
check "JRN-004 review-targets starts services itself through rules-setting.sh services_up" \
  'grep -q "rules-setting\.sh services_up" "$TARGETS_AGENT"'
check "JRN-004 review-targets no longer says the 3.9 gate has run services_up" \
  '! grep -qiE "(3\.9|wave gate)\)? (has|have) (already )?(run|started)" "$TARGETS_AGENT"' \
  "$(grep -niE "(3\.9|wave gate)\)? (has|have) (already )?(run|started)" "$TARGETS_AGENT" | cut -c1-200)"
check "JRN-004 review-targets no longer tells the lens to start no service" '! grep -q "Start no service yourself" "$TARGETS_AGENT"'

echo "== JRN-005 Targets template and the wave merge"
check "JRN-005 the Targets table header has a Baseline column" 'grep -qE "\| *Baseline[^|]*\|" <<<"$TARGETS_HEADER"' "$TARGETS_HEADER"
check "JRN-005 the Targets table header has a Depends on column" 'grep -qE "\| *Depends on[^|]*\|" <<<"$TARGETS_HEADER"' "$TARGETS_HEADER"
check "JRN-005 3.16 runs the first check of a target whose dependency now exists" \
  'has_line "$MERGE_316" "depend" "target|preflight"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
