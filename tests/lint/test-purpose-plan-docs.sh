#!/usr/bin/env bash
# Suite: lint over where a verification plan declares each journey's purpose and test surface.
# Covers: JRN-001 (spec 00023, the plan template carries purpose and surface): the Journeys table header of
#   assets/verification-plan.md has a Purpose and a Surface column, and the template names the purposes (changed,
#   preserved, fault) and the surfaces (harness, cli, api, browser, existing); the 0.5.2 Journeys step of
#   modules/discovery-impact.md asks for a purpose and a surface per journey, says to choose the cheapest surface that
#   crosses the journey's boundary, and says a journey an existing check already proves links that check. Reads the repo;
#   writes nothing.
# shellcheck disable=SC2016,SC2034,SC2329  # check expressions are single-quoted and eval'd on purpose, so shellcheck cannot see what they call or read
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

PLAN_TEMPLATE=$FW_SKILL/assets/verification-plan.md
IMPACT=$FW_SKILL/modules/discovery-impact.md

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

# lowercase TEXT : TEXT with capitals lowered, so a term matches whether the writer capitalises it or not.
lowercase() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

TEMPLATE_TEXT=$(cat "$PLAN_TEMPLATE")
JOURNEYS_HEADER=$(section "$PLAN_TEMPLATE" "Journeys" | grep '^| Id |')
IMPACT_0_5=$(lowercase "$(section "$IMPACT" "0.5 ")")

echo "== JRN-001 the Journeys table carries Purpose and Surface"
check "JRN-001 the template's Journeys section has a header row" '[ -n "$JOURNEYS_HEADER" ]' "${PLAN_TEMPLATE#"$REPO_ROOT"/}"
check "JRN-001 the Journeys table has a Purpose column" '[[ $JOURNEYS_HEADER == *"| Purpose |"* ]]' "$JOURNEYS_HEADER"
check "JRN-001 the Journeys table has a Surface column" '[[ $JOURNEYS_HEADER == *"| Surface |"* ]]' "$JOURNEYS_HEADER"
check "JRN-001 the template names the three purposes changed, preserved and fault together" \
  'has_paragraph "$TEMPLATE_TEXT" "changed" "preserved" "fault"' "${PLAN_TEMPLATE#"$REPO_ROOT"/}"
check "JRN-001 the template names the surfaces harness, cli, api, browser and existing together" \
  'has_paragraph "$(lowercase "$TEMPLATE_TEXT")" "harness" "cli" "api" "browser" "existing"' "${PLAN_TEMPLATE#"$REPO_ROOT"/}"

echo "== JRN-001 0.5.2 chooses the cheapest surface or links an existing check"
check "JRN-001 discovery-impact.md has a 0.5 section" '[ -n "$IMPACT_0_5" ]' "${IMPACT#"$REPO_ROOT"/}"
check "JRN-001 the 0.5.2 Journeys step asks for a Purpose and a Surface" \
  'has_paragraph "$IMPACT_0_5" "0.5.2" "purpose" "surface"' "${IMPACT#"$REPO_ROOT"/} 0.5"
check "JRN-001 0.5 says to choose the cheapest surface that proves the journey" \
  'has_paragraph "$IMPACT_0_5" "cheapest" "surface"' "${IMPACT#"$REPO_ROOT"/} 0.5"
check "JRN-001 0.5 says the cheapest surface is the one that crosses the journey's boundary" \
  'has_paragraph "$IMPACT_0_5" "cheapest" "boundary"' "${IMPACT#"$REPO_ROOT"/} 0.5"
check "JRN-001 0.5 says a journey an existing check already proves links that check" \
  'has_paragraph "$IMPACT_0_5" "existing" "check" "link"' "${IMPACT#"$REPO_ROOT"/} 0.5"

shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"
finish
