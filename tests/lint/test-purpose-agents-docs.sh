#!/usr/bin/env bash
# Suite: lint over the agent definitions that write and judge a new test's purpose.
# Covers: JRN-006 (spec 00023, agents know the rules): .agents/agents/implementation.md has every tests_added entry carry
#   a purpose, names the three purposes (changed, preserved, fault) in its result block, and says never to weaken a
#   preserved test to make it fail; .agents/agents/review-end-state.md judges each test against its declared purpose and
#   names the three purposes. Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034,SC2329  # check expressions are single-quoted and eval'd on purpose, so shellcheck cannot see what they call or read
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

IMPLEMENTATION=$AGENTS_SRC/agents/implementation.md
END_STATE=$AGENTS_SRC/agents/review-end-state.md
IMPLEMENTATION_REL=${IMPLEMENTATION#"$REPO_ROOT"/}
END_STATE_REL=${END_STATE#"$REPO_ROOT"/}

# has_paragraph TEXT NEEDLE... : true when one line of TEXT holds every NEEDLE. A markdown paragraph or list item is one
# line in these files, so a line is the unit a statement lives in.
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

# lowercase TEXT : TEXT with capitals lowered, so a purpose matches whether the writer capitalises it or not.
lowercase() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

IMPLEMENTATION_TEXT=$(lowercase "$(cat "$IMPLEMENTATION")")
END_STATE_TEXT=$(lowercase "$(cat "$END_STATE")")

echo "== JRN-006 the implementation agent writes a purpose on each test it adds"
check "JRN-006 implementation.md asks for a purpose on the tests_added entries" \
  'has_paragraph "$IMPLEMENTATION_TEXT" "purpose" "tests_added"' "$IMPLEMENTATION_REL"
check "JRN-006 implementation.md names the purposes changed, preserved and fault together" \
  'has_paragraph "$IMPLEMENTATION_TEXT" "purpose" "changed" "preserved" "fault"' "$IMPLEMENTATION_REL"
check "JRN-006 implementation.md says never to weaken a preserved test to make it fail" \
  'has_paragraph "$IMPLEMENTATION_TEXT" "preserved" "never" "weaken"' "$IMPLEMENTATION_REL"

echo "== JRN-006 the end-state lens judges each test by its purpose"
check "JRN-006 review-end-state.md judges a test against its purpose" \
  'has_paragraph "$END_STATE_TEXT" "test" "purpose"' "$END_STATE_REL"
check "JRN-006 review-end-state.md names the purposes changed, preserved and fault together" \
  'has_paragraph "$END_STATE_TEXT" "changed" "preserved" "fault"' "$END_STATE_REL"

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
