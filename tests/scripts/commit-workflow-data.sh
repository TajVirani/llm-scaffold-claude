#!/usr/bin/env bash
# Suite: commit-workflow-data.sh (feature-workflow/scripts), committing the main session's workflow data on the spec branch.
# Covers: the spec folder, gate evidence, deferred items, decisions and the work-backlog committed together; gitignored .step and
#   .worktrees/ left out; another spec's draft folder and an initiative folder left untracked; other staged work left staged and
#   uncommitted; a file name with spaces and non-ASCII committed; local state that is not gitignored refused;
#   a deleted workflow file committed as a deletion; nothing to commit; a run from a task worktree committing in the
#   main checkout; refusals off the spec branch and during a merge; usage errors. JRN-006: each spec folder form gives the
#   exit code and message it gave before the shared normaliser. 00020 JRN-007: a late backlog line for a spec in the Done
#   folder committed on the spec branch under the given subject, and refused off it. JRN-004 (spec 00018): browser-suite
#   evidence the real evidence-capture hook filed beside a toolchain record is left out of the commit, the toolchain record
#   is committed.
# shellcheck disable=SC2016  # check expressions are single-quoted and eval'd on purpose
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
# shellcheck source=../fixtures/workflow-folders.sh
source "$TESTS_DIR/fixtures/workflow-folders.sh"
preflight

CW="$FW_SKILL/scripts/commit-workflow-data.sh"
SPECD=.workflow/specs/001-alpha
new_workdir

shellcheck_files "shellcheck commit-workflow-data.sh" "$CW"
check "commit-workflow-data.sh is executable" '[ -x "$CW" ]'

# Fixture: a project on its spec branch with a committed spec and the workflow gitignore block.
P=$WORK/proj
git_init_repo "$P"
mkdir -p "$P/$SPECD" "$P/src"
cp "$FW_SKILL/assets/spec.md" "$P/$SPECD/spec.md"
yq --front-matter=process -i '.spec_branch = "spec/001-alpha"' "$P/$SPECD/spec.md"
printf 'tasks: []\n' >"$P/$SPECD/tasks.md"
printf '.workflow/specs/*/.step\n.workflow/.worktrees/\n.workflow/.handoff/\n' >"$P/.gitignore"
echo 'code' >"$P/src/app.sh"
git_commit_all "$P" "Spec 001-alpha"
git -C "$P" switch -q -c spec/001-alpha

CWD() { bash "$CW" "$@" 2>&1; }

# Workflow writes made by the main session during Phase 3.
echo 'T1 in progress' >>"$P/$SPECD/tasks.md"
mkdir -p "$P/$SPECD/artifacts/T1" "$P/.workflow/deferred" "$P/.workflow/decisions/adr" "$P/.workflow/specs/work-backlog"
echo '{"status":"pass"}' >"$P/$SPECD/artifacts/T1/toolchain.json"
echo 'notes' >"$P/$SPECD/artifacts/T1/run notes é.txt"
mkdir -p "$P/.workflow/.handoff"
echo 'handoff' >"$P/.workflow/.handoff/001-alpha.md"
echo 'shelved' >"$P/.workflow/deferred/later.md"
echo 'adr' >"$P/.workflow/decisions/adr/0002-x.md"
echo 'item' >"$P/.workflow/specs/work-backlog/item.md"
printf 'step: "3.16"\n' >"$P/$SPECD/.step"
mkdir -p "$P/.workflow/.worktrees/s001_t1"
echo 'wip' >"$P/.workflow/.worktrees/s001_t1/x"
mkdir -p "$P/.workflow/specs/002-beta" "$P/.workflow/initiatives/001-big"
echo 'draft' >"$P/.workflow/specs/002-beta/spec.md"
echo 'ini' >"$P/.workflow/initiatives/001-big/initiative.md"
echo 'staged code' >>"$P/src/app.sh"
git -C "$P" add src/app.sh

mkdir -p "$P/.workflow/.standards-staging" && echo 'x' >"$P/.workflow/.standards-staging/rules.md"
out=$(CWD "$SPECD" -m "leak" --cwd "$P"); rc=$?
check "local state not gitignored: refused, exit 2" '[ $rc -eq 2 ] && [[ "$out" == *"not gitignored: .workflow/.standards-staging/"* ]]' "rc=$rc $out"
check "a refused run stages nothing" '[ "$(git -C "$P" diff --cached --name-only)" = src/app.sh ]'
rm -rf "$P/.workflow/.standards-staging"

