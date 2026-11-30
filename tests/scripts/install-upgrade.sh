#!/usr/bin/env bash
# Suite: install.sh (repo root): upgrade and project-owned files.
# Covers: upgrade that overwrites a changed file and removes a file dropped from the manifest while keeping files no
#   install shipped; project-owned files untouched by install, --force and upgrade (incl. .workflow/design-pattern-doc/
#   and .workflow/pr-quality/); .gitignore user lines kept. JRN-006: a project installed with the template whose stop audit
#   matched only implementation agents is left, after an upgrade, with one SubagentStop entry matching implementation and integration,
#   and with the retired write-guard hooks (spec-single-writer, tier-a, tier-b) removed, workflow-write-guard.sh wired in their place
#   and a user hook that shared their group kept, a re-run changing and printing nothing more.
#   JRN-008: the upgrade re-run exits 0 as well as writing nothing.
#   Matcher resolution on an upgrade (JRN-011 to JRN-013) is in install-upgrade-matchers and install-upgrade-groups; the
#   retired .gitignore block line is in install-old-format.
# The scaffold under test is a copy of this repo's install.sh and .agents/ inside the fixture, so the repo is never written.
# Env: TEST_BASH=<bash binary> runs install.sh under another bash (default: bash).
# shellcheck disable=SC2016,SC2329  # check expressions are single-quoted and eval'd on purpose; sections run through sections_run
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
# shellcheck source=../fixtures/claude-settings.sh
source "$TESTS_DIR/fixtures/claude-settings.sh"
# shellcheck source=../fixtures/install-upgrade.sh
source "$TESTS_DIR/fixtures/install-upgrade.sh"
preflight

new_workdir
build_scaffold

# Each section upgrades its own targets from its own scaffold copy (the project-owned files case reuses the first case's
#   sc2), so sections_run runs them side by side.
upgrade_and_project_owned_files() {
  echo "== upgrade: overwrite changed files, remove files dropped from the manifest"
  U=$WORK/up
  new_target "$U"
  INST "$U" >/dev/null 2>&1
  mkdir -p "$U/.workflow"
  echo '{"commit":"abc"}' >"$U/.workflow/data-structure-audit-state.jsonl"
  echo "local edit" >>"$U/.agents/skills/feature-workflow/SKILL.md"
  echo "user note" >"$U/.agents/skills/deps-audit/NOTES.local.md"
  cp -R "$SC" "$WORK/sc2"
  sed -i.bak '/^skills\/glab$/d; /^skills\/deps-audit$/d' "$WORK/sc2/.agents/install-manifest.txt"
  rm -f "$WORK/sc2/.agents/install-manifest.txt.bak"
  out=$("$TEST_BASH" "$WORK/sc2/install.sh" "$U" 2>&1 </dev/null)
  eq "upgrade exits 0" "$?" 0
  check "dropped skill removed (dir gone)" '[ ! -e "$U/.agents/skills/glab" ]'
  check "dropped skill files removed, user file in it kept" '[ ! -e "$U/.agents/skills/deps-audit/SKILL.md" ] && [ -f "$U/.agents/skills/deps-audit/NOTES.local.md" ]'
  check "removal reported" 'printf "%s" "$out" | grep -q "remove .agents/skills/glab/SKILL.md"'
  check "locally edited scaffold file overwritten" 'cmp -s "$U/.agents/skills/feature-workflow/SKILL.md" "$SC/.agents/skills/feature-workflow/SKILL.md"'
  check "file no install shipped is kept" '[ -f "$U/.workflow/data-structure-audit-state.jsonl" ]'
  check "VERSION no longer lists the dropped skill" '! grep -q "^skills/glab/" "$U/.agents/VERSION" && grep -q "^skills/feature-workflow/SKILL.md$" "$U/.agents/VERSION"'
  before=$(snap "$U")
  "$TEST_BASH" "$WORK/sc2/install.sh" "$U" >/dev/null 2>&1 </dev/null
  eq "JRN-008 the upgrade re-run exits 0" "$?" 0
  eq "upgrade re-run changes nothing" "$(snap "$U")" "$before"

  echo "== project-owned files untouched; .gitignore user lines kept"
  P=$WORK/owned
  new_target "$P"
  mkdir -p "$P/.workflow/profiles" "$P/.workflow/decisions" "$P/.workflow/design-pattern-doc" "$P/.workflow/pr-quality" "$P/.workflow/deferred" "$P/.workflow/specs/001-x"
  echo "implementation: {tier: strong, claude: opus}" >"$P/.workflow/model-map.yaml"
  echo "p" >"$P/.workflow/profiles/web.md"
  echo "g" >"$P/.workflow/GLOSSARY.md"
  echo "r" >"$P/.workflow/rules.md"
  echo "a" >"$P/.workflow/decisions/0001.md"
  echo "c" >"$P/.workflow/design-pattern-doc/conventions.md"
  echo "q" >"$P/.workflow/pr-quality/my-check.md"
  echo "d" >"$P/.workflow/deferred/x.md"
  echo "s" >"$P/.workflow/specs/001-x/spec.md"
  printf 'node_modules/\n*.log' >"$P/.gitignore"
  owned() { (cd "$P" && cksum .workflow/model-map.yaml .workflow/profiles/web.md .workflow/GLOSSARY.md .workflow/rules.md .workflow/decisions/0001.md .workflow/design-pattern-doc/conventions.md .workflow/pr-quality/my-check.md .workflow/deferred/x.md .workflow/specs/001-x/spec.md); }
  before=$(owned)
  INST "$P" >/dev/null 2>&1
  INST "$P" --force >/dev/null 2>&1
  "$TEST_BASH" "$WORK/sc2/install.sh" "$P" --force >/dev/null 2>&1 </dev/null
  eq "project-owned files byte-identical after install, --force and upgrade" "$(owned)" "$before"
  check "project-owned .workflow/ gained no files" '[ "$(find "$P/.workflow" -type f | wc -l | tr -d " ")" = 9 ]'
  check ".gitignore user lines kept, block added once" 'grep -qx "node_modules/" "$P/.gitignore" && grep -qx "\*.log" "$P/.gitignore" && [ "$(grep -c "^.workflow/specs/\*/.step$" "$P/.gitignore")" = 1 ] && [ "$(grep -c "^.workflow/initiatives/\*/.step$" "$P/.gitignore")" = 1 ]'
}

