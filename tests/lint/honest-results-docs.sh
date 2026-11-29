#!/usr/bin/env bash
# Suite: lint over the feature-workflow step files that run or read run-toolchain.sh test results.
# Covers: JRN-009 (spec 00022, step files name the outcomes): implementation-setup.md (3.1) captures the baseline with
#   `run-toolchain.sh ... --task-id baseline` into `artifacts/baseline/test-failures.txt`; the 3.5 text of
#   implementation-gates.md and the 3.9 section of implementation-waves.md each name the `expected` and `baseline` outcomes
#   as reported, not failed, and the `empty` and `interrupted` outcomes as failures, each pair in one paragraph; the 5.4
#   section of sign-off.md lists a `baseline` outcome on its Known gaps line; no file of the feature-workflow skill
#   (step files, references, SKILL.md, assets, scripts) mentions `unscoped`; no file of the project-setup or project-standards
#   skill mentions `unscoped`, and the project-setup profile template documents the descriptive keys `test_report` and
#   `reuse_inert`. Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034,SC2329  # check expressions are single-quoted and eval'd on purpose, so shellcheck cannot see what they call or read
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

MODULES_DIR=$FW_SKILL/modules
SETUP=$MODULES_DIR/implementation-setup.md
GATES=$MODULES_DIR/implementation-gates.md
WAVES=$MODULES_DIR/implementation-waves.md
SIGN_OFF=$MODULES_DIR/sign-off.md
SETUP_SKILL=$AGENTS_SRC/skills/project-setup
STANDARDS_SKILL=$AGENTS_SRC/skills/project-standards
PROFILE_TEMPLATE=$SETUP_SKILL/assets/profiles/TEMPLATE.md

# section FILE TITLE_PREFIX : the lines of FILE from the heading whose title starts with TITLE_PREFIX up to the next
# heading of the same or a higher level.
section() {
  awk -v prefix="$2" '
    /^#+ / {
      match($0, /^#+/); level = RLENGTH; title = substr($0, level + 2)
      if (inside && level <= start_level) exit
      if (!inside && index(title, prefix) == 1) { inside = 1; start_level = level }
    }
    inside { print }' "$1"
}

# has_paragraph TEXT NEEDLE... : true when one line of TEXT holds every NEEDLE. A markdown paragraph or list item is one
# line in these step files, so a line is the unit a statement lives in.
has_paragraph() {
  local text=$1 line needle hit
  shift
  while IFS= read -r line; do
    hit=1
    for needle in "$@"; do
      case "$line" in *"$needle"*) ;; *) hit=0 && break ;; esac
    done
    [ "$hit" -eq 1 ] && return 0
  done <<<"$text"
  return 1
}

SETUP_TEXT=$(cat "$SETUP")
GATES_TEXT=$(section "$GATES" "Per-task gates")
WAVES_3_9=$(section "$WAVES" "3.9 ")
SIGN_OFF_5_4=$(section "$SIGN_OFF" "5.4 ")

echo "== 3.1 captures the tests already failing at the implementation base"
check "JRN-009 3.1 runs run-toolchain.sh with --task-id baseline" \
  'has_paragraph "$SETUP_TEXT" "run-toolchain.sh" "--task-id baseline"' "${SETUP#"$REPO_ROOT"/}"
check "JRN-009 3.1 names the baseline list artifacts/baseline/test-failures.txt" \
  'has_paragraph "$SETUP_TEXT" "artifacts/baseline/test-failures.txt"' "${SETUP#"$REPO_ROOT"/}"

echo "== the 3.5 and 3.9 gates report expected and baseline outcomes and fail empty and interrupted ones"
check "JRN-009 the 3.5 gate text holds the gates section" '[ -n "$GATES_TEXT" ]' "${GATES#"$REPO_ROOT"/}"
check "JRN-009 the 3.5 gate text reports the expected and baseline outcomes, not as failures" \
  'has_paragraph "$GATES_TEXT" "\`expected\`" "\`baseline\`" "reported"' "${GATES#"$REPO_ROOT"/}"
check "JRN-009 the 3.5 gate text fails the empty and interrupted outcomes" \
  'has_paragraph "$GATES_TEXT" "\`empty\`" "\`interrupted\`" "fail"' "${GATES#"$REPO_ROOT"/}"
check "JRN-009 implementation-waves.md has a 3.9 section" '[ -n "$WAVES_3_9" ]' "${WAVES#"$REPO_ROOT"/}"
check "JRN-009 the 3.9 gate reports the expected and baseline outcomes, not as failures" \
  'has_paragraph "$WAVES_3_9" "\`expected\`" "\`baseline\`" "reported"' "${WAVES#"$REPO_ROOT"/}"
check "JRN-009 the 3.9 gate fails the empty and interrupted outcomes" \
  'has_paragraph "$WAVES_3_9" "\`empty\`" "\`interrupted\`" "fail"' "${WAVES#"$REPO_ROOT"/}"

echo "== 5.4 lists a baseline outcome as a known gap"
check "JRN-009 sign-off.md has a 5.4 section" '[ -n "$SIGN_OFF_5_4" ]' "${SIGN_OFF#"$REPO_ROOT"/}"
check "JRN-009 the 5.4 Known gaps line lists a baseline outcome" \
  'has_paragraph "$SIGN_OFF_5_4" "**Known gaps**" "baseline"' "${SIGN_OFF#"$REPO_ROOT"/}"

echo "== no feature-workflow file mentions the retired unscoped status"
unscoped_files=$(grep -rl "unscoped" "$FW_SKILL" 2>/dev/null | sed "s|^$REPO_ROOT/||")
eq "JRN-009 no file of the feature-workflow skill mentions unscoped" "$unscoped_files" ""
setup_unscoped_files=$(grep -rl "unscoped" "$SETUP_SKILL" "$STANDARDS_SKILL" 2>/dev/null | sed "s|^$REPO_ROOT/||")
eq "no file of the project-setup or project-standards skill mentions unscoped" "$setup_unscoped_files" ""

echo "== no feature-workflow module says --reuse skips test when only comments and docs changed"
# run-toolchain.sh now reruns test after any change outside the profile's reuse_inert globs, so a step file that still
# promises the old comments-and-docs skip sends the orchestrator to trust a reuse that no longer happens.
stale_skip_lines=$(grep -rn "only comments and docs changed" "$MODULES_DIR" 2>/dev/null | grep "not run" | sed "s|^$REPO_ROOT/||")
eq "no feature-workflow module says test is not run when only comments and docs changed" "$stale_skip_lines" ""

echo "== the profile template documents the descriptive keys test_report and reuse_inert"
check "the profile template documents test_report as the JUnit report path" \
  'grep -q "^# test_report: .*JUnit" "$PROFILE_TEMPLATE"' "${PROFILE_TEMPLATE#"$REPO_ROOT"/}"
check "the profile template documents reuse_inert as the globs whose changes cannot affect test or e2e" \
  'grep -q "^# reuse_inert: .*test or e2e" "$PROFILE_TEMPLATE"' "${PROFILE_TEMPLATE#"$REPO_ROOT"/}"

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
