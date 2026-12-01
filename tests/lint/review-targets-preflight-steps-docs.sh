#!/usr/bin/env bash
# Suite: lint over the steps and inputs of the review-targets preflight: .agents/agents/review-targets.md, its Receives
#   table and its Preflight section.
# Covers: Spec 00025: JRN-008 the Preflight section tells its own steps apart from the Method steps, so none of its lines
#   names step 5 or step 6 without saying whose step it is, and it reads no Baseline, nor does the Receives table say the
#   preflight reads Baseline; JRN-006 a `depends` row keeps its command. Reads the repo only.
# shellcheck disable=SC2016,SC2034  # check expressions are single-quoted and eval'd on purpose, and read variables shellcheck cannot see
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

TARGETS_AGENT=$AGENTS_SRC/agents/review-targets.md
PREFLIGHT=$(md_section "$TARGETS_AGENT" "Preflight")
TARGETS_INPUT_ROW=$(grep -E '^\| *Targets *\|' "$TARGETS_AGENT")

# A step reference is unambiguous when it says whose step it is ("Method step 5") or links the Method heading
# ("[step 5](#5-stop-the-build-always)"); a P-numbered Preflight step ("P5") never matches the digit pattern at all.
STEP_5_OR_6_REFS=$(grep -oiE '\[?((method|preflight) )?steps? [56](\.[0-9])?\]?(\(#[^)]*\))?' <<<"$PREFLIGHT")
BARE_STEP_5_OR_6_REFS=$(grep -viE '^\[?(method|preflight) |\]\(#' <<<"$STEP_5_OR_6_REFS")
BARE_STEP_LINES=$(grep -niE '(^|[^a-z] ?)steps? [56]' <<<"$PREFLIGHT" | grep -viE '(method|preflight) steps? [56]' | cut -c1-200)

KEEPS_COMMAND='(keep|keeps|kept)( its| the)?( row.s)? command|command (stays|is kept|remains|unchanged)'

echo "== JRN-008 the Preflight steps are told apart from the Method steps"
check "JRN-008 no Preflight line names step 5 or step 6 without saying whose step it is" \
  '[ -n "$PREFLIGHT" ] && [ -z "$BARE_STEP_5_OR_6_REFS" ]' "$BARE_STEP_LINES"

echo "== JRN-008 the preflight reads no Baseline"
check "JRN-008 the Preflight section does not read Baseline as the value an earlier preflight read" \
  '! has_line "$PREFLIGHT" "Baseline \(the value an earlier preflight read\)" && ! has_line "$PREFLIGHT" "Read the targets" "Baseline"' \
  "$(grep -iE "Read the targets" <<<"$PREFLIGHT" | cut -c1-200)"
check "JRN-008 the Receives table no longer says the preflight reads Baseline" \
  '[ -n "$TARGETS_INPUT_ROW" ] && ! has_line "$TARGETS_INPUT_ROW" "Baseline[^;.]*preflight (reads|read|uses)"' "$TARGETS_INPUT_ROW"

echo "== JRN-006 a depends row keeps its command"
check "JRN-006 the Preflight section says a depends row keeps its command" \
  'has_line "$PREFLIGHT" "\`depends\`" "$KEEPS_COMMAND"'

echo "== edge cases: the Preflight's own step numbers, its jumps and a service it waits for"
PREFLIGHT_STEP_NUMBERS=$(grep -oE '^ *- \*\*P[0-9]+\.' <<<"$PREFLIGHT" | grep -oE 'P[0-9]+' | tr '\n' ' ')
check "the Preflight numbers its own steps P1 to P6, in order, each once" \
  '[ "$PREFLIGHT_STEP_NUMBERS" = "P1 P2 P3 P4 P5 P6 " ]' "found: $PREFLIGHT_STEP_NUMBERS"
check "a jump to Method step 6 from the setup or a reused Method step goes to the Preflight's own result-file step P6" \
  'has_line "$PREFLIGHT" "Method step 6" "P6"'
check "a Depends on that names a service keeps the row depends until a rerun that names the row runs its command" \
  'has_line "$PREFLIGHT" "service" "\`depends\`" "rerun" "names (the|this|that) row"'
check "the Preflight's Depends on list reads a command, script, file or service" \
  'has_line "$PREFLIGHT" "Depends on" "command, script, file,? or service" && ! has_line "$PREFLIGHT" "command, script,? or service"'

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
