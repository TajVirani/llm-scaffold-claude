#!/usr/bin/env bash
# Suite: lint over the documents that tell a reader where browser-suite evidence lives: the e2e-browser example profile's run
#   output line, verification-setup 1.4, implementation-finish 3.10-3.11, the 5.4 report template's Journeys section and the
#   retrospective's evidence inventory.
# Covers: JRN-006 (spec 00018): each of those passages has a sentence saying the evidence filed under artifacts/ is kept out of
#   git (gitignored, untracked, not committed); no sentence in them tells the reader to copy the browser report by hand beside
#   harness.json or into phase-1-known-bad/ (a sentence that forbids it is fine); no markdown link in them points at a journey
#   evidence folder. The checks match the meaning, not exact prose: one sentence must name the evidence and say it stays out
#   of git. Reads the repo; writes nothing.
# shellcheck disable=SC2016,SC2034  # check expressions, and the variables only they read, are single-quoted and eval'd on purpose
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

# Each passage: the file, the line that starts it (empty for the whole file), and a short name for the check names. A passage
#   runs to the next `## ` heading.
PASSAGES="$AGENTS_SRC/skills/project-setup/assets/profiles/examples/e2e-browser.md|- Run output:|e2e-browser profile run output line
$FW_SKILL/modules/verification-setup.md|## 1.4 |verification-setup 1.4
$FW_SKILL/modules/implementation-finish.md|## 3.10-3.11 |implementation-finish 3.10 manual copy
$FW_SKILL/assets/report.md|## Journeys|5.4 report template Journeys rows
$AGENTS_SRC/skills/retrospective/modules/evidence.md||retrospective evidence inventory"

# What the evidence is called in these passages, and the words that say it stays out of git.
EVIDENCE_RE='evidence|artifacts/|e2e-results|(e2e|json|browser) report'
OUT_OF_GIT_RE='gitignore|git ?ignored|ignored by git|out of git|outside git|out of (the )?commits?|(not|never) (be )?committed|untracked|not tracked'
# An instruction to copy the browser report by hand into the tracked 1.4 folder, and a prohibition placed just before the verb,
#   which makes the sentence forbid the copy instead.
HAND_COPY_RE='(^|[^a-z])cop(y|ies|ied)([^a-z]|$).*(harness\.json|phase-1-known-bad)'
NEGATED_COPY_RE='(^|[^a-z])(never|not|no longer|don.t)[^a-z]+([a-z]+[^a-z]+){0,3}cop(y|ies|ied)([^a-z]|$)'
# A markdown link whose target is a journey evidence folder.
JOURNEY_LINK_RE='\]\([^)]*JRN-[^)]*\)'

# passage FILE START : print the lines of FILE from the first line starting with START (the whole file when START is empty) up
#   to the next `## ` heading after it.
passage() {
  awk -v start="$2" '
    start == "" { print; next }
    !inside && index($0, start) == 1 { inside = 1; print; next }
    inside && /^## / { exit }
    inside
  ' "$1"
}

# sentences : read text on stdin and print one sentence per line; a paragraph's lines are joined first, and a sentence ends at
#   a full stop followed by a space.
sentences() {
  awk 'BEGIN { RS = "" } { gsub(/\n/, " "); print }' | sed 's/\. /.\
/g'
}

while IFS='|' read -r file start name; do
  passage_text=$(passage "$file" "$start")
  check "JRN-006 $name: the passage exists" '[ -n "$passage_text" ]' "$file: no line starts with '$start'"
  out_of_git_sentences=$(sentences <<<"$passage_text" | grep -Ei "$EVIDENCE_RE" | grep -Ei "$OUT_OF_GIT_RE")
  check "JRN-006 $name: a sentence says the evidence stays out of git" '[ -n "$out_of_git_sentences" ]' "$file"
  copy=$(sentences <<<"$passage_text" | grep -Ei "$HAND_COPY_RE" | grep -Evi "$NEGATED_COPY_RE")
  check "JRN-006 $name: no instruction to copy the browser report by hand beside harness.json" '[ -z "$copy" ]' "$copy"
  link=$(grep -E "$JOURNEY_LINK_RE" <<<"$passage_text")
  check "JRN-006 $name: no link to a journey evidence folder" '[ -z "$link" ]' "$link"
done <<<"$PASSAGES"

finish
