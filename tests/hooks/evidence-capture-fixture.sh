#!/usr/bin/env bash
# Suite: the fixture of tests/hooks/evidence-capture.sh (the suite itself, not the hook it tests).
# Covers: JRN-008 (fixture stays inside itself): evidence-capture.sh, run from a caller checkout whose .git/info/exclude is
#   watched by checksum, leaves that file unchanged; with `git worktree add` made to fail by a git wrapper on PATH, the
#   suite exits non-zero and prints a "setup failed:" line instead of running its checks on a half-built fixture.
# The suite under test and lib/common.sh are copied into a caller checkout inside the temp dir with its own .agents/, so the
#   run never touches this repository.
# shellcheck disable=SC2016  # check expressions are single-quoted and eval'd on purpose
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

new_workdir
CALLER=$WORK/caller
setup_step "create the caller checkout $CALLER" git_init_repo "$CALLER"
setup_step "copy .agents/ into the caller checkout" copy_agents "$CALLER"
setup_step "create the caller's tests folders" mkdir -p "$CALLER/tests/lib" "$CALLER/tests/hooks"
setup_step "copy lib/common.sh into the caller checkout" cp "$TESTS_DIR/lib/common.sh" "$CALLER/tests/lib/common.sh"
setup_step "copy evidence-capture.sh into the caller checkout" \
  cp "$TESTS_DIR/hooks/evidence-capture.sh" "$CALLER/tests/hooks/evidence-capture.sh"
setup_step "commit the caller checkout" git_commit_all "$CALLER" caller
WATCHED_EXCLUDE=$CALLER/.git/info/exclude
setup_step "seed the watched exclude file" exclude_from_git "$CALLER" '# the caller checkout'
exclude_before=$(cksum <"$WATCHED_EXCLUDE")

# The wrapper fails only `git worktree add`, the setup step that comes after the suite writes its exclude line, and logs
# each call so the check below can tell the failure was reached.
REAL_GIT=$(command -v git)
STUB_BIN=$WORK/bin
GIT_CALLS=$WORK/git-calls.log
setup_step "create the git wrapper folder" mkdir -p "$STUB_BIN"
cat >"$STUB_BIN/git" <<STUB
#!/usr/bin/env bash
printf '%s\n' "\$*" >>'$GIT_CALLS'
case " \$* " in
  *" worktree add "*) echo "fatal: worktree add refused by the test wrapper" >&2; exit 1 ;;
esac
exec '$REAL_GIT' "\$@"
STUB
setup_step "make the git wrapper executable" chmod +x "$STUB_BIN/git"

suite_output=$(cd "$CALLER" && PATH="$STUB_BIN:$PATH" bash tests/hooks/evidence-capture.sh 2>&1)
suite_rc=$?

check "JRN-008 the failing worktree setup step was reached" 'grep -q "worktree add" "$GIT_CALLS"' "$suite_output"
eq "JRN-008 the caller checkout's .git/info/exclude is unchanged after the suite ran from it" \
  "$(cksum <"$WATCHED_EXCLUDE")" "$exclude_before"
check "JRN-008 a failing fixture setup step makes the suite exit non-zero" '[ "$suite_rc" -ne 0 ]' "rc=$suite_rc"
check "JRN-008 the suite names the failed setup step" \
  'grep -q "^setup failed: .*worktree" <<<"$suite_output"' "${suite_output: -600}"
check "JRN-008 the suite stops at the failed setup step and prints no result footer" \
  '! grep -q "^RESULT " <<<"$suite_output"' "${suite_output: -600}"

shellcheck_files "shellcheck: evidence-capture.sh and this suite" "$TESTS_DIR/hooks/evidence-capture.sh" "${BASH_SOURCE[0]}"
finish
