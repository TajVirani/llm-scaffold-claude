#!/usr/bin/env bash
# File: Shared test helpers (sourced by every suite; scaffold-only, never installed in a target project).
# Provides: repo paths, tool preflight, a scratch-dir factory, a fixture-project builder that copies
#   .agents/ from this repo, a fixture setup guard, assertion helpers and a result footer. bash 3.2 compatible.
# Usage in a suite:
#   source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
#   preflight                      # exits 2 with a clear message if bash/git/jq/yq v4 are unusable
#   new_workdir                    # sets WORK to a fresh mktemp dir, removed on exit
#   copy_agents "$WORK/proj"       # copies .agents/ from the repo into the fixture
#   t "name" 0 cmd args...         # assert exit code
#   eq "name" "$got" "$want"       # assert equality
#   check "name" 'shell expr'      # assert an eval'd expression is true
#   setup_step "what" cmd args...  # run one fixture setup command; on failure print "setup failed: what" and exit 2
#   md_section FILE "Title"        # the lines of a markdown section, up to the next heading of the same or a higher level
#   has_line "$TEXT" ERE...        # true when one line of TEXT matches every pattern, ignoring case
#   bg_start cmd args...           # run a command in the background, BG_JOBS at a time, keeping its output and exit code
#   bg_collect judge_fn            # wait for them all, then call judge_fn INDEX for each in start order (BG_OUT, BG_RC set)
#   sections_run fn1 fn2 ...       # run independent sections side by side; their output is printed in the order given
#   finish                      # prints "RESULT passed=N failed=M skipped=K xfail=X", exits non-zero on failure

set -uo pipefail

