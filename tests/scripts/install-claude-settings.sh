#!/usr/bin/env bash
# Suite: install.sh (repo root): Claude settings merge and refusals.
# Covers: settings merge over user settings (user keys, hooks and deny entries kept, deny unioned without duplicates,
#   outputStyle and statusLine kept with a warning, --force replaces them); refusals that write nothing (real
#   .claude/skills dir, symlink pointing elsewhere, wrong-type settings key, invalid JSON) and their --force paths.
#   JRN-007: the settings template and this repo's .claude/settings.json deny yq --front-matter=extract with -i or --inplace
#   (four rules, at the top of the template's deny list, its other deny entries as on main); a fresh install writes the
#   template as is and a merge over a user deny entry keeps both without duplicates, which install-payload and the merge
#   case here check. The fresh install's one SubagentStop entry follows from the template, checked in
#   audit-agent-worktrees. An upgrade
#   removes the allow and deny entries an earlier template wrote for retired scripts and paths, keeps the user's own, says
#   so in its summary, and a re-run changes and prints nothing more. The template and this repo's settings allow
#   worktree-setup.sh, keep git worktree list and no longer allow git worktree add.
# The scaffold under test is a copy of this repo's install.sh and .agents/ inside the fixture, so the repo is never written.
# Env: TEST_BASH=<bash binary> runs install.sh under another bash (default: bash).
# shellcheck disable=SC2016,SC2329  # check expressions are single-quoted and eval'd on purpose; sections run through sections_run
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight
TEST_BASH=${TEST_BASH:-bash}

new_workdir
SC=$WORK/scaffold
mkdir -p "$SC"
cp "$REPO_ROOT/install.sh" "$SC/install.sh"
copy_agents "$SC"
git_init_repo "$SC"
git_commit_all "$SC" scaffold
INST() { "$TEST_BASH" "$SC/install.sh" "$@" </dev/null; }
TEMPLATE=$SC/.agents/hooks/claude-settings.template.json

# snap DIR : one line per file (cksum) and symlink (target) outside .git, sorted. One cksum call covers every file.
snap() {
  (cd "$1" && {
    find . -path ./.git -prune -o -type f -exec cksum {} +
    find . -path ./.git -prune -o -type l -print | while IFS= read -r f; do printf '%s -> %s\n' "$f" "$(readlink "$f")"; done
  } | LC_ALL=C sort)
}
new_target() { rm -rf "$1"; git_init_repo "$1"; }

