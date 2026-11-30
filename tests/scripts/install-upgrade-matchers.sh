#!/usr/bin/env bash
# Suite: install.sh (repo root): matcher resolution on an upgrade, without a terminal, by --matchers and at the prompt.
# Covers: matcher resolution on an upgrade to a template whose stop audit matches implementation|integration, from an old
#   install with user groups: JRN-011 without a terminal (template-only group merged, mixed group kept, match-all and
#   covering groups untouched, a Warnings line per merged or kept group, a third run writes nothing); JRN-012
#   --matchers=merge|replace|keep (one Warnings line per group, naming the mode), a bad mode, --dry-run with and without
#   --matchers (writes nothing, previews, never reads stdin), --force alone, a matcher that is not a plain alternation never
#   merged, a template matcher that is not a plain alternation never merged; JRN-013 the prompt at a pseudo-terminal
#   (script(1); skipped when no form of it works): its text, Enter merges, r replaces, k keeps, a mixed group's prompt
#   lists every hook, Enter keeps under a non-plain template matcher. JRN-008: the JRN-011 third run exits 0 as well as
#   writing nothing. Groups that run two template groups' commands and the other edges are in install-upgrade-groups.
# The scaffold under test is a copy of this repo's install.sh and .agents/ inside the fixture, so the repo is never written.
# Every install.sh run reads stdin from /dev/null, an open pipe or a pseudo-terminal, never from the caller's terminal, and
# the runs that could wait on input are killed after 120 s, so a prompting installer cannot hang the suite.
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

echo "== matcher resolution fixtures: the template upgraded to and the old install"
# WAIT_LIMIT : seconds a run that could wait on input gets before it is killed. A prompting installer would wait for ever, so
#   any limit catches it; this one is long enough for an install on a machine loaded by a full parallel run.
WAIT_LIMIT=120
build_matcher_bases
eq "the widened template's stop audit matches implementation|integration" \
  "$(stop_audit_matchers "$SCW/.agents/hooks/claude-settings.template.json")" 'implementation|integration'
eq "the implementation|foo target's stop audit matcher" "$(stop_audit_matchers "$FOO_BASE/.claude/settings.json")" 'implementation|foo'