# Parameter expansion instead of dirname: every suite sources this file, and each process start is slow on a loaded machine.
TESTS_LIB_DIR=$(cd "${BASH_SOURCE[0]%/*}" && pwd)
TESTS_DIR=${TESTS_LIB_DIR%/*}
REPO_ROOT=${TESTS_DIR%/*}
AGENTS_SRC="$REPO_ROOT/.agents"
export REPO_ROOT TESTS_DIR AGENTS_SRC

# Tests must not inherit the caller's Claude project dir.
unset CLAUDE_PROJECT_DIR

PASS=0
FAIL=0
SKIP=0
XFAIL=0

ok() { PASS=$((PASS + 1)); printf 'ok   %s\n' "$1"; }
ko() {
  FAIL=$((FAIL + 1))
  printf 'FAIL %s\n' "$1"
  [ -z "${2:-}" ] || printf '       %s\n' "${2:0:600}"
}
skip() { SKIP=$((SKIP + 1)); printf 'skip %s (%s)\n' "$1" "${2:-}"; }

# xfail NAME REASON EXPR : a known script defect (reported, not fixed here). Counts as expected-fail while EXPR is
# false; fails the suite when EXPR starts passing, so the test is updated once the script is fixed.
xfail() {
  if eval "$3"; then
    ko "$1 (unexpectedly passes; drop the xfail)" "$2"
  else
    XFAIL=$((XFAIL + 1))
    printf 'xfail %s (%s)\n' "$1" "$2"
  fi
}

# t NAME EXPECTED_RC CMD... : run a command, compare its exit code.
t() {
  local name=$1 exp=$2 out rc
  shift 2
  out=$("$@" 2>&1)
  rc=$?
  if [ "$rc" = "$exp" ]; then ok "$name"; else ko "$name" "rc=$rc want=$exp: $out"; fi
}

# eq NAME GOT WANT
eq() {
  if [ "$2" = "$3" ]; then ok "$1"; else ko "$1" "got=$2 want=$3"; fi
}

# check NAME EXPR [DETAIL] : eval EXPR in the caller's shell; true means pass.
check() {
  if eval "$2"; then ok "$1"; else ko "$1" "${3:-}"; fi
}

# finish : footer that run-all.sh parses; non-zero when anything failed.
finish() {
  printf '\nRESULT passed=%s failed=%s skipped=%s xfail=%s\n' "$PASS" "$FAIL" "$SKIP" "$XFAIL"
  [ "$FAIL" -eq 0 ]
  exit $?
}

# preflight : require bash 3.2+, git, jq and mikefarah yq v4. Exit 2 with install hints otherwise.
preflight() {
  local missing=0 v
  if [ "${BASH_VERSINFO[0]}" -lt 3 ]; then
    echo "preflight: bash 3.2 or newer required (found $BASH_VERSION)" >&2
    missing=1
  fi
  command -v git >/dev/null 2>&1 || { echo "preflight: git not found on PATH" >&2; missing=1; }
  command -v jq >/dev/null 2>&1 || { echo "preflight: jq not found on PATH (brew install jq)" >&2; missing=1; }
  if ! command -v yq >/dev/null 2>&1; then
    echo "preflight: yq not found on PATH (mikefarah yq v4: https://github.com/mikefarah/yq)" >&2
    missing=1
  else
    v=$(yq --version 2>&1)
    case "$v" in
      *mikefarah*version\ v4.* | *mikefarah*version\ 4.*) ;;
      *) echo "preflight: yq is not mikefarah yq v4 (got: $v)" >&2; missing=1 ;;
    esac
  fi
  [ "$missing" -eq 0 ] || exit 2
}

# have_shellcheck : true when shellcheck is on PATH.
have_shellcheck() { command -v shellcheck >/dev/null 2>&1; }

# Lint helper: shellcheck_files NAME FILE... : one assertion; skipped with a message when shellcheck is missing.
shellcheck_files() {
  local name=$1 out
  shift
  if ! have_shellcheck; then skip "$name" "shellcheck not installed"; return; fi
  if out=$(shellcheck -x -P SCRIPTDIR "$@" 2>&1); then ok "$name"; else ko "$name" "$out"; fi
}

# new_workdir : sets WORK (physical path) to a fresh temp dir, removed when the suite exits.
new_workdir() {
  WORK=$(mktemp -d "${TMPDIR:-/tmp}/scaffold-test.XXXXXX") || exit 2
  WORK=$(cd "$WORK" && pwd -P)
  # shellcheck disable=SC2064
  trap "rm -rf '$WORK'" EXIT
  export WORK
}

# copy_agents DEST : copy this repo's .agents/ into DEST/.agents (DEST is created).
copy_agents() {
  mkdir -p "$1"
  cp -R "$AGENTS_SRC" "$1/.agents"
}

# git_init_repo DIR : git init (branch main) with a test identity; fails when any step does.
git_init_repo() {
  mkdir -p "$1" &&
    git init -q -b main "$1" &&
    git -C "$1" config user.email t@t.invalid &&
    git -C "$1" config user.name tester
}

# git_commit_all DIR MESSAGE
git_commit_all() {
  git -C "$1" add -A >/dev/null
  git -C "$1" commit -q --allow-empty -m "$2"
}

# make_fixture_repo DIR : git repo with a committed copy of .agents/ (the standard hook/script fixture); fails when any step does.
make_fixture_repo() {
  git_init_repo "$1" &&
    copy_agents "$1" &&
    git_commit_all "$1" init
}

# setup_step WHAT CMD... : run one fixture setup command. When it fails, print "setup failed: WHAT" and its output and stop
#   the suite with exit 2: checks run on a half-built fixture would report passes and failures that say nothing.
setup_step() {
  local what=$1 output
  shift
  if ! output=$("$@" 2>&1); then
    printf 'setup failed: %s\n' "$what"
    [ -z "$output" ] || printf '       %s\n' "${output:0:600}"
    exit 2
  fi
}

# exclude_from_git REPO PATTERN : append PATTERN to the info/exclude file of REPO's own git directory. The path is resolved
#   absolutely from REPO, because a relative one would land in whatever checkout the suite was started from.
exclude_from_git() {
  local common_dir
  common_dir=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir) &&
    mkdir -p "$common_dir/info" &&
    printf '%s\n' "$2" >>"$common_dir/info/exclude"
}

# md_section FILE TITLE_PREFIX : the lines of markdown FILE ("-" for stdin) under the first heading whose title starts with
#   TITLE_PREFIX, up to the next heading of the same or a higher level; the heading line itself is left out. Lines inside
#   fenced code blocks are never headings, so a `# comment` in a shell block does not end the section. Prints nothing when
#   FILE does not exist or holds no such heading.
md_section() {
  [ "$1" = - ] || [ -f "$1" ] || return 0
  awk -v prefix="$2" '
    /^(```|~~~)/ { fenced = !fenced }
    !fenced && /^#+ / {
      match($0, /^#+/); level = RLENGTH; title = substr($0, level + 2)
      if (start_level && level <= start_level) exit
      if (!start_level && index(title, prefix) == 1) { start_level = level; next }
    }
    start_level { print }' "$1"
}

# has_line TEXT PATTERN... : true when one line of TEXT matches every extended regex PATTERN, ignoring case. A markdown
#   paragraph or list item is one line in the skill files, so a line is the unit one statement lives in.
has_line() {
  local lines=$1 pattern
  shift
  for pattern in "$@"; do
    lines=$(grep -iE -- "$pattern" <<<"$lines") || return 1
  done
}

# SESSION_START_CLOCK : the SECONDS value suites start session-start-resume.sh with (SECONDS=$SESSION_START_CLOCK bash ...).
#   bash takes SECONDS from the environment, so the hook's time budget, which stops it reading specs after a few seconds,
#   is never reached, and what a check sees listed does not depend on how loaded the machine is.
SESSION_START_CLOCK=-1000000
export SESSION_START_CLOCK

# Background runs. A suite that judges many runs of a command against a fixture none of them changes waits mostly on
#   process starts, so running several at once shortens it without changing a verdict. bg_collect judges in start order,
#   so the output reads as a serial run's would.
BG_COUNT=0
BG_RUNNING=0
BG_JOBS=${BG_JOBS:-8}

# bg_start INPUT CMD... : run CMD in a background subshell with INPUT on its stdin, keeping its stdout, stderr and exit
#   code. CMD may be a shell function. At most BG_JOBS run at once; the next start waits for the running batch to end.
bg_start() {
  local input=$1 dir=${WORK:?bg_start needs new_workdir}/bg index=$BG_COUNT
  shift
  [ -d "$dir" ] || mkdir -p "$dir"
  printf '%s' "$input" >"$dir/$index.in"
  ("$@" <"$dir/$index.in" >"$dir/$index.out" 2>"$dir/$index.err"; echo "$?" >"$dir/$index.rc") &
  BG_COUNT=$((index + 1))
  BG_RUNNING=$((BG_RUNNING + 1))
  if [ "$BG_RUNNING" -ge "$BG_JOBS" ]; then
    wait
    BG_RUNNING=0
  fi
}

# bg_collect JUDGE_FN : wait for every run bg_start began, then call JUDGE_FN INDEX for each, in start order, with BG_OUT,
#   BG_ERR and BG_RC holding that run's stdout, stderr and exit code (as $(...) would give them). Starts the next batch at 0.
bg_collect() {
  local judge=$1 dir=$WORK/bg index
  wait
  BG_RUNNING=0
  # shellcheck disable=SC2034  # BG_OUT, BG_ERR and BG_RC are read by the judge function
  for ((index = 0; index < BG_COUNT; index++)); do
    BG_OUT=$(<"$dir/$index.out")
    BG_ERR=$(<"$dir/$index.err")
    BG_RC=$(<"$dir/$index.rc")
    "$judge" "$index"
  done
  BG_COUNT=0
}

# sections_run FN... : run each section function at once, each in its own background subshell, then print each one's output
#   in the order given and add its counts to the suite's. Each section must build or copy its own fixture, since they run
#   side by side. A section stopped by setup_step stops the suite with exit 2 once the outputs are printed; a section that
#   ends any other way before its last check, or runs no check at all, counts as one failure.
sections_run() {
  local dir=${WORK:?sections_run needs new_workdir}/sections fn index=0 line counts rc setup_failed=0 p f s x
  mkdir -p "$dir"
  for fn in "$@"; do
    declare -F "$fn" >/dev/null || { printf 'sections_run: %s is not a function\n' "$fn" >&2; exit 2; }
  done
  for fn in "$@"; do
    # shellcheck disable=SC2030  # each section counts from zero in its subshell; the totals come back through its log
    (
      (
        PASS=0 FAIL=0 SKIP=0 XFAIL=0
        "$fn"
        printf 'SECTION-COUNTS %s %s %s %s\n' "$PASS" "$FAIL" "$SKIP" "$XFAIL"
      ) >"$dir/$index.log" 2>&1
      echo "$?" >"$dir/$index.rc"
    ) &
    index=$((index + 1))
  done
  wait
  index=0
  for fn in "$@"; do
    counts=""
    while IFS= read -r line; do
      case "$line" in
        "SECTION-COUNTS "*) counts=${line#SECTION-COUNTS } ;;
        *) printf '%s\n' "$line" ;;
      esac
    done <"$dir/$index.log"
    rc=$(<"$dir/$index.rc")
    if [ -n "$counts" ]; then
      read -r p f s x <<<"$counts"
      # shellcheck disable=SC2031  # these are the suite's own counts, not the subshell's
      PASS=$((PASS + p)) FAIL=$((FAIL + f)) SKIP=$((SKIP + s)) XFAIL=$((XFAIL + x))
      [ $((p + f + s + x)) -gt 0 ] || ko "section $fn ran no check"
    elif [ "$rc" = 2 ]; then
      setup_failed=1
    else
      ko "section $fn ended before its last check (exit $rc)"
    fi
    index=$((index + 1))
  done
  [ "$setup_failed" -eq 0 ] || exit 2
}

# install_gitignore_lines : print the lines install.sh writes into a target project's .gitignore, read from install.sh itself,
#   so a fixture ignores every workflow file the installed block would, including any line the block gains later.
install_gitignore_lines() {
  (
    # shellcheck source=../../.agents/lib/workflow-paths.sh
    . "$AGENTS_SRC/lib/workflow-paths.sh"
    eval "$(grep '^GI_ENTRIES=' "$REPO_ROOT/install.sh")"
    printf '%s\n' "${GI_ENTRIES[@]}"
  )
}

# Exported locations of the components under test.
FW_SKILL="$AGENTS_SRC/skills/feature-workflow"
HOOKS_DIR="$AGENTS_SRC/hooks"
export FW_SKILL HOOKS_DIR
