#!/usr/bin/env bash
# Suite: lint over the feature-workflow scripts and references that name the target preflight or the callers of
#   `services_up`: the header blocks of scripts/rules-setting.sh and scripts/check-review-findings.sh, the review-targets
#   entry of scripts/resolve-launch.sh, references/launching.md and the header of scripts/run-toolchain.sh.
# Covers: Spec 00025: JRN-009 rules-setting.sh names review-targets as a direct caller of `services_up` and names 3.16 for
#   the preflight; the `mode: preflight` launch shape of resolve-launch.sh names 3.16 in its `when`; check-review-findings.sh
#   names 3.16; launching.md names 3.16 beside 1.1 in the `--mode preflight` note and in the preflight task-name row; the
#   run-toolchain.sh note on `serve` and `serve_ready` names the preflight. Negative and edge cases: rules-setting.sh no longer
#   credits run-toolchain.sh with the review-targets use of `services_up`, and each place that gains 3.16 keeps naming 1.1
#   (and the services_up row 4.3). Reads the repo only.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

SCRIPTS=$FW_SKILL/scripts

# script_header FILE : the comment block at the top of a script, up to its first line that is not a comment.
script_header() {
  awk 'NR > 1 && !/^#/ { exit } { print }' "$1"
}

RULES_SETTING_HEADER=$(script_header "$SCRIPTS/rules-setting.sh")
# Header entries wrap over several comment lines, so each is joined into one line before a phrase is looked for in it.
SERVICES_UP_ENTRY=$(awk '/^#   services_up /{ in_entry = 1 } /^#   services_down /{ in_entry = 0 } in_entry' <<<"$RULES_SETTING_HEADER" | tr '\n' ' ')
CALLED_BY_ENTRY=$(awk '/^# Called by:/{ in_entry = 1 } /^# Notes:/{ in_entry = 0 } in_entry' <<<"$RULES_SETTING_HEADER" | tr '\n' ' ')
FINDINGS_HEADER=$(script_header "$SCRIPTS/check-review-findings.sh")
RESOLVE_LAUNCH_TEXT=$(cat "$SCRIPTS/resolve-launch.sh")
LAUNCHING_TEXT=$(cat "$FW_SKILL/references/launching.md")
RUN_TOOLCHAIN_HEADER=$(script_header "$SCRIPTS/run-toolchain.sh")

echo "== JRN-009 rules-setting.sh names review-targets and 3.16"
check "JRN-009 rules-setting.sh names review-targets as a direct caller of services_up" \
  'grep -qE "agents/review-targets\.md|review-targets[^()]{0,40}\(services_up" <<<"$CALLED_BY_ENTRY"' "$CALLED_BY_ENTRY"
check "JRN-009 rules-setting.sh names 3.16 where it names the preflight's use of services_up" \
  'grep -q "3\.16" <<<"$SERVICES_UP_ENTRY" || grep -qE "review-targets[^;]*3\.16" <<<"$CALLED_BY_ENTRY"' "$SERVICES_UP_ENTRY"

echo "== JRN-009 the launch and the result check name 3.16"
check "JRN-009 the mode: preflight shape of resolve-launch.sh names 3.16 in its when" \
  'has_line "$RESOLVE_LAUNCH_TEXT" "\"when\": \"[^\"]*(preflight[^\"]*3\.16|3\.16[^\"]*preflight)"' \
  "$(grep -F '"mode": "preflight"' "$SCRIPTS/resolve-launch.sh" | cut -c1-200)"
check "JRN-009 the check-review-findings.sh header names 3.16 for the preflight file" 'grep -q "3\.16" <<<"$FINDINGS_HEADER"'
check "JRN-009 launching.md names 3.16 in the --mode preflight note" \
  'has_line "$LAUNCHING_TEXT" "--mode preflight" "3\.16"' "$(grep -F -- "--mode preflight" "$FW_SKILL/references/launching.md" | cut -c1-200)"
check "JRN-009 launching.md names 3.16 in the preflight task-name row" \
  'has_line "$LAUNCHING_TEXT" "s<NNN>_review_targets_preflight" "3\.16"' \
  "$(grep -F "s<NNN>_review_targets_preflight" "$FW_SKILL/references/launching.md" | cut -c1-200)"

echo "== JRN-009 run-toolchain.sh says the preflight uses serve"
check "JRN-009 the run-toolchain.sh note on serve and serve_ready names the preflight" \
  'has_line "$RUN_TOOLCHAIN_HEADER" "serve_ready" "review-targets" "preflight"' \
  "$(grep -F "serve_ready" <<<"$RUN_TOOLCHAIN_HEADER" | cut -c1-200)"

echo "== JRN-009 negative and edge cases: run-toolchain.sh is not credited with review-targets, and 1.1 stays beside 3.16"
RUN_TOOLCHAIN_CALLER=$(grep -oE 'scripts/run-toolchain\.sh[ #]*\([^)]*\)' <<<"$CALLED_BY_ENTRY")
check "JRN-009 rules-setting.sh credits run-toolchain.sh with services_up for the toolchain run only, not for review-targets" \
  '[[ -n "$RUN_TOOLCHAIN_CALLER" ]] && ! grep -q "review-targets" <<<"$RUN_TOOLCHAIN_CALLER"' "$RUN_TOOLCHAIN_CALLER"
check "JRN-009 rules-setting.sh services_up row still names the lens at 4.3 and the preflight at 1.1 beside 3.16" \
  'grep -q "4\.3" <<<"$SERVICES_UP_ENTRY" && grep -q "1\.1" <<<"$SERVICES_UP_ENTRY" && grep -q "3\.16" <<<"$SERVICES_UP_ENTRY"' "$SERVICES_UP_ENTRY"
check "JRN-009 the mode: preflight when of resolve-launch.sh keeps 1.1 beside 3.16" \
  'has_line "$RESOLVE_LAUNCH_TEXT" "\"when\": \"[^\"]*1\.1[^\"]*3\.16[^\"]*\", \"required\": \[\"spec_dir\", \"mode\"\]"'
check "JRN-009 the check-review-findings.sh Called by line names the preflight at 1.1 and 3.16" \
  'has_line "$FINDINGS_HEADER" "^# Called by:" "1\.1" "3\.16"' "$(grep -F "# Called by:" <<<"$FINDINGS_HEADER")"
check "JRN-009 launching.md keeps 1.1 beside 3.16 in the --mode preflight note" \
  'has_line "$LAUNCHING_TEXT" "--mode preflight" "1\.1" "3\.16"'
check "JRN-009 launching.md keeps 1.1 beside 3.16 in the preflight task-name row" \
  'has_line "$LAUNCHING_TEXT" "s<NNN>_review_targets_preflight" "1\.1" "3\.16"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
