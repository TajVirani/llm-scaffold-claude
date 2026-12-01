#!/usr/bin/env bash
# Suite: lint over the project-setup docs and the README lines that describe `serve`, `services_up` and the review-targets
#   agent: project-setup modules/profiles.md and modules/files.md, the profile TEMPLATE.md and the e2e-browser example
#   profile, the rules.md template, and README.md.
# Covers: Spec 00025: JRN-009 the `serve` descriptions in profiles.md, TEMPLATE.md and the e2e-browser example say the
#   target preflight uses `serve` too; files.md and the rules.md template say review-targets runs `services_up` too;
#   README.md lists review-targets as also running the target preflight and names it among the `services_up` runners.
#   Reads the repo only.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

SETUP_SKILL=$AGENTS_SRC/skills/project-setup
PROFILES_MODULE=$SETUP_SKILL/modules/profiles.md
PROFILE_TEMPLATE=$SETUP_SKILL/assets/profiles/TEMPLATE.md
E2E_EXAMPLE_PROFILE=$SETUP_SKILL/assets/profiles/examples/e2e-browser.md
FILES_MODULE=$SETUP_SKILL/modules/files.md
RULES_TEMPLATE=$SETUP_SKILL/assets/docs/rules.md
README=$REPO_ROOT/README.md

SERVE_LINE_PROFILES=$(grep -E '^- \*\*`serve` and `serve_ready`\*\*' "$PROFILES_MODULE")
SERVE_LINE_TEMPLATE=$(grep -E '^serve:' "$PROFILE_TEMPLATE")
SERVE_LINE_E2E_EXAMPLE=$(grep -E '^serve:' "$E2E_EXAMPLE_PROFILE")
SERVICES_UP_STEP=$(grep -E '^[0-9]+\. \*\*`services_up`\*\*' "$FILES_MODULE")
# The rules.md template describes each setting in a comment that wraps over several lines, so the services_up entry is
# joined into one line before a phrase is looked for in it.
SERVICES_UP_SETTING=$(awk '/^# services_up:/{ in_entry = 1 } /^# services_down:/{ in_entry = 0 } in_entry' "$RULES_TEMPLATE" | tr '\n' ' ')
README_AGENT_ENTRY=$(grep -E '^- .*`review-targets`' "$README")
README_SERVICES_UP=$(grep -E '^- `services_up`' "$README")

echo "== JRN-009 the serve descriptions name the preflight"
check "JRN-009 project-setup profiles.md says the preflight uses serve too" \
  'has_line "$SERVE_LINE_PROFILES" "review-targets" "preflight"' "$SERVE_LINE_PROFILES"
check "JRN-009 the profile TEMPLATE.md serve comment says the preflight uses it too" \
  'has_line "$SERVE_LINE_TEMPLATE" "review-targets" "preflight"' "$SERVE_LINE_TEMPLATE"
check "JRN-009 the e2e-browser example profile's serve comment says the preflight uses it too" \
  'has_line "$SERVE_LINE_E2E_EXAMPLE" "review-targets" "preflight"' "$SERVE_LINE_E2E_EXAMPLE"

echo "== JRN-009 review-targets is named as a services_up runner"
check "JRN-009 project-setup files.md says review-targets runs services_up too" \
  'has_line "$SERVICES_UP_STEP" "review-targets"' "$SERVICES_UP_STEP"
check "JRN-009 the rules.md template says review-targets runs services_up too" \
  'grep -q "review-targets" <<<"$SERVICES_UP_SETTING"' "$SERVICES_UP_SETTING"

echo "== JRN-009 README names review-targets for the preflight and services_up"
check "JRN-009 README lists review-targets as also running the target preflight" \
  'has_line "$README_AGENT_ENTRY" "preflight"' "$README_AGENT_ENTRY"
check "JRN-009 README names review-targets among the services_up runners" \
  'has_line "$README_SERVICES_UP" "review-targets"' "$README_SERVICES_UP"

echo "== JRN-009 the services_up descriptions add review-targets without losing what was there"
# A line of the settings template's services_up entry without its leading '#' would turn into a live setting in every
# new project's rules file, so every line of the entry must stay a comment.
SERVICES_UP_UNCOMMENTED=$(awk '/^# services_up:/{ in_entry = 1 } /^# services_down:/{ in_entry = 0 } in_entry' "$RULES_TEMPLATE" \
  | grep -vE '^ *#' || true)
check "JRN-009 every line of the rules.md template's services_up entry stays a comment" \
  '[ -z "$SERVICES_UP_UNCOMMENTED" ]' "$SERVICES_UP_UNCOMMENTED"
check "JRN-009 the rules.md template still says the toolchain run starts services_up" \
  'grep -qiE "before a test or e2e toolchain key" <<<"$SERVICES_UP_SETTING"' "$SERVICES_UP_SETTING"
check "JRN-009 README still names the toolchain run as a services_up runner" \
  'has_line "$README_SERVICES_UP" "run-toolchain\.sh"' "$README_SERVICES_UP"

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
