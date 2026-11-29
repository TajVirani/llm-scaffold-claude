#!/usr/bin/env bash
# File: Fixtures for the install.sh upgrade suites (install-upgrade, install-upgrade-matchers, install-upgrade-groups):
#   the scaffold under test, install runs that never read the caller's terminal, target snapshots, readers for the
#   Warnings block, and the templates and old installs the matcher-resolution cases upgrade from. Sourced after
#   lib/common.sh and fixtures/claude-settings.sh, then build_scaffold after new_workdir; defines variables and functions
#   only. bash 3.2 compatible.
# Provides:
#   build_scaffold                     sets SC to a committed copy of this repo's install.sh and .agents/ under $WORK
#   INST_FROM SCAFFOLD ARGS...         runs SCAFFOLD's install.sh with no input; INST runs $SC's, INSTW runs $SCW's
#   snap DIR                           one line per file (cksum) and symlink (target) outside .git, sorted
#   new_target DIR                     an empty git repo at DIR
#   clone_target SOURCE DEST           DEST becomes a copy of the target SOURCE
#   warning_lines, warned_about, warned_once, contains_all, mentions_words
#                                      readers for install.sh output, called from check expressions
#   run_with_open_stdin, run_on_pty, detect_pty_form
#                                      runs bounded by a timeout, on an open empty stdin or a pseudo-terminal (set RUN_RC)
#   build_matcher_bases                sets SCO (the old template), SCW (the widened template), OLD_BASE (an install from
#                                      SCO), FOO_BASE (OLD_BASE with the stop audit matcher implementation|foo),
#                                      STOP_AUDIT and USER_STOP_HOOK
# Every install.sh run reads stdin from /dev/null, an open pipe or a pseudo-terminal, never from the caller's terminal, and
# the runs that could wait on input are killed after their timeout, so a prompting installer cannot hang a suite.
# Env: TEST_BASH=<bash binary> runs install.sh under another bash (default: bash).

TEST_BASH=${TEST_BASH:-bash}

# build_scaffold : sets SC to a committed copy of this repo's install.sh and .agents/, so the repo is never written.
build_scaffold() {
  SC=$WORK/scaffold
  mkdir -p "$SC"
  cp "$REPO_ROOT/install.sh" "$SC/install.sh"
  copy_agents "$SC"
  git_init_repo "$SC"
  git_commit_all "$SC" scaffold
}

# INST_FROM SCAFFOLD ARGS... : runs SCAFFOLD's install.sh with no input; INST runs the scaffold under test.
INST_FROM() {
  local scaffold=$1
  shift
  "$TEST_BASH" "$scaffold/install.sh" "$@" </dev/null
}
INST() { INST_FROM "$SC" "$@"; }

# snap DIR : one line per file (cksum) and symlink (target) outside .git, sorted. One cksum call covers every file.
snap() {
  (cd "$1" && {
    find . -path ./.git -prune -o -type f -exec cksum {} +
    find . -path ./.git -prune -o -type l -print | while IFS= read -r f; do printf '%s -> %s\n' "$f" "$(readlink "$f")"; done
  } | LC_ALL=C sort)
}
new_target() { rm -rf "$1"; git_init_repo "$1"; }
# clone_target SOURCE DEST : DEST becomes a copy of the target SOURCE (its .claude symlinks stay links).
clone_target() { rm -rf "$2"; cp -R "$1" "$2"; }

# The five readers below are called from check expressions, which shellcheck cannot see into.
# warning_lines OUTPUT : the "  - " lines of the Warnings block in install.sh output.
# shellcheck disable=SC2329
warning_lines() { printf '%s\n' "$1" | awk '/^Warnings:/ { w = 1; next } w && /^  - / { print; next } { w = 0 }'; }
# shellcheck disable=SC2329
warned_about() { warning_lines "$1" | grep -qF -- "$2"; }
# warned_once OUTPUT STRING... : true when exactly one Warnings line names the first STRING, and it holds every STRING.
# shellcheck disable=SC2329  # called from check expressions, which shellcheck cannot see into
warned_once() {
  local out=$1 lines
  shift
  lines=$(warning_lines "$out" | grep -F -- "$1")
  [ "$(printf '%s\n' "$lines" | grep -c .)" = 1 ] && contains_all "$lines" "$@"
}
# contains_all TEXT STRING... : true when TEXT contains every STRING.
# shellcheck disable=SC2329
contains_all() {
  local text=$1 s
  shift
  for s in "$@"; do printf '%s\n' "$text" | grep -qF -- "$s" || return 1; done
}
# mentions_words TEXT WORD... : true when TEXT has every WORD as a whole word, in any case.
# shellcheck disable=SC2329
mentions_words() {
  local text=$1 w
  shift
  for w in "$@"; do printf '%s\n' "$text" | grep -qiw -- "$w" || return 1; done
}