out=$(CWD "$SPECD" -m "Wave 1 start for 001-alpha" --cwd "$P"); rc=$?
check "commits and exits 0" '[ $rc -eq 0 ] && [[ "$out" == "committed "* ]]' "rc=$rc $out"
files=$(git -C "$P" show --name-only --format= HEAD)
check "the commit holds the spec folder, evidence, deferred, decisions and work-backlog" \
  '(for f in $SPECD/tasks.md $SPECD/artifacts/T1/toolchain.json .workflow/deferred/later.md .workflow/decisions/adr/0002-x.md .workflow/specs/work-backlog/item.md; do grep -qx "$f" <<<"$files" || exit 1; done)' "$files"
check "a file name with spaces and non-ASCII is committed" \
  'git -C "$P" -c core.quotePath=false show --name-only --format= HEAD | grep -qx "$SPECD/artifacts/T1/run notes é.txt"' "$files"
check "the commit leaves out .step, .worktrees/ and .handoff/" \
  '! grep -q -e "\.step$" -e "\.worktrees/" -e "\.handoff/" <<<"$files"' "$files"
check "the commit leaves out another spec and an initiative" '! grep -q -e "002-beta" -e "initiatives/" <<<"$files"' "$files"
check "the commit leaves out staged code" '! grep -q "src/app.sh" <<<"$files"' "$files"
eq "the commit message is the one given" "$(git -C "$P" log -1 --format=%B)" "Wave 1 start for 001-alpha"
check "staged code stays staged" 'git -C "$P" diff --cached --name-only | grep -qx src/app.sh'
check "the other spec stays untracked" 'git -C "$P" status --porcelain | grep -q "^?? .workflow/specs/002-beta/"'

out=$(CWD "$SPECD" -m "again" --cwd "$P"); rc=$?
check "nothing new: exit 0, nothing to commit" '[ $rc -eq 0 ] && [ "$out" = "nothing to commit" ]' "rc=$rc $out"
git -C "$P" commit -q -m "code"

# A run from a task worktree commits in the main checkout; a deletion is committed.
git -C "$P" worktree add -q "$P/.workflow/.worktrees/s001_t2" -b task/001-alpha/T02-x spec/001-alpha
rm "$P/.workflow/deferred/later.md"
echo 'T1 done' >>"$P/$SPECD/tasks.md"
out=$(CWD "$SPECD" -m "Wave 1 merged for 001-alpha" --cwd "$P/.workflow/.worktrees/s001_t2"); rc=$?
check "from a task worktree: commits in the main checkout" '[ $rc -eq 0 ] && [[ "$out" == "committed "* ]]' "rc=$rc $out"
check "the deletion is committed" 'git -C "$P" show --name-status --format= HEAD | grep -q "^D.*\.workflow/deferred/later.md"'
eq "the task branch is unchanged" "$(git -C "$P" rev-parse task/001-alpha/T02-x)" "$(git -C "$P" rev-parse HEAD~1)"

# Refusals.
git -C "$P" worktree remove "$P/.workflow/.worktrees/s001_t2"
git -C "$P" switch -q main
out=$(CWD "$SPECD" -m "x" --cwd "$P"); rc=$?
check "off the spec branch: refused, exit 1" '[ $rc -eq 1 ] && [[ "$out" == *"not the spec branch spec/001-alpha"* ]]' "rc=$rc $out"
git -C "$P" switch -q --detach spec/001-alpha
out=$(CWD "$SPECD" -m "x" --cwd "$P"); rc=$?
check "on a detached HEAD: refused, exit 1" '[ $rc -eq 1 ] && [[ "$out" == *"a detached HEAD"* ]]' "rc=$rc $out"
git -C "$P" switch -q spec/001-alpha
echo 'main side' >"$P/src/conflict.sh"
git -C "$P" add src/conflict.sh && git -C "$P" commit -q -m "spec side"
git -C "$P" switch -q -c side HEAD~1 && echo 'other side' >"$P/src/conflict.sh"
git -C "$P" add src/conflict.sh && git -C "$P" commit -q -m "side"
git -C "$P" switch -q spec/001-alpha
git -C "$P" merge -q side >/dev/null 2>&1
out=$(CWD "$SPECD" -m "x" --cwd "$P"); rc=$?
check "during a merge: refused, exit 1" '[ $rc -eq 1 ] && [[ "$out" == *"merge, cherry-pick or revert is in progress"* ]]' "rc=$rc $out"
git -C "$P" merge --abort

