#!/usr/bin/env bash
# Suite: lint over the route a `services_up` failure takes in the review-targets preflight:
#   .agents/agents/review-targets.md, its Preflight section.
# Covers: Spec 00025: JRN-010 a `services_up` failure during the setup has one route in a preflight: the preflight
#   still runs P1 and P2 and handles the failure at P3, and no Preflight line sends it straight to P6 (the general
#   mapping of Method step 6 to P6 carries the `services_up` exception in the same sentence or the next). Reads the
#   repo only.
# shellcheck disable=SC2016  # check expressions are single-quoted and eval'd on purpose
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

TARGETS_AGENT=$AGENTS_SRC/agents/review-targets.md
PREFLIGHT=$(md_section "$TARGETS_AGENT" "Preflight")

# One sentence per line, so a rule can be judged against the sentence that states it and the one after it.
PREFLIGHT_SENTENCES=$(tr '\n' ' ' <<<"$PREFLIGHT" | sed -E 's/\. +/.\
/g')

# The general mapping sends a stopped run to P6 in place of Method step 6; it must say right there, in its own sentence
#   or the next, that a `services_up` failure is the exception.
P6_MAPPING_WITHOUT_EXCEPTION=$(awk '
  pending { if ($0 !~ /services_up/) print previous; pending = 0 }
  /P6 instead of (Method )?step 6/ { if ($0 ~ /services_up/) next; previous = $0; pending = 1 }
  END { if (pending) print previous }' <<<"$PREFLIGHT_SENTENCES")

# The rule itself says the failure does not go straight to P6, so a sentence that denies the jump is not a breach.
SERVICES_STRAIGHT_TO_P6=$(grep -E 'services_up' <<<"$PREFLIGHT_SENTENCES" |
  grep -iE '(go(es)?|jumps?|skips?|straight|directly) (straight |directly )?to P6' |
  grep -viE "(not|never|n't) (go|jump|skip|straight|directly)")

echo "== JRN-010 a services_up failure in a preflight still runs P1 and P2, then P3"
check "JRN-010 a Preflight line says a services_up failure still runs P1 and P2 before P3 handles it" \
  '[ -n "$PREFLIGHT" ] && has_line "$PREFLIGHT" "services_up" "P1([^0-9]|$)" "P2([^0-9]|$)" "P3([^0-9]|$)" "(still|first|before|then)"' \
  "$(grep -E 'services_up' <<<"$PREFLIGHT" | cut -c1-200)"

echo "== JRN-010 no Preflight line sends a services_up failure straight to P6"
check "JRN-010 no Preflight line maps a services_up failure straight to P6, and the P6 mapping names the services_up exception" \
  '[ -n "$PREFLIGHT" ] && [ -z "$P6_MAPPING_WITHOUT_EXCEPTION" ] && [ -z "$SERVICES_STRAIGHT_TO_P6" ]' \
  "$(printf '%s\n' "$P6_MAPPING_WITHOUT_EXCEPTION" "$SERVICES_STRAIGHT_TO_P6" | cut -c1-200)"

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
