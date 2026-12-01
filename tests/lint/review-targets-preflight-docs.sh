#!/usr/bin/env bash
# Suite: lint over the preflight mode of the review-targets agent definition: .agents/agents/review-targets.md.
# Covers: Spec 00025: JRN-004 review-targets.md has a preflight section and takes `mode: preflight`, names prerequisites
#   and the output format, reads the Depends on column, names the results runnable, baseline, depends and not_runnable,
#   writes artifacts/targets-preflight/review-targets.yaml, starts services itself through `rules-setting.sh services_up`,
#   and no longer says the 3.9 gate has run services_up or tells the lens to start no service. Reads the repo only.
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

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