# The bounded runs below feed CMD from a pipe that hold_open keeps open until CMD's exit code is in a file, so CMD can
# wait on input without ever seeing the end of it. bash's wait on a background pipeline waits for every process in it,
# so the feeder must be stopped (the file created) before the pipeline is reaped.
RUN_SEQ=0
# shellcheck disable=SC2016  # the wrapper's script, run by bash -c
RECORD_RC='rc_file=$1; shift; "$@"; echo "$?" >"$rc_file"'
# hold_open RC_FILE [LINE] : prints LINE and a newline when LINE is given, then keeps stdout open until RC_FILE exists.
hold_open() {
  [ $# -lt 2 ] || printf '%s\n' "$2"
  while [ ! -e "$1" ]; do sleep 0.1; done
}
# finish_run PID SECS RC_FILE : waits up to SECS for the background pipeline ending in PID, killing PID on timeout; then
#   ends its feeder and reaps it. Sets RUN_RC to the exit code in RC_FILE, 124 when killed, "none" when none was written.
finish_run() {
  local pid=$1 secs=$2 rc_file=$3 ticks=0
  RUN_RC=""
  while kill -0 "$pid" 2>/dev/null; do
    if [ "$ticks" -ge $((secs * 10)) ]; then
      kill "$pid" 2>/dev/null
      RUN_RC=124
      break
    fi
    sleep 0.1
    ticks=$((ticks + 1))
  done
  [ -n "$RUN_RC" ] || RUN_RC=$(cat "$rc_file" 2>/dev/null || echo none)
  touch "$rc_file"
  wait
}
# run_with_open_stdin SECS OUT CMD... : runs CMD with stdin an empty pipe that stays open, so any read waits; output to OUT.
#   Killed after SECS. Sets RUN_RC as finish_run does.
run_with_open_stdin() {
  local secs=$1 out=$2 rc_file
  shift 2
  RUN_SEQ=$((RUN_SEQ + 1))
  rc_file=$WORK/run-$RUN_SEQ.rc
  hold_open "$rc_file" | "$TEST_BASH" -c "$RECORD_RC" record-rc "$rc_file" "$@" >"$out" 2>&1 &
  finish_run $! "$secs" "$rc_file"
}

# The form of script(1) that gives a command a pseudo-terminal on this host: util-linux (Linux) or bsd (macOS); "" for none.
PTY_FORM=""
# pty_script_args RC_FILE CMD... : sets PTY_ARGS to the script(1) arguments, in the PTY_FORM form, that run CMD on a
#   pseudo-terminal and then write its exit code to RC_FILE (script(1) does not pass it on everywhere).
pty_script_args() {
  local rc_file=$1
  shift
  set -- "$TEST_BASH" -c "$RECORD_RC" record-rc "$rc_file" "$@"
  case "$PTY_FORM" in
    util-linux) PTY_ARGS=(-qec "$(printf '%q ' "$@")" /dev/null) ;;
    bsd) PTY_ARGS=(-q /dev/null "$@") ;;
  esac
}
# run_on_pty SECS ANSWER OUT CMD... : runs CMD on a pseudo-terminal, typing ANSWER and Enter, the terminal output in OUT.
#   The typed line waits in the terminal until CMD reads it. macOS script(1) passes the end of its own input straight to
#   CMD and does not exit before its input ends, which is why the input must stay open until CMD has finished.
#   Killed after SECS. Sets RUN_RC as finish_run does.
run_on_pty() {
  local secs=$1 answer=$2 out=$3 rc_file
  shift 3
  RUN_SEQ=$((RUN_SEQ + 1))
  rc_file=$WORK/pty-$RUN_SEQ.rc
  pty_script_args "$rc_file" "$@"
  hold_open "$rc_file" "$answer" | script "${PTY_ARGS[@]}" >"$out" 2>&1 &
  finish_run $! "$secs" "$rc_file"
}
# detect_pty_form : sets PTY_FORM to the first script(1) form that gives a command a terminal on stdin and stdout.
detect_pty_form() {
  command -v script >/dev/null 2>&1 || return 1
  for PTY_FORM in util-linux bsd; do
    run_on_pty 10 "" "$WORK/pty-probe.out" "$TEST_BASH" -c 'test -t 0 && test -t 1 && echo on-a-terminal'
    if [ "$RUN_RC" = 0 ] && grep -q on-a-terminal "$WORK/pty-probe.out"; then return 0; fi
  done
  PTY_FORM=""
  return 1
}

# shellcheck disable=SC2329  # called by the suites that source this file
INSTW() { INST_FROM "$SCW" "$@"; }

# build_matcher_bases : the templates and old installs the matcher-resolution cases upgrade from. The template the upgrade
#   goes to gets its stop audit widened here, so these cases hold whether or not the repo's own template has been widened.
build_matcher_bases() {
  SCO=$WORK/sc-old
  cp -R "$SC" "$SCO"
  use_old_claude_settings "$SCO"
  SCW=$WORK/sc-widened
  cp -R "$SC" "$SCW"
  widen_stop_audit_matcher "$SCW/.agents/hooks/claude-settings.template.json"
  OLD_BASE=$WORK/old-base
  new_target "$OLD_BASE"
  INST_FROM "$SCO" "$OLD_BASE" --host claude >/dev/null 2>&1
  STOP_AUDIT=post-implementation-audit.sh
  # shellcheck disable=SC2034  # read by the suites that source this file
  USER_STOP_HOOK=./scripts/notify-stop.sh
  FOO_BASE=$WORK/foo-base
  clone_target "$OLD_BASE" "$FOO_BASE"
  set_group_matcher "$FOO_BASE/.claude/settings.json" SubagentStop "$STOP_AUDIT" 'implementation|foo'
}
