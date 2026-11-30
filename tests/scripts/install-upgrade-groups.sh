#!/usr/bin/env bash
# Suite: install.sh (repo root): matcher resolution on an upgrade, for groups that run two template groups' commands and
#   the edge cases.
# Covers: on an upgrade to a template whose stop audit matches implementation|integration, from an old install with user
#   groups: JRN-012 a group running commands of two template groups (rewritten into the template's groups with the
#   template's hook settings in every mode; kept with a warning when it also runs a user hook), a non-plain matcher under a
#   match-all template, --matchers with no value, a match-all template matcher dropped on merge and replace, a Codex
#   hooks.json group under the same rule, a non-string matcher kept with one Warnings line (also with --matchers=replace);
#   JRN-011 a mixed group whose own hook is a prompt hook kept. JRN-008: the two-template-groups re-run exits 0 as well as
#   writing nothing. The no-terminal rule, --matchers modes, --dry-run and the prompt are in install-upgrade-matchers.
# The scaffold under test is a copy of this repo's install.sh and .agents/ inside the fixture, so the repo is never written.
# Every install.sh run reads stdin from /dev/null, never from the caller's terminal.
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
build_matcher_bases

# Each section upgrades its own targets, so sections_run runs them side by side.
split_groups() {
  echo "== a group running two template groups' commands; a non-plain matcher under a match-all template (JRN-012)"
  # SPLIT_BASE's Write|Edit|NotebookEdit group also runs the git guard, whose template group is Bash, and its SessionStart
  # group is narrowed to a matcher that is not a plain | list, while the template's SessionStart group matches everything.
  GIT_GUARD=block-destructive-git.sh
  WRITE_GUARD=workflow-write-guard.sh
  SESSION_MATCHER='^(startup|resume)$'
  SPLIT_BASE=$WORK/split-base
  # A current install, so the group's write guard is one the template still ships rather than a retired one the upgrade removes.
  new_target "$SPLIT_BASE"
  INSTW "$SPLIT_BASE" --host claude >/dev/null 2>&1
  edit_settings "$SPLIT_BASE/.claude/settings.json" '
    [.hooks.PreToolUse[] | select(runs($git)) | .hooks[]] as $git_hooks
    | .hooks.PreToolUse |= (map(select(runs($git) | not)) | map(if runs($write) then .hooks += $git_hooks else . end))' \
    --arg git "$GIT_GUARD" --arg write "$WRITE_GUARD"
  set_group_matcher "$SPLIT_BASE/.claude/settings.json" SessionStart session-start-resume.sh "$SESSION_MATCHER"
  eq "the split fixture runs the git guard in the Write|Edit|NotebookEdit group" \
    "$(group_matchers "$SPLIT_BASE/.claude/settings.json" PreToolUse "$GIT_GUARD")" 'Write|Edit|NotebookEdit'
  # pre_tool_use_is_the_templates SETTINGS : true when PreToolUse has the template's four groups and no command twice.
  # shellcheck disable=SC2329  # called from check expressions, which shellcheck cannot see into
  pre_tool_use_is_the_templates() {
    jq -e '.hooks.PreToolUse | length == 4 and ([.[].hooks[].command] | length == (unique | length))' "$1" >/dev/null
  }
  # warned_together OUTPUT STRING... : true when one Warnings line holds every STRING.
  # shellcheck disable=SC2329  # called from check expressions, which shellcheck cannot see into
  warned_together() {
    local line
    while IFS= read -r line; do contains_all "$line" "${@:2}" && return 0; done < <(warning_lines "$1")
    return 1
  }
  # A rewritten group's hooks take the template's hook objects, so a timeout of the user's is replaced; the warning says so.
  # shellcheck disable=SC2034  # read by a check expression, which shellcheck cannot see into
  TEMPLATE_HOOK_SETTINGS="with the template hook settings"
  for split_case in 'no-terminal kept' 'merge kept' 'replace dropped' 'keep kept'; do
    how=${split_case%% *}
    session_start_outcome=${split_case#* }
    X=$WORK/split-$how
    XS=$X/.claude/settings.json
    clone_target "$SPLIT_BASE" "$X"
    if [ "$how" = no-terminal ]; then
      out=$(INSTW "$X" --host claude 2>&1)
    else
      out=$(INSTW "$X" --host claude "--matchers=$how" 2>&1)
    fi
    eq "JRN-012 two template groups in one group ($how): exits 0" "$?" 0
    eq "JRN-012 two template groups in one group ($how): the git guard runs under the template's Bash" \
      "$(group_matchers "$XS" PreToolUse "$GIT_GUARD")" Bash
    eq "JRN-012 two template groups in one group ($how): the write guard runs under the template's Write|Edit|NotebookEdit" \
      "$(group_matchers "$XS" PreToolUse "$WRITE_GUARD")" 'Write|Edit|NotebookEdit'
    check "JRN-012 two template groups in one group ($how): PreToolUse has one group per template group, no command twice" \
      'pre_tool_use_is_the_templates "$XS"' "$(jq -c .hooks.PreToolUse "$XS")"
    check "JRN-012 two template groups in one group ($how): one Warnings line names PreToolUse, its commands and the template hook settings" \
      'warned_once "$out" "$GIT_GUARD" hooks.PreToolUse "$WRITE_GUARD" "$TEMPLATE_HOOK_SETTINGS"' "$out"
    if [ "$session_start_outcome" = kept ]; then
      eq "JRN-012 the non-plain SessionStart matcher under a match-all template is kept ($how)" \
        "$(group_matchers "$XS" SessionStart session-start-resume.sh)" "$SESSION_MATCHER"
      check "JRN-012 a Warnings line names the kept SessionStart matcher ($how)" 'warned_about "$out" "$SESSION_MATCHER"' "$out"
    else
      eq "JRN-012 --matchers=replace drops the non-plain SessionStart matcher for the match-all template" \
        "$(group_matchers "$XS" SessionStart session-start-resume.sh)" '<none>'
    fi
  done
  before=$(snap "$WORK/split-no-terminal")
  INSTW "$WORK/split-no-terminal" --host claude >/dev/null 2>&1
  eq "JRN-008 two template groups in one group: the re-run exits 0" "$?" 0
  eq "JRN-012 two template groups in one group: a re-run writes nothing" "$(snap "$WORK/split-no-terminal")" "$before"

  USER_PRE_HOOK=./scripts/user-pre-tool.sh
  SPLIT_MIXED_BASE=$WORK/split-mixed-base
  clone_target "$SPLIT_BASE" "$SPLIT_MIXED_BASE"
  add_user_hook "$SPLIT_MIXED_BASE/.claude/settings.json" PreToolUse "$GIT_GUARD" "$USER_PRE_HOOK"
  pre_tool_use_before=$(jq -c .hooks.PreToolUse "$SPLIT_MIXED_BASE/.claude/settings.json")
  for how in no-terminal replace; do
    X=$WORK/split-mixed-$how
    clone_target "$SPLIT_MIXED_BASE" "$X"
    if [ "$how" = no-terminal ]; then
      out=$(INSTW "$X" --host claude 2>&1)
    else
      out=$(INSTW "$X" --host claude "--matchers=$how" 2>&1)
    fi
    eq "JRN-012 two template groups and a user hook in one group ($how): PreToolUse is kept as it was" \
      "$(jq -c .hooks.PreToolUse "$X/.claude/settings.json")" "$pre_tool_use_before"
    check "JRN-012 two template groups and a user hook in one group ($how): a Warnings line names the group's hooks" \
      'warned_together "$out" hooks.PreToolUse "$GIT_GUARD" "$WRITE_GUARD" "$USER_PRE_HOOK"' "$out"
  done
}

matcher_edges() {
  echo "== edges: --matchers with no value, a match-all template matcher, a Codex hooks.json group, a non-string matcher (JRN-012)"
  X=$WORK/matchers-no-value
  clone_target "$FOO_BASE" "$X"
  before=$(snap "$X")
  t "JRN-012 --matchers with no value exits 2" 2 INSTW "$X" --host claude --matchers
  eq "JRN-012 --matchers with no value writes nothing" "$(snap "$X")" "$before"
  for empty_form in '--matchers=' "--matchers ''"; do
    if [ "$empty_form" = '--matchers=' ]; then
      X=$WORK/matchers-empty-joined
      clone_target "$FOO_BASE" "$X"
      before=$(snap "$X")
      out=$(INSTW "$X" --host claude --matchers= 2>&1)
    else
      X=$WORK/matchers-empty-argument
      clone_target "$FOO_BASE" "$X"
      before=$(snap "$X")
      out=$(INSTW "$X" --host claude --matchers '' 2>&1)
    fi
    eq "JRN-012 $empty_form exits 2" "$?" 2
    check "JRN-012 the $empty_form error names merge, replace and keep" 'mentions_words "$out" merge replace keep' "$out"
    eq "JRN-012 $empty_form writes nothing" "$(snap "$X")" "$before"
  done

  SCM=$WORK/sc-match-all
  cp -R "$SC" "$SCM"
  drop_group_matcher "$SCM/.agents/hooks/claude-settings.template.json" SubagentStop "$STOP_AUDIT"
  for mode in merge replace; do
    X=$WORK/match-all-template-$mode
    clone_target "$FOO_BASE" "$X"
    INST_FROM "$SCM" "$X" --host claude "--matchers=$mode" >/dev/null 2>&1
    eq "JRN-012 a match-all template matcher: --matchers=$mode drops the stop-audit group's matcher" \
      "$(group_matchers "$X/.claude/settings.json" SubagentStop "$STOP_AUDIT")" '<none>'
  done

  X=$WORK/codex-hooks
  new_target "$X"
  INSTW "$X" --host codex >/dev/null 2>&1
  set_group_matcher "$X/.codex/hooks.json" PreToolUse block-destructive-git.sh Read
  out=$(INSTW "$X" --host codex 2>&1)
  eq "JRN-012 a Codex hooks.json group follows the same rule: Read with the template's Bash merges to Read|Bash" \
    "$(group_matchers "$X/.codex/hooks.json" PreToolUse block-destructive-git.sh)" 'Read|Bash'
  check "JRN-012 a Warnings line names the merged Codex matcher Read|Bash" 'warned_about "$out" "Read|Bash"' "$out"

  NON_STRING_BASE=$WORK/non-string-base
  clone_target "$OLD_BASE" "$NON_STRING_BASE"
  edit_settings "$NON_STRING_BASE/.claude/settings.json" '.hooks.SubagentStop |= map(if runs($c) then .matcher = 5 else . end)' \
    --arg c "$STOP_AUDIT"
  non_string_before=$(jq -c .hooks.SubagentStop "$NON_STRING_BASE/.claude/settings.json")
  for how in no-terminal replace; do
    X=$WORK/non-string-$how
    clone_target "$NON_STRING_BASE" "$X"
    if [ "$how" = no-terminal ]; then
      out=$(INSTW "$X" --host claude 2>&1)
    else
      out=$(INSTW "$X" --host claude "--matchers=$how" 2>&1)
    fi
    eq "JRN-012 a non-string matcher is left alone ($how)" "$(jq -c .hooks.SubagentStop "$X/.claude/settings.json")" "$non_string_before"
    check "JRN-012 one Warnings line names the non-string matcher's event and hooks and says why it is kept ($how)" \
      'warned_once "$out" "$STOP_AUDIT" hooks.SubagentStop "not a string"' "$out"
  done

  X=$WORK/prompt-hook
  clone_target "$OLD_BASE" "$X"
  edit_settings "$X/.claude/settings.json" \
    '.hooks.SubagentStop |= map(if runs($c) then .hooks += [{type: "prompt", prompt: "Check the summary"}] else . end)' \
    --arg c "$STOP_AUDIT"
  prompt_hook_group_before=$(group_json "$X/.claude/settings.json" SubagentStop "$STOP_AUDIT")
  out=$(INSTW "$X" --host claude 2>&1)
  eq "JRN-011 a group running the stop audit and a prompt hook is kept as it was (no terminal)" \
    "$(group_json "$X/.claude/settings.json" SubagentStop "$STOP_AUDIT")" "$prompt_hook_group_before"
  check "JRN-011 one Warnings line names the kept group's prompt hook (no terminal)" \
    'warned_once "$out" "$STOP_AUDIT" kept "\"type\":\"prompt\""' "$out"
}

sections_run split_groups matcher_edges

echo "== lint"
shellcheck_files "shellcheck: this suite" "${BASH_SOURCE[0]}"

finish
