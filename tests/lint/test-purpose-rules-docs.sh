#!/usr/bin/env bash
# Suite: lint over the feature-workflow step files that judge a new test by its purpose and build a suite only for the
#   surface that needs it.
# Covers: JRN-002 (spec 00023, 1.4 judges by purpose): the 1.4 section of modules/verification-setup.md says a changed
#   test must fail on an assertion and reopens its task when it passes on the old code, a preserved test must pass and is
#   never weakened to fail, and fault tests are left to 3.11; no line of the file still requires every new test, every
#   journey test or every test the tasks added to fail, or keeps the "(always)" blanket fault run; every 1.4 record path
#   under artifacts/phase-1-known-bad/ is the absolute `<spec checkout>/.workflow/specs/NNN-slug/...` path.
#   JRN-003 (fault check from a green control): the 3.10-3.11 section of modules/implementation-finish.md runs each fault
#   journey as a control run, then a perturbed run, in that order, the control run passing and the perturbed run showing
#   the declared outcome. JRN-004 (browser suite only when needed): verification-setup's 1.3 ties the browser suite to
#   journeys whose Surface is browser, asks no longer for one test per journey or for the fault switch 1.4 used, and the
#   Phase 1 done line no longer requires a browser suite; the 3.13 section of modules/implementation-waves.md reads the
#   journeys' surfaces and no longer says both suites always exist on the full path; the Tests in tasks rule ties the
#   browser suite to a browser Surface. Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034,SC2329  # check expressions are single-quoted and eval'd on purpose, so shellcheck cannot see what they call or read
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