echo "== JRN-004 browser-suite evidence filed by the hook is left out of the commit"
# A project with the installed gitignore block, on its spec branch, where a run-toolchain browser-suite run left its toolchain
# record and the evidence-capture hook filed the run's evidence into the same task folder.
EVIDENCE_PROJ=$WORK/evidence-proj
git_init_repo "$EVIDENCE_PROJ"
mkdir -p "$EVIDENCE_PROJ/$SPECD"
cp "$FW_SKILL/assets/spec.md" "$EVIDENCE_PROJ/$SPECD/spec.md"
yq --front-matter=process -i '.spec_branch = "spec/001-alpha"' "$EVIDENCE_PROJ/$SPECD/spec.md"
install_gitignore_lines >"$EVIDENCE_PROJ/.gitignore"
git_commit_all "$EVIDENCE_PROJ" "Spec 001-alpha"
git -C "$EVIDENCE_PROJ" switch -q -c spec/001-alpha
EVID=$SPECD/artifacts/T9
mkdir -p "$EVIDENCE_PROJ/$EVID" "$EVIDENCE_PROJ/test-results/e2e"
echo '{"status":"fail"}' >"$EVIDENCE_PROJ/$EVID/toolchain.json"
echo 'e2e: fail' >"$EVIDENCE_PROJ/$EVID/toolchain.txt"
echo png >"$EVIDENCE_PROJ/test-results/e2e/test-failed-1.png"
jq -n --arg shot "$EVIDENCE_PROJ/test-results/e2e/test-failed-1.png" '
  { config: {}, stats: {expected: 0, unexpected: 2, flaky: 0, skipped: 0},
    suites: [ { title: "journeys.spec.ts", file: "e2e/journeys.spec.ts", specs: [
      { title: "JRN-001 journey", file: "e2e/journeys.spec.ts", line: 3, tags: ["JRN-001"],
        tests: [ { projectName: "chromium", status: "unexpected", results: [ { retry: 0, status: "failed", attachments: [
          {name: "screenshot", contentType: "image/png", path: $shot} ] } ] } ] },
      { title: "header renders", file: "e2e/journeys.spec.ts", line: 9, tags: [],
        tests: [ { projectName: "chromium", status: "unexpected", results: [ { retry: 0, status: "failed", attachments: [
          {name: "screenshot", contentType: "image/png", path: $shot} ] } ] } ] } ] } ] }' >"$EVIDENCE_PROJ/test-results/e2e-results.json"
jq -cn --arg d "$EVIDENCE_PROJ" --arg c ".agents/skills/feature-workflow/scripts/run-toolchain.sh --spec-dir $SPECD --task-id T9 --work-type e2e-browser --cwd . --e2e" \
  '{cwd:$d,hook_event_name:"PostToolUse",tool_name:"Bash",tool_input:{command:$c}}' |
  (cd "$EVIDENCE_PROJ" && bash "$HOOKS_DIR/evidence-capture.sh" >/dev/null 2>&1)
check "JRN-004 fixture: the hook filed the run's evidence beside the toolchain record" \
  '[ -f "$EVIDENCE_PROJ/$EVID/evidence-index.json" ] && [ -f "$EVIDENCE_PROJ/$EVID/e2e-results.json" ] && [ -f "$EVIDENCE_PROJ/$EVID/JRN-001/screenshot.png" ] && [ -f "$EVIDENCE_PROJ/$EVID/untagged/screenshot.png" ]'
out=$(CWD "$SPECD" -m "Workflow data for 001-alpha: implementation done" --cwd "$EVIDENCE_PROJ"); rc=$?
check "JRN-004 commits and exits 0" '[ $rc -eq 0 ] && [[ "$out" == "committed "* ]]' "rc=$rc $out"
files=$(git -C "$EVIDENCE_PROJ" show --name-only --format= HEAD)
check "JRN-004 the commit holds the toolchain record" 'grep -qx "$EVID/toolchain.json" <<<"$files" && grep -qx "$EVID/toolchain.txt" <<<"$files"' "$files"
check "JRN-004 the commit holds no evidence file" \
  '! grep -qE -e "/(e2e-results|evidence-index)\.json$" -e "/(JRN-[0-9]+|untagged)/" <<<"$files"' "$files"
