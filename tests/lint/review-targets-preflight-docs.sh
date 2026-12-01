#!/usr/bin/env bash
# Suite: lint over the preflight mode of the review-targets agent definition: .agents/agents/review-targets.md.
# Covers: Spec 00025: JRN-004 review-targets.md has a preflight section and takes `mode: preflight`, names prerequisites
#   and the output format, reads the Depends on column, names the results runnable, baseline, depends and not_runnable,
#   writes artifacts/targets-preflight/review-targets.yaml, starts services itself through `rules-setting.sh services_up`,
#   and no longer says the 3.9 gate has run services_up or tells the lens to start no service. Also, in its Preflight section:
#   no findings and no pass or fail result, a services_up failure or a build that is not ready makes rows not_runnable
#   with the reason and never fails the spec, and a task line that names targets checks only those rows and copies the
#   others unchanged. Reads the repo only.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

TARGETS_AGENT=$AGENTS_SRC/agents/review-targets.md
AGENT_TEXT=$(cat "$TARGETS_AGENT")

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

echo "== the preflight records, never judges, and checks only the rows it is given"
PREFLIGHT=$(md_section "$TARGETS_AGENT" "Preflight")
check "the preflight writes no findings" \
  'has_line "$PREFLIGHT" "no findings" && grep -q "^findings: \[\]" <<<"$PREFLIGHT"'
check "the preflight gives no pass or fail result and compares nothing with a threshold" \
  '[ -n "$PREFLIGHT" ] && ! grep -qE "result: (pass|fail|not_measurable)\b" <<<"$PREFLIGHT" && has_line "$PREFLIGHT" "compare nothing" "threshold"'
check "a services_up failure or a build that is not ready makes the remaining rows not_runnable with the reason" \
  'has_line "$PREFLIGHT" "services_up" "not ready" "not_runnable"'
check "the preflight never fails the spec and grades nothing" \
  'has_line "$PREFLIGHT" "never fails the spec" && ! grep -qi "severity" <<<"$PREFLIGHT"'
check "a task line that names targets checks only those rows and copies the others unchanged" \
  'has_line "$PREFLIGHT" "task line names targets" "only those rows" "unchanged"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