# Each section upgrades its own clones of the bases above (the prompt cases reuse the non-plain template scaffold), so
#   sections_run runs them side by side.
no_terminal() {
  echo "== no terminal: template-only group merged, mixed group kept, match-all and covering groups untouched (JRN-011)"
  N=$WORK/no-terminal
  NS=$N/.claude/settings.json
  clone_target "$OLD_BASE" "$N"
  add_stop_audit_group "$NS" reviewer "$USER_STOP_HOOK"
  drop_group_matcher "$NS" PostToolUseFailure evidence-capture.sh
  set_group_matcher "$NS" PostToolUse evidence-capture.sh '*'
  set_group_matcher "$NS" PreToolUse pre-launch.sh ''
  set_group_matcher "$NS" PreToolUse worktree-write-guard.sh 'NotebookEdit|Edit|Write|Bash|MultiEdit'
  match_all_groups() {
    group_json "$NS" PostToolUseFailure evidence-capture.sh
    group_json "$NS" PostToolUse evidence-capture.sh
    group_json "$NS" PreToolUse pre-launch.sh
  }
  mixed_before=$(group_json "$NS" SubagentStop "$USER_STOP_HOOK")
  match_all_before=$(match_all_groups)
  covering_before=$(group_json "$NS" PreToolUse worktree-write-guard.sh)
  check "JRN-011 the fixture has three match-all groups: no matcher, \"*\" and \"\"" \
    '[ "$(printf "%s\n" "$match_all_before" | jq -s -c "map(.matcher)")" = "[null,\"*\",\"\"]" ]' "$match_all_before"
  out=$(INSTW "$N" --host claude 2>&1)
  eq "JRN-011 the upgrade without a terminal exits 0" "$?" 0
  eq "JRN-011 the template-only stop-audit group is merged to implementation|integration, the mixed group keeps reviewer" \
    "$(group_matchers "$NS" SubagentStop "$STOP_AUDIT")" "$(printf '%s\n%s' 'implementation|integration' reviewer)"
  eq "JRN-011 no SubagentStop group is added" "$(jq '.hooks.SubagentStop | length' "$NS")" 2
  eq "JRN-011 one SubagentStop group runs the stop audit alone" \
    "$(jq '[.hooks.SubagentStop[] | select(.hooks | length == 1 and (.[0].command | contains("post-implementation-audit.sh")))] | length' "$NS")" 1
  eq "JRN-011 the mixed group is kept as it was" "$(group_json "$NS" SubagentStop "$USER_STOP_HOOK")" "$mixed_before"
  eq "JRN-011 the match-all groups are untouched" "$(match_all_groups)" "$match_all_before"
  eq "JRN-011 the covering group is untouched" "$(group_json "$NS" PreToolUse worktree-write-guard.sh)" "$covering_before"
  check "JRN-011 a Warnings line names the merged matcher implementation|integration" \
    'warned_about "$out" "implementation|integration"' "$out"
  check "JRN-011 a Warnings line names the kept mixed group's matcher reviewer" 'warned_about "$out" reviewer' "$out"
  check "JRN-011 no Warnings line names a hook of a match-all or covering group" \
    '! warning_lines "$out" | grep -qE "evidence-capture|pre-launch|worktree-write-guard"' "$out"
  before=$(snap "$N")
  INSTW "$N" --host claude >/dev/null 2>&1
  eq "JRN-008 the JRN-011 third run exits 0" "$?" 0
  eq "JRN-011 a third run writes nothing" "$(snap "$N")" "$before"
}