old_stop_audit_template() {
  echo "== upgrade from the template whose stop audit matched only implementation agents (JRN-006)"
  SCO=$WORK/sc-old
  cp -R "$SC" "$SCO"
  use_old_claude_settings "$SCO"
  O=$WORK/old-install
  new_target "$O"
  INST_FROM "$SCO" "$O" --host claude >/dev/null 2>&1
  OS=$O/.claude/settings.json
  eq "JRN-006 the old install's stop audit matches implementation only" "$(stop_audit_matchers "$OS")" implementation
  # The old template still wires the write guards the merged write guard replaced; a user hook shares their group.
  RETIRED_GUARDS="spec-single-writer-guard.sh tier-a-write-guard.sh tier-b-write-guard.sh"
  USER_WRITE_HOOK=./scripts/user-write-hook.sh
  add_user_hook "$OS" PreToolUse tier-a-write-guard.sh "$USER_WRITE_HOOK"
  t "JRN-006 the upgrade exits 0" 0 INST "$O" --host claude
  for retired in $RETIRED_GUARDS; do
    eq "the upgrade removes the retired hook $retired" "$(group_matchers "$OS" PreToolUse "$retired")" ""
  done
  eq "the upgrade wires workflow-write-guard.sh under Write|Edit|NotebookEdit" \
    "$(group_matchers "$OS" PreToolUse workflow-write-guard.sh)" 'Write|Edit|NotebookEdit'
  eq "the user hook that shared the retired hooks' group is kept under its matcher" \
    "$(group_matchers "$OS" PreToolUse "$USER_WRITE_HOOK")" 'Write|Edit|NotebookEdit'
  eq "JRN-006 after the upgrade: one SubagentStop entry in all" "$(jq '.hooks.SubagentStop | length' "$OS")" 1
  eq "JRN-006 after the upgrade: one SubagentStop group runs the stop audit" "$(stop_audit_matchers "$OS" | grep -c '')" 1
  for agent in implementation integration; do
    check "JRN-006 after the upgrade: the stop audit matcher matches $agent" 'matcher_matches "$(stop_audit_matchers "$OS")" "$agent"' \
      "$(jq -c .hooks.SubagentStop "$OS")"
  done
  before=$(snap "$O")
  out=$(INST "$O" --host claude 2>&1)
  eq "a re-run after removing the retired hooks exits 0" "$?" 0
  eq "...and changes nothing" "$(snap "$O")" "$before"
  check "...and prints no upgrade summary" '! grep -q "^Upgrade from an older install" <<<"$out"' "$out"
}

sections_run upgrade_and_project_owned_files old_stop_audit_template

echo "== lint"
shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"

finish