MODULES_DIR=$FW_SKILL/modules
SETUP=$MODULES_DIR/verification-setup.md
FINISH=$MODULES_DIR/implementation-finish.md
WAVES=$MODULES_DIR/implementation-waves.md
SETUP_REL=${SETUP#"$REPO_ROOT"/}
FINISH_REL=${FINISH#"$REPO_ROOT"/}
WAVES_REL=${WAVES#"$REPO_ROOT"/}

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

# has_in_order TEXT FIRST SECOND : true when one line of TEXT holds FIRST and, after it, SECOND.
has_in_order() {
  local text=$1 first=$2 second=$3 line
  while IFS= read -r line; do
    case "$line" in *"$first"*"$second"*) return 0 ;; esac
  done <<<"$text"
  return 1
}

# line_numbers_with PHRASE FILE : the numbers of the lines of FILE holding PHRASE, read as plain text, on one line.
line_numbers_with() { grep -nF -- "$1" "$2" | cut -d: -f1 | paste -sd ' ' -; }

# lowercase TEXT : TEXT with capitals lowered, so a purpose or surface matches whether the writer capitalises it or not.
lowercase() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

SETUP_TEXT=$(cat "$SETUP")
SETUP_1_3=$(section "$SETUP" "1.3 ")
SETUP_1_4=$(lowercase "$(section "$SETUP" "1.4 ")")
TESTS_IN_TASKS=$(lowercase "$(section "$SETUP" "Tests in tasks")")
FINISH_3_11=$(lowercase "$(section "$FINISH" "3.10")")
WAVES_3_13=$(section "$WAVES" "3.13 ")

# The 1.4 runs happen in a scratch worktree that is removed afterwards, so a relative record path loses the records.
KNOWN_BAD_ABSOLUTE='<spec checkout>/.workflow/specs/NNN-slug/artifacts/phase-1-known-bad'
relative_known_bad_lines=$(grep -n 'artifacts/phase-1-known-bad' "$SETUP" | sed "s|$KNOWN_BAD_ABSOLUTE||g" |
  grep 'artifacts/phase-1-known-bad' | cut -d: -f1 | paste -sd ' ' -)

echo "== JRN-002 1.4 judges each new test by its purpose"
check "JRN-002 verification-setup.md has a 1.4 section" '[ -n "$SETUP_1_4" ]' "$SETUP_REL"
check "JRN-002 1.4 says a changed test must fail on an assertion" \
  'has_paragraph "$SETUP_1_4" "changed" "fail" "assertion"' "$SETUP_REL 1.4"
check "JRN-002 1.4 says a changed test that passes on the old code reopens its task" \
  'has_paragraph "$SETUP_1_4" "changed" "reopen"' "$SETUP_REL 1.4"
check "JRN-002 1.4 says a preserved test must pass" \
  'has_paragraph "$SETUP_1_4" "preserved" "pass"' "$SETUP_REL 1.4"
check "JRN-002 1.4 says a preserved test is never weakened to make it fail" \
  'has_paragraph "$SETUP_1_4" "preserved" "never" "weaken"' "$SETUP_REL 1.4"
check "JRN-002 1.4 leaves fault tests to the 3.11 check" \
  'has_paragraph "$SETUP_1_4" "fault" "3.11"' "$SETUP_REL 1.4"

echo "== JRN-002 the blanket must-fail rules are gone"
eq "JRN-002 no line of verification-setup.md requires every journey test to fail" \
  "$(line_numbers_with 'every journey test fails' "$SETUP")" ""
eq "JRN-002 no line of verification-setup.md keeps the fault run that always runs" \
  "$(line_numbers_with 'fault for the browser suite (always)' "$SETUP")" ""
eq "JRN-002 no line of verification-setup.md requires every new test to fail" \
  "$(line_numbers_with 'every new test fail' "$SETUP")" ""
eq "JRN-002 no line of verification-setup.md requires every test the tasks added to fail" \
  "$(line_numbers_with 'every test the tasks added fails' "$SETUP")" ""

echo "== JRN-002 the 1.4 record paths are absolute spec-checkout paths"
eq "JRN-002 every artifacts/phase-1-known-bad path in verification-setup.md starts at <spec checkout>" \
  "$relative_known_bad_lines" ""

echo "== JRN-003 3.11 checks each fault journey from a green control"
check "JRN-003 implementation-finish.md has a 3.10-3.11 section" '[ -n "$FINISH_3_11" ]' "$FINISH_REL"
check "JRN-003 3.11 runs each fault journey as a control run" \
  'has_paragraph "$FINISH_3_11" "fault" "control run"' "$FINISH_REL 3.10-3.11"
check "JRN-003 3.11 runs the control run before the perturbed run" \
  'has_in_order "$FINISH_3_11" "control run" "perturbed run"' "$FINISH_REL 3.10-3.11"
check "JRN-003 3.11 passes the control run only when it is green" \
  'has_paragraph "$FINISH_3_11" "control run" "pass"' "$FINISH_REL 3.10-3.11"
check "JRN-003 3.11 passes the perturbed run when it shows the journey's declared outcome" \
  'has_paragraph "$FINISH_3_11" "perturbed run" "outcome"' "$FINISH_REL 3.10-3.11"

echo "== JRN-004 a browser suite only for browser journeys"
check "JRN-004 verification-setup.md has a 1.3 section" '[ -n "$SETUP_1_3" ]' "$SETUP_REL"
check "JRN-004 1.3 builds the browser suite for journeys whose Surface is browser" \
  'has_paragraph "$(lowercase "$SETUP_1_3")" "surface" "browser"' "$SETUP_REL 1.3"
check "JRN-004 1.3 no longer asks for one test per journey" \
  '! has_paragraph "$SETUP_1_3" "one test per journey"' "$SETUP_REL 1.3"
eq "JRN-004 no line of verification-setup.md asks for the fault switch 1.4 used" \
  "$(line_numbers_with 'the fault switch 1.4 uses' "$SETUP")" ""
eq "JRN-004 the Phase 1 done line no longer requires a browser suite for every spec" \
  "$(line_numbers_with 'the harness and the browser suite are merged into the spec branch' "$SETUP")" ""
check "JRN-004 the Tests in tasks rule ties the browser suite to a browser Surface" \
  'has_paragraph "$TESTS_IN_TASKS" "surface" "browser"' "$SETUP_REL Tests in tasks"
check "JRN-004 implementation-waves.md has a 3.13 section" '[ -n "$WAVES_3_13" ]' "$WAVES_REL"
check "JRN-004 3.13 reads the journeys' surfaces" \
  'has_paragraph "$(lowercase "$WAVES_3_13")" "surface"' "$WAVES_REL 3.13"
check "JRN-004 3.13 no longer says both suites always exist on the full path" \
  '! has_paragraph "$WAVES_3_13" "On the full path both do"' "$WAVES_REL 3.13"

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