matchers_flag() {
  echo "== --matchers answers every group; --dry-run previews; --force alone; a non-plain matcher (JRN-012)"
  for mode_and_matcher in 'merge implementation|foo|integration' 'replace implementation|integration' 'keep implementation|foo'; do
    mode=${mode_and_matcher%% *}
    want=${mode_and_matcher#* }
    X=$WORK/matchers-$mode
    clone_target "$FOO_BASE" "$X"
    out=$(INSTW "$X" --host claude "--matchers=$mode" 2>&1)
    eq "JRN-012 --matchers=$mode exits 0" "$?" 0
    eq "JRN-012 --matchers=$mode leaves the stop-audit matcher $want" \
      "$(group_matchers "$X/.claude/settings.json" SubagentStop "$STOP_AUDIT")" "$want"
    check "JRN-012 --matchers=$mode: one Warnings line names the stop-audit group, the mode and the matcher $want" \
      'warned_once "$out" "$STOP_AUDIT" "--matchers=$mode" "$want"' "$out"
  done

  X=$WORK/matchers-bogus
  clone_target "$FOO_BASE" "$X"
  before=$(snap "$X")
  out=$(INSTW "$X" --host claude --matchers=bogus 2>&1)
  eq "JRN-012 --matchers=bogus exits 2" "$?" 2
  check "JRN-012 the --matchers=bogus error names merge, replace and keep" 'mentions_words "$out" merge replace keep' "$out"
  eq "JRN-012 --matchers=bogus writes nothing" "$(snap "$X")" "$before"

  for dry_case in 'default implementation|foo|integration' 'replace implementation|integration'; do
    mode=${dry_case%% *}
    want=${dry_case#* }
    X=$WORK/dry-$mode
    clone_target "$FOO_BASE" "$X"
    before=$(snap "$X")
    if [ "$mode" = default ]; then
      label="--dry-run without --matchers"
      run_with_open_stdin "$WAIT_LIMIT" "$X.out" "$TEST_BASH" "$SCW/install.sh" "$X" --host claude --dry-run
    else
      label="--dry-run --matchers=$mode"
      run_with_open_stdin "$WAIT_LIMIT" "$X.out" "$TEST_BASH" "$SCW/install.sh" "$X" --host claude --dry-run "--matchers=$mode"
    fi
    out=$(cat "$X.out")
    eq "JRN-012 $label ends within $WAIT_LIMIT s on an open, empty stdin, with exit 0" "$RUN_RC" 0
    eq "JRN-012 $label writes nothing" "$(snap "$X")" "$before"
    check "JRN-012 $label previews the matcher $want" 'printf "%s\n" "$out" | grep -qF -- "$want"' "$out"
  done

  X=$WORK/force-alone
  clone_target "$FOO_BASE" "$X"
  t "JRN-012 --force alone exits 0" 0 INSTW "$X" --host claude --force
  eq "JRN-012 --force alone sets the matcher as the no-terminal rule does (merged)" \
    "$(group_matchers "$X/.claude/settings.json" SubagentStop "$STOP_AUDIT")" 'implementation|foo|integration'

  NON_PLAIN_BASE=$WORK/non-plain-base
  clone_target "$OLD_BASE" "$NON_PLAIN_BASE"
  set_group_matcher "$NON_PLAIN_BASE/.claude/settings.json" SubagentStop "$STOP_AUDIT" '(a|b)c'
  for how in no-terminal matchers-merge; do
    X=$WORK/non-plain-$how
    clone_target "$NON_PLAIN_BASE" "$X"
    if [ "$how" = no-terminal ]; then
      out=$(INSTW "$X" --host claude 2>&1)
    else
      out=$(INSTW "$X" --host claude --matchers=merge 2>&1)
    fi
    got=$(group_matchers "$X/.claude/settings.json" SubagentStop "$STOP_AUDIT")
    check "JRN-012 the non-plain matcher (a|b)c is kept ($how)" '[ "$got" = "(a|b)c" ]' "got=$got"
    if [ "$how" = no-terminal ]; then
      check "JRN-012 a Warnings line names the non-plain matcher (a|b)c (no terminal)" 'warned_about "$out" "(a|b)c"' "$out"
    fi
  done
}

non_plain_template_and_prompt() {
  echo "== a template matcher that is not a plain | list is never merged (JRN-012)"
  SCN=$WORK/sc-non-plain-template
  NON_PLAIN_TEMPLATE_MATCHER='^(implementation|integration)$'
  cp -R "$SC" "$SCN"
  set_group_matcher "$SCN/.agents/hooks/claude-settings.template.json" SubagentStop "$STOP_AUDIT" "$NON_PLAIN_TEMPLATE_MATCHER"
  X=$WORK/non-plain-template
  clone_target "$FOO_BASE" "$X"
  out=$(INST_FROM "$SCN" "$X" --host claude --matchers=merge 2>&1)
  eq "JRN-012 --matchers=merge keeps implementation|foo under a non-plain template matcher" \
    "$(group_matchers "$X/.claude/settings.json" SubagentStop "$STOP_AUDIT")" 'implementation|foo'
  check "JRN-012 one Warnings line says the template matcher is not a plain | list" \
    'warned_once "$out" "$STOP_AUDIT" "since the template matcher" "not a plain | list"' "$out"

  echo "== the prompt at a terminal (JRN-013)"
  # pty_upgrade NAME ANSWER TARGET : upgrades a copy of TARGET at $WORK/pty-NAME on a pseudo-terminal, typing ANSWER.
  #   Sets PTY_DIR and PTY_OUT (what the terminal showed), and RUN_RC.
  pty_upgrade() {
    PTY_DIR=$WORK/pty-$1
    clone_target "$3" "$PTY_DIR"
    run_on_pty "$WAIT_LIMIT" "$2" "$PTY_DIR.out" "$TEST_BASH" "$SCW/install.sh" "$PTY_DIR" --host claude
    PTY_OUT=$(cat "$PTY_DIR.out")
  }
  pty_matcher() { group_matchers "$PTY_DIR/.claude/settings.json" SubagentStop "$STOP_AUDIT"; }
  MIXED_BASE=$WORK/mixed-base
  clone_target "$FOO_BASE" "$MIXED_BASE"
  add_user_hook "$MIXED_BASE/.claude/settings.json" SubagentStop "$STOP_AUDIT" "$USER_STOP_HOOK"
  if ! detect_pty_form; then
    for case_name in "Enter merges" "r replaces" "k keeps" "a mixed group's prompt lists every hook" \
      "Enter keeps a group whose template matcher is not a plain | list"; do
      skip "JRN-013 $case_name" "neither script -qec (util-linux) nor script -q /dev/null (macOS) gives a pseudo-terminal here"
    done
  else
    pty_upgrade enter "" "$FOO_BASE"
    eq "JRN-013 Enter: the upgrade ends within $WAIT_LIMIT s with exit 0" "$RUN_RC" 0
    check "JRN-013 the prompt names the event SubagentStop and the command $STOP_AUDIT" \
      'contains_all "$PTY_OUT" SubagentStop "$STOP_AUDIT"' "$PTY_OUT"
    check "JRN-013 the prompt shows the current, replace and merge lines" \
      'mentions_words "$PTY_OUT" current replace merge && contains_all "$PTY_OUT" "implementation|foo" "implementation|integration" "implementation|foo|integration"' \
      "$PTY_OUT"
    eq "JRN-013 Enter merges" "$(pty_matcher)" 'implementation|foo|integration'

    pty_upgrade replace r "$FOO_BASE"
    eq "JRN-013 r: the upgrade ends within $WAIT_LIMIT s with exit 0" "$RUN_RC" 0
    eq "JRN-013 r replaces" "$(pty_matcher)" 'implementation|integration'

    pty_upgrade keep k "$FOO_BASE"
    eq "JRN-013 k: the upgrade ends within $WAIT_LIMIT s with exit 0" "$RUN_RC" 0
    eq "JRN-013 k keeps" "$(pty_matcher)" 'implementation|foo'

    mixed_before=$(group_json "$MIXED_BASE/.claude/settings.json" SubagentStop "$STOP_AUDIT")
    pty_upgrade mixed-keep k "$MIXED_BASE"
    eq "JRN-013 mixed group, k: the upgrade ends within $WAIT_LIMIT s with exit 0" "$RUN_RC" 0
    check "JRN-013 a mixed group's prompt lists every hook in it" 'contains_all "$PTY_OUT" "$STOP_AUDIT" "$USER_STOP_HOOK"' "$PTY_OUT"
    eq "JRN-013 k keeps the mixed group as it was" "$(group_json "$PTY_DIR/.claude/settings.json" SubagentStop "$STOP_AUDIT")" "$mixed_before"

    PTY_DIR=$WORK/pty-non-plain-template
    clone_target "$FOO_BASE" "$PTY_DIR"
    run_on_pty "$WAIT_LIMIT" "" "$PTY_DIR.out" "$TEST_BASH" "$SCN/install.sh" "$PTY_DIR" --host claude
    PTY_OUT=$(cat "$PTY_DIR.out")
    eq "JRN-013 non-plain template matcher, Enter: the upgrade ends within $WAIT_LIMIT s with exit 0" "$RUN_RC" 0
    check "JRN-013 the prompt says merge is not offered since the template matcher is not a plain | list" \
      'contains_all "$PTY_OUT" "merge:   not offered, since the template matcher"' "$PTY_OUT"
    eq "JRN-013 Enter keeps a group whose template matcher is not a plain | list" "$(pty_matcher)" 'implementation|foo'
  fi
}


sections_run no_terminal matchers_flag non_plain_template_and_prompt

echo "== lint"
shellcheck_files "shellcheck: this suite and fixtures/install-upgrade.sh" "${BASH_SOURCE[0]}" "$TESTS_DIR/fixtures/install-upgrade.sh"

finish