check "JRN-004 the evidence is still on disk after the commit" '[ -f "$EVIDENCE_PROJ/$EVID/evidence-index.json" ] && [ -f "$EVIDENCE_PROJ/$EVID/JRN-001/screenshot.png" ]'

# Usage errors.
t "no message is a usage error" 2 bash "$CW" "$SPECD" --cwd "$P"
t "no spec dir is a usage error" 2 bash "$CW" -m x --cwd "$P"
t "a bad spec dir is a usage error" 2 bash "$CW" .workflow/specs/alpha -m x --cwd "$P"
t "a missing spec.md is an error" 2 bash "$CW" .workflow/specs/009-none -m x --cwd "$P"
t "outside a git repository is an error" 2 bash "$CW" "$SPECD" -m x --cwd "$WORK"
t "--help exits 0" 0 bash "$CW" --help

echo "== 00020 JRN-007 a late backlog line for a spec in the Done folder"
LATE=$WORK/late-line
folder_fixture_repo "$LATE"
DONE_SPECD=.workflow/specs/done/001-alpha
LATE_LIST=.workflow/specs/work-backlog/001-alpha.md
LATE_SUBJECT="Workflow data for 001-alpha: keep B2 for later"
LATE_B2='- [open] B2 bug (5.8): The merge leaves a stale branch. Evidence: kept by the stakeholder at 5.8, 2026-11-29'
mkdir -p "$LATE/.workflow/specs/done" "$LATE/.workflow/specs/work-backlog"
git -C "$LATE" mv "$FOLDER_SPEC" "$DONE_SPECD"
yq --front-matter=process -i '.status = "done" | .spec_branch = "spec/001-alpha"' "$LATE/$DONE_SPECD/spec.md"
printf '# Work backlog: 001-alpha\n\n- [open] B1 bug (4.4): The retry loop never stops. Evidence: tests/x.sh:12 hangs.\n' \
  >"$LATE/$LATE_LIST"
git_commit_all "$LATE" "Spec 001-alpha moved to the Done folder"
printf '%s\n' "$LATE_B2" >>"$LATE/$LATE_LIST"
out=$(CWD "$DONE_SPECD" -m "$LATE_SUBJECT" --cwd "$LATE"); rc=$?
eq "00020 JRN-007 a Done folder spec dir on the spec branch: exit 0 and committed <sha>" \
  "$rc|$out" "0|committed $(git -C "$LATE" rev-parse HEAD)"
eq "00020 JRN-007 the late-line commit's subject is the message given" "$(git -C "$LATE" log -1 --format=%s)" "$LATE_SUBJECT"
check "00020 JRN-007 the late-line commit adds the B2 line to the backlog list" \
  'git -C "$LATE" show --format= HEAD -- "$LATE_LIST" | grep -qxF "+$LATE_B2"' "$(git -C "$LATE" show --stat --format= HEAD)"
git -C "$LATE" switch -q -c not-the-spec-branch
printf '%s\n' '- [open] B3 bug (5.8): Another leftover. Evidence: kept by the stakeholder at 5.8, 2026-11-29' >>"$LATE/$LATE_LIST"
out=$(CWD "$DONE_SPECD" -m "Workflow data for 001-alpha: keep B3 for later" --cwd "$LATE"); rc=$?
check "00020 JRN-007 a Done folder spec dir off the spec branch: refused, exit 1" \
  '[ $rc -eq 1 ] && [[ "$out" == *"not the spec branch spec/001-alpha"* ]]' "rc=$rc $out"

echo "== JRN-006 spec folder forms"
folder_fixture_repo "$WORK/folders"
while IFS='|' read -r form cwd arg; do
  eq "JRN-006 commit-workflow-data takes the $form spec folder as before" \
    "$(folder_outcome bash "$CW" "$arg" -m "folder form $form" --cwd "$cwd")" \
    "$(folder_expected "$form" "$cwd" "$arg" commit-workflow-data.sh 2 "spec dir must be .workflow/specs/NNN-slug" "0|")"
done < <(folder_inputs spec)

finish