# Each section installs into its own targets, so sections_run runs them side by side.
merge_over_user_settings() {
  echo "== Claude settings merge over user settings"
  M=$WORK/merge
  new_target "$M"
  mkdir -p "$M/.claude"
  cat >"$M/.claude/settings.json" <<'EOF'
{
  "outputStyle": "Explanatory",
  "statusLine": {"type": "command", "command": "my-status.sh"},
  "enabledPlugins": {"foo@bar": true},
  "env": {"FOO": "1"},
  "permissions": {"allow": ["Bash(ls:*)"], "deny": ["Read(.env)", "Edit(.workflow/specs/*/.step)"]},
  "hooks": {
    "PreToolUse": [
      {"matcher": "Bash", "hooks": [{"type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.agents/hooks/block-destructive-git.sh", "timeout": 10}]},
      {"matcher": "Read", "hooks": [{"type": "command", "command": "my-read-hook.sh"}]}
    ],
    "Stop": [{"hooks": [{"type": "command", "command": "my-stop.sh"}]}]
  }
}
EOF
  out=$(INST "$M" --host claude 2>&1)
  eq "merge exits 0" "$?" 0
  S=$M/.claude/settings.json
  eq "outputStyle kept" "$(jq -r .outputStyle "$S")" "Explanatory"
  check "outputStyle warning printed" 'printf "%s" "$out" | grep -q "outputStyle: keeping your"'
  eq "statusLine kept" "$(jq -r .statusLine.command "$S")" "my-status.sh"
  check "statusLine warning printed" 'printf "%s" "$out" | grep -q "statusLine: keeping your"'
  eq "unrelated user keys kept" "$(jq -c '[.enabledPlugins, .env]' "$S")" '[{"foo@bar":true},{"FOO":"1"}]'
  eq "user allow rule kept first, template allow rules appended" "$(jq -c '.permissions.allow | [.[0], (index("Bash(git status:*)") != null)]' "$S")" '["Bash(ls:*)",true]'
  eq "deny unioned, user first, no duplicates" "$(jq -c '.permissions.deny | [.[0:2], (length == (unique | length))]' "$S")" \
    '[["Read(.env)","Edit(.workflow/specs/*/.step)"],true]'
  eq "deny holds the template's entries after the user's, nothing else" "$(jq -c '.permissions.deny[2:] | sort' "$S")" \
    "$(jq -c '.permissions.deny - ["Edit(.workflow/specs/*/.step)"] | sort' "$TEMPLATE")"
  check "user hooks kept" '[ "$(jq -r ".hooks.Stop[0].hooks[0].command" "$S")" = my-stop.sh ] && jq -e "[.hooks.PreToolUse[].hooks[].command] | index(\"my-read-hook.sh\")" "$S" >/dev/null'
  eq "block-destructive-git not duplicated" "$(jq '[.hooks.PreToolUse[].hooks[].command | select(test("block-destructive-git"))] | length' "$S")" 1
  # shellcheck disable=SC2034  # used inside the eval'd check below
  tpl_cmds=$(jq -r '[.hooks[][].hooks[].command] | sort | .[]' "$TEMPLATE")
  # shellcheck disable=SC2034
  got_cmds=$(jq -r '[.hooks[][].hooks[].command] | sort | .[]' "$S")
  check "every template hook command present" '[ -z "$(comm -23 <(printf "%s\n" "$tpl_cmds") <(printf "%s\n" "$got_cmds"))" ]'
  eq "PostToolUseFailure event added with its Bash group" "$(jq -c '[.hooks.PostToolUseFailure[] | {matcher, c: [.hooks[].command]}]' "$S")" "$(jq -c '[.hooks.PostToolUseFailure[] | {matcher, c: [.hooks[].command]}]' "$SC/.agents/hooks/claude-settings.template.json")"
  before=$(snap "$M")
  INST "$M" --host claude >/dev/null 2>&1
  eq "merge re-run changes nothing" "$(snap "$M")" "$before"
  t "--force run" 0 INST "$M" --host claude --force
  eq "--force replaces outputStyle" "$(jq -r .outputStyle "$S")" "Concise Technical"
  eq "--force replaces statusLine" "$(jq -c .statusLine "$S")" "$(jq -c .statusLine "$SC/.agents/hooks/claude-settings.template.json")"
  eq "--force keeps user keys" "$(jq -c .env "$S")" '{"FOO":"1"}'

}
refusals() {
  echo "== refusals write nothing"
  R=$WORK/refuse
  new_target "$R"
  mkdir -p "$R/.claude/skills/mine"
  echo "x" >"$R/.claude/skills/mine/SKILL.md"
  before=$(snap "$R")
  out=$(INST "$R" 2>&1)
  eq "real .claude/skills dir: exit 1" "$?" 1
  check "...names the directory and --force" 'printf "%s" "$out" | grep -q ".claude/skills is a real directory" && printf "%s" "$out" | grep -q -- "--force"'
  eq "...and nothing was written" "$(snap "$R")" "$before"
  t "real .claude/skills dir with --force" 0 INST "$R" --force
  eq "--force: .claude/skills is now the symlink" "$(readlink "$R/.claude/skills")" "../.agents/skills"
  check "--force: old dir kept as a backup" 'ls "$R/.claude" | grep -q "^skills.backup-" && [ -f "$R/.claude/$(ls "$R/.claude" | grep "^skills.backup-")/mine/SKILL.md" ]'
  R2=$WORK/refuse2
  new_target "$R2"
  mkdir -p "$R2/.claude"
  ln -s /elsewhere "$R2/.claude/agents"
  t "symlink pointing elsewhere: exit 1" 1 INST "$R2" --host claude
  t "symlink pointing elsewhere with --force" 0 INST "$R2" --host claude --force
  eq "--force: symlink replaced" "$(readlink "$R2/.claude/agents")" "../.agents/agents"
  R3=$WORK/refuse3
  new_target "$R3"
  mkdir -p "$R3/.claude"
  echo '{"permissions": "all"}' >"$R3/.claude/settings.json"
  before=$(snap "$R3")
  t "settings key of the wrong type: exit 1" 1 INST "$R3" --host claude
  eq "...and nothing was written" "$(snap "$R3")" "$before"
  echo '{not json' >"$R3/.claude/settings.json"
  t "invalid settings JSON: exit 1" 1 INST "$R3" --host claude
  t "invalid settings JSON: exit 1 even with --force" 1 INST "$R3" --host claude --force

}
extract_rules_and_retired_permissions() {
  echo "== yq frontmatter extract in place denied (JRN-007)"
  EXTRACT_IN_PLACE_RULES=(
    'Bash(yq *--front-matter=extract* -i*)'
    'Bash(yq *-i* --front-matter=extract*)'
    'Bash(yq *--front-matter=extract* --inplace*)'
    'Bash(yq *--inplace* --front-matter=extract*)'
  )
  EXTRACT_IN_PLACE_SORTED=$(printf '%s\n' "${EXTRACT_IN_PLACE_RULES[@]}" | jq -Rnc '[inputs] | sort')
  # deny_count SETTINGS ENTRY : how many times ENTRY appears in the permissions.deny list of SETTINGS.
  deny_count() { jq --arg e "$2" '[.permissions.deny[]? | select(. == $e)] | length' "$1"; }
  # holds_extract_rules_once LABEL SETTINGS : each of the four rules is in the deny list of SETTINGS exactly once.
  holds_extract_rules_once() {
    local rule
    for rule in "${EXTRACT_IN_PLACE_RULES[@]}"; do
      eq "JRN-007 $1: permissions.deny holds $rule once" "$(deny_count "$2" "$rule")" 1
    done
  }
  for pair in "the settings template|$TEMPLATE" "this repo's .claude/settings.json|$REPO_ROOT/.claude/settings.json"; do
    label=${pair%%|*} settings=${pair#*|}
    holds_extract_rules_once "$label" "$settings"
    eq "JRN-007 $label: its only deny entries naming --front-matter=extract are the four rules" \
      "$(jq -c '[.permissions.deny[]? | select(contains("--front-matter=extract"))] | sort' "$settings")" "$EXTRACT_IN_PLACE_SORTED"
  done
  eq "JRN-007 the template's deny list starts with the four rules" "$(jq -c '.permissions.deny[0:4] | sort' "$TEMPLATE")" \
    "$EXTRACT_IN_PLACE_SORTED"
  eq "JRN-007 the template's other deny entries are the two step-marker rules, in order" \
    "$(jq -c --argjson r "$EXTRACT_IN_PLACE_SORTED" '.permissions.deny - $r' "$TEMPLATE")" \
    '["Edit(.workflow/specs/*/.step)","Edit(.workflow/initiatives/*/.step)"]'

  echo "== permissions an earlier template wrote for retired scripts and paths"
  RP=$WORK/retired-permissions
  new_target "$RP"
  t "a fresh install exits 0" 0 INST "$RP" --host claude
  # The entries the template wrote before the generated caches were retired, beside the user's own entries.
  RETIRED_ALLOW='["Bash(.agents/skills/regenerate-caches/scripts/cache-stamp-check.sh:*)","Bash(.agents/skills/regenerate-caches/scripts/check-staged-cache.sh:*)","Bash(.agents/skills/regenerate-caches/scripts/publish-cache.sh:*)"]'
  jq --argjson ra "$RETIRED_ALLOW" '.permissions.allow += $ra + ["Bash(npm test:*)"]
    | .permissions.deny += ["Edit(.workflow/cache/**)", "Edit(secrets/**)"]' "$RP/.claude/settings.json" >"$WORK/rp.json"
  mv "$WORK/rp.json" "$RP/.claude/settings.json"
  out=$(INST "$RP" --host claude 2>&1)
  eq "the upgrade exits 0" "$?" 0
  eq "no retired allow entry is left" "$(jq -c --argjson ra "$RETIRED_ALLOW" '[.permissions.allow[] | select(. as $p | $ra | index($p))]' "$RP/.claude/settings.json")" '[]'
  eq "the retired cache deny entry is gone" "$(deny_count "$RP/.claude/settings.json" 'Edit(.workflow/cache/**)')" 0
  eq "the user's allow entry is kept once" "$(jq '[.permissions.allow[] | select(. == "Bash(npm test:*)")] | length' "$RP/.claude/settings.json")" 1
  eq "the user's deny entry is kept once" "$(deny_count "$RP/.claude/settings.json" 'Edit(secrets/**)')" 1
  eq "the template's own entries are all there" \
    "$(jq -c --slurpfile t "$TEMPLATE" '[$t[0].permissions.allow[], $t[0].permissions.deny[]] - [.permissions.allow[], .permissions.deny[]]' "$RP/.claude/settings.json")" '[]'
  check "the summary counts the removed entries" \
    'grep -q "0 hook and 4 permission entries from .claude/settings.json" <<<"$out"' "$out"
  before=$(snap "$RP")
  out=$(INST "$RP" --host claude 2>&1)
  eq "a re-run exits 0" "$?" 0
  eq "a re-run changes nothing" "$(snap "$RP")" "$before"
  check "a re-run prints no summary" '! grep -q "^Upgrade from an older install" <<<"$out"' "$out"

}
worktree_setup_allowed() {
  echo "== worktree setup script allowed in place of a raw git worktree add"
  # allow_count SETTINGS ENTRY : how many times ENTRY appears in the permissions.allow list of SETTINGS.
  allow_count() { jq --arg e "$2" '[.permissions.allow[]? | select(. == $e)] | length' "$1"; }
  for pair in "the settings template|$TEMPLATE" "this repo's .claude/settings.json|$REPO_ROOT/.claude/settings.json"; do
    label=${pair%%|*} settings=${pair#*|}
    eq "$label allows worktree-setup.sh once" "$(allow_count "$settings" 'Bash(.agents/skills/feature-workflow/scripts/worktree-setup.sh:*)')" 1
    eq "$label no longer allows git worktree add" "$(allow_count "$settings" 'Bash(git worktree add:*)')" 0
    eq "$label still allows git worktree list" "$(allow_count "$settings" 'Bash(git worktree list:*)')" 1
  done
}

sections_run merge_over_user_settings refusals extract_rules_and_retired_permissions worktree_setup_allowed

echo "== lint"
shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"

finish
