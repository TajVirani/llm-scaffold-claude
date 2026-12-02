#!/usr/bin/env bash
# File: Shared script (host-neutral, not a hook): run a work profile's toolchain against one task's diff (3.5).
# Purpose: Execute the commands in the profile's Toolchain YAML block (command keys lint, typecheck, format, boundary, test, e2e, plus the optional test_scoped) against the task diff in the task's worktree, and save the output as evidence.
#   The test result says exactly what ran: which tests were selected, and (with a JUnit report) how many ran and which failed.
# Triggers/inputs: Args = --spec-dir .workflow/specs/NNN-slug, --task-id <id>, --cwd <task worktree>. Reads work_type from tasks.md, .workflow/profiles/<work-type>.md Toolchain block (via mikefarah yq v4), boundary config under .workflow/tools/boundaries/,
#   each done task's result file .workflow/specs/NNN-slug/artifacts/<id>/implementation.yaml (its head_commit, see Test scoping),
#   with --reuse the earlier records at .workflow/specs/NNN-slug/artifacts/*/toolchain.json, and the baseline list at
#   .workflow/specs/NNN-slug/artifacts/baseline/test-failures.txt when it exists.
# Outputs/handoff: Tool output saved to .workflow/specs/NNN-slug/artifacts/<task-id>/toolchain.txt; exit 0 = clean (orchestrator launches profile-mini-review), non-zero = failures printed for the implementer, so the stop is blocked until they are fixed.
#   `--task-id baseline` also writes .workflow/specs/NNN-slug/artifacts/baseline/test-failures.txt (see Baseline).
# Called by: post-implementation-audit.sh (Claude, SubagentStop adapter, always with --reuse); the orchestrator directly on Codex or other hosts without that event.
# Steps: 3.1 (--task-id baseline in the spec checkout at impl_base_revision); 3.5, 3.6; 3.9 (gate run with --exclude-unfinished and --reuse); 5.4 (with --reuse); 5.8 (--reuse-check after a local merge).
# Sources: first-party.
#
# CLI: run-toolchain.sh --spec-dir <.workflow/specs/NNN-slug> --task-id <id> [--cwd <dir>] [--work-type <name> | --profile <path>]
#                       [--e2e] [--skip <key>]... [--exclude-unfinished] [--reuse | --reuse-check] [--tail <N>] [-h]
#      run-toolchain.sh --tree-hash [--cwd <dir>]
#   --spec-dir   feature directory; relative paths resolve against the spec checkout (lib/workflow-paths.sh wf_project_root of --cwd). Required (not with --tree-hash).
#   --task-id    task id (T1, ...); names the evidence directory. Required (not with --tree-hash).
#   --cwd        directory the commands run in (the task worktree); default: current directory. Must be inside a git repository.
#   --work-type  profile name. Without it and without --profile, work_type is read from <spec-dir>/tasks.md for the task id.
#   --profile    explicit profile path (overrides --work-type). Otherwise .workflow/profiles/<work-type>.md is looked up in --cwd, then the spec checkout.
#   --e2e        also run the e2e key (last, after the other five). Without it e2e is skipped: 3.5 does not run the browser suite, evidence-capture does (3.10).
#   --skip       skip one command key (repeatable; valid: lint, typecheck, format, boundary, test, e2e; anything else exits 2). The key appears in
#                results as status skipped, reason "skipped by caller". Used for Phase 1 stop audits, which skip `test` because new tests are red by design.
#   --exclude-unfinished  scope `test` for a gate run whose --task-id is not a task record (e.g. the 3.9 harness gate, `--task-id gate-3.9-w2`):
#                exclude the Phase 1 tests of every task not done, and of every done task whose change --cwd does not hold (see Test scoping).
#                A task-record --task-id scopes automatically.
#   --reuse      before running anything, look for an earlier passing record of the same checkout content and test selection (see Reuse); on a hit
#                copy it and run nothing, otherwise run only the keys no earlier record passed with the same command. `test` and `e2e` are also
#                not run when a passing record's tree differs from this one only in paths the profile declares inert (see Reuse across trees).
#   --reuse-check  look for a whole-record hit as --reuse does and only report it: on a hit print the task id that ran the commands and exit 0,
#                on a miss print nothing and exit 1. Runs nothing and writes nothing (sign-off's check after a local merge). Not with --reuse.
#   --tree-hash  print the tree hash of --cwd (see Tree hash) on stdout and exit 0; needs no spec dir, task id or profile.
#   --tail       lines of output kept per failing command in the digest (default 40).
# Test scoping (Phase 1 tests are red by design until the task that owns them is merged):
#   Each tasks.md record may list `tests: [<selector>...]`, the Phase 1 tests it turns green (paths, ids or name patterns the profile's runner
#   understands; assigned at 2.5). When --task-id names a record, the excluded set is the `tests` of every OTHER record whose change the
#   checkout at --cwd does not hold; with --exclude-unfinished it is the same over every record. A record's change is missing when its status
#   is not done (pending, in-progress, blocked, split-out), or when it is done but its head commit (`head_commit` in
#   <spec-dir>/artifacts/<id>/implementation.yaml, the result file) is not an ancestor of --cwd's HEAD: no result file, no head_commit in it,
#   or a commit the repository cannot resolve counts as not an ancestor; a result file yq cannot read exits 2. So a task branch cut before a sibling's merge does not judge that
#   sibling's tests, and the gate judges this task's own tests, the tests of done tasks merged into --cwd and every pre-existing test
#   (regressions since impl_base_revision) together. In the spec checkout, which holds every merge, every done task's tests run.
#   Changed files: in an agent worktree (--cwd is not the spec checkout, its HEAD is not the spec branch spec/<NNN-slug> and that branch
#   exists), the changed set is every file that differs from the merge-base of HEAD and the spec branch, uncommitted and untracked files
#   included, so the profile's `test_scoped` can run only the suites that cover them. In the spec checkout (a gate, sign-off) the set is
#   not computed and the whole suite runs.
#   - Own list, excluded set and changed set all absent (no record lists tests, a gate run with nothing unfinished): `test` runs unchanged, the whole suite must pass.
#   - Any of them present and the profile has a `test_scoped` key: that command runs in place of `test` (result key stays `test`), with
#       WF_EXCLUDE_TESTS       space-separated excluded selectors      WF_EXCLUDE_TESTS_FILE  same, one per line
#       WF_TASK_TESTS          this task's own selectors (may be "")  WF_TASK_TESTS_FILE     same, one per line
#       WF_CHANGED_FILES       space-separated changed paths ("" in  WF_CHANGED_FILES_FILE  same, one per line (empty outside an agent worktree)
#                              the spec checkout)                    WF_CHANGED_BASE        the merge-base commit, "" outside an agent worktree
#       WF_TASK_ID, WF_IMPL_BASE (spec.md impl_base_revision, "" when unset)
#     e.g. vitest: test_scoped: "npx vitest run --coverage $(for t in $WF_EXCLUDE_TESTS; do printf -- '--exclude %s ' \"$t\"; done)"
#   - Any of them present and no `test_scoped` key: `test` runs unchanged on the whole suite. Without `test_report` a failing test then
#     fails the run, red Phase 1 tests of excluded tasks included; with `test_report` those failures are told apart (see Test outcomes).
#   toolchain.json results for test carry `scoped` (true when test_scoped ran), `own` and `excluded` (selector counts) when scoping applied,
#   and `changed` (the changed-file count) when the changed set was computed.
#   The record's `selection` holds what was selected: {own, excluded, changed: sorted selector and path lists, scoped: whether test_scoped
#   ran, e2e: whether the e2e key was planned, services_up: the services_up command ("" when none)}. It is written when a test or e2e key
#   is planned (not skipped) and is part of the reuse identity.
# Test outcomes: the test key's status.
#   Without `test_report` in the profile: exit 0 is pass, any other exit is fail.
#   With `test_report` (a descriptive key: the path of the JUnit XML report the test command writes, relative to --cwd, or absolute), the
#   report is removed before the test key runs, read after it (yq) and the status is the first that applies:
#     interrupted  exit 128 or more, no report at the path, or a report yq cannot read (no testsuites or testsuite element)   fails the run
#     empty        the report holds no test that ran (a testcase with a skipped element did not run)                         fails the run
#     fail         a failing test (a testcase with a failure or error element) that is neither expected nor baseline, or a
#                  nonzero exit with no failing test in the report                                                            fails the run
#     baseline     every failing test is expected or listed in the baseline list, and at least one is in the baseline list  passes
#     expected     every failing test belongs to an excluded task: its id or its classname equals an excluded selector       passes
#     pass         exit 0 and no failing test                                                                                 passes
#   A failing test that any task record's `tests` names (by id or classname; this task's own, a done task's or an unfinished one's)
#   is never baseline, even when the baseline list holds it: it is expected when its task is excluded, otherwise fail.
#   A test id is classname.name, or name alone when the testcase has no classname. The result then carries `tests`: {ran, failed,
#   expected, baseline}, the count of tests that ran and the failing ids in each group; `failed` holds only the ones that count. A result
#   that fails the run without a readable report carries a `reason`. The tests that fail but are not counted are named in `digest`.
# Baseline: the tests already failing at the spec's base revision. `--task-id baseline` (run in the spec checkout, so the whole suite runs)
#   writes artifacts/baseline/test-failures.txt in the spec dir when the test key runs: one failing test id per line, an empty file when
#   none fails, or a single `#` line saying why no ids were recorded (no test_report, or no readable report). A failing test that a task
#   record's `tests` names is left out: it is a Phase 1 test, red because its task is not built yet, not an old failure. Every run reads that file
#   (blank and `#` lines skipped) to tell baseline failures apart; the baseline run itself classifies against the list it just wrote.
# Tree hash: a git tree object id for the checkout's content at --cwd's repository top level, tracked and untracked files alike (ignored files
#   stay out), minus the workflow data folders (specs, initiatives, deferred, decisions, .handoff, .worktrees, .standards-staging
#   under the workflow root), so writing evidence or a step marker never changes it, and minus the Tier A files sign-off and the retrospective
#   edit that no script or test reads (capabilities.md, review-lessons.md, GLOSSARY.md, the decisions folder above, and model-map.yaml). rules.md
#   and the profiles stay in: the project's scripts and tests read them, so an edit there must re-run the commands. Built in a temporary
#   index; the checkout's index is not touched.
# Reuse (--reuse): candidates are <spec-dir>/artifacts/*/toolchain.json, this task's own record first, then the others newest first by
#   `ran_at` (records without it last, by directory name). One rule decides whether a candidate's result for a key can stand in for running
#   it: the record's status is pass, the result has the same key and command and a passing status (pass, expected or baseline; a `skipped`
#   key does not match), a scoped result comes only from a record of this task id (test_scoped gets WF_TASK_ID), and for test and e2e the
#   record's `selection` equals this run's (a record without one never matches them).
#   A whole-record hit needs that for every key this run would execute, the same `tree` and an equal `selection` (both absent when no test
#   or e2e key is planned). Which profile file named the commands does not matter. On a hit its toolchain.txt, toolchain.json and selection
#   files are copied into this evidence dir (left in place when the hit is this dir), the json's task_id, work_type, profile, cwd and
#   evidence_dir are set to this run's, and `reused_from`, `reused_tree` and `reused_at` name the task that ran the commands, the tree it
#   ran on and its `ran_at` (kept from the candidate when it was itself a reuse); any toolchain-digest.txt there is removed, the summary is
#   printed as for a run, and the exit is 0.
#   Without a whole-record hit, each key is looked up on its own in the same order: a key with a matching result in a candidate of the same
#   tree is not run. Its result is copied with `reused_from`, `reused_tree` and `reused_at` and its toolchain.txt section names the record;
#   the other keys run.
# Reuse across trees (--reuse): a `test` or `e2e` key with no same-tree hit is still not run when a candidate (same rule) has a tree whose
#   every changed path matches one of the profile's `reuse_inert` globs (a descriptive key: a list of git glob pathspecs relative to the
#   repository top, where `*` stays inside one folder and `**` crosses folders, e.g. ["*.md", "docs/**"]). Without `reuse_inert`, or when a
#   path outside it changed or git no longer holds the candidate's tree, the key runs. The copied result carries a `reason` naming
#   reuse_inert; the other keys (lint and the rest) run on the new tree.
# Signals: toolchain.json and toolchain-digest.txt are removed before the first key runs and the record is written last, so a run killed
#   part way leaves no passing record beside its partial toolchain.txt. On INT or TERM the run stops after the running command returns,
#   records that key as `interrupted` (with the keys before it), writes a failing record and exits 1.
# Link check and isolation values (not with --tree-hash or --reuse-check, which run nothing): after the arguments are checked and before
#   the profile is read, worktree-setup.sh check runs on --cwd; a symlink there into another checkout of this repository prints each bad link on stderr and exits 1 with no
#   key run and no evidence written. Then worktree-setup.sh env gives the isolation values of the spec worktree --cwd belongs to
#   (WF_SLOT, WF_INSTANCE, WF_PORT_OFFSET, WF_MAIN_ROOT, WF_SPEC_ROOT; 0, main, 0 and the main checkout twice there), exported to
#   every command below and to services_up. A folder that is neither the main checkout nor a spec worktree nor inside one exits 2.
# Services: when a test or e2e key is planned (not skipped), the services_up setting (rules-setting.sh, read from the spec worktree, or
#   with --reuse-check from the checkout --cwd sits in) is read for the selection. When it is declared and a test or e2e key will really
#   run (not served from reuse), it runs once with `bash -c` in the spec worktree, just before the first such key. Its run is recorded
#   like a key (`== services_up` section, a services_up result). When it fails the run fails and
#   test and e2e are not run (status skipped, reason "services_up failed"). services_down is never run here. With no services_up the
#   run is as without this step.
# Commands: keys lint, typecheck, format, boundary, test (then e2e) from the profile's Toolchain yaml block, run in that order with `bash -c` in --cwd.
#   `test` is the harness command that 3.5 runs and the 3.9 gate reuses.
#   Empty or absent keys are skipped. All commands run even after a failure so one block reply lists every failure. Other keys are ignored,
#   (test_scoped only replaces test, see Test scoping), including the non-command keys `serve` and `serve_ready` (review-targets uses them at 4.3 and in its target preflight at 1.1, 1.2 and 3.16) and `config` / `rule_set`: never run.
#   The descriptive keys `test_report` (see Test outcomes) and `reuse_inert` (see Reuse across trees) are read, never run.
# Evidence (spec checkout, never the agent worktree, so it survives worktree removal): <spec-dir>/artifacts/<task-id>/toolchain.txt (combined output, one section per key),
#   toolchain.json (the summary below) and toolchain-digest.txt (failure digest; present only on failure).
# stdout: one JSON object (services_up output goes to toolchain.txt, never here) {status: pass|fail, task_id, work_type, profile, cwd, evidence_dir, tree, ran_at, ran,
#   selection?, results:[{key, command, status: pass|fail|skipped|empty|interrupted|expected|baseline, exit_code, reason?, scoped?, own?, excluded?, changed?,
#   tests?, reused_from?, reused_tree?, reused_at?}], digest, reused_from?, reused_tree?, reused_at?}. ran_at is the UTC start time of the run (ISO 8601).
#   status is fail when any result is fail, empty or interrupted (services_up included). digest is "" on a pass with no uncounted test
#   failure, and names those failures on a pass that has some; on failure it is bounded text suitable as a SubagentStop block reason.
#   The digest is also printed to stderr whenever it is not "".
#   With --tree-hash, stdout is the 40-hex tree hash alone. With --reuse-check, stdout is the hit's task id alone, or nothing.
# Exit: 0 every result passed (pass, expected, baseline or skipped), or a reuse hit, or --tree-hash printed; 1 at least one result is fail,
#   empty or interrupted (services_up included), the run was stopped by INT or TERM, the link check refused --cwd (no JSON), or
#   --reuse-check found no hit;
#   2 usage or config error, including --cwd outside a git repository, --cwd with no isolation values, an unreadable services_up
#   setting, a done task's result file yq cannot read, and a key that would run (or the test_report or reuse_inert key of a planned test or e2e key) whose value still starts
#   with `TODO:` (the message names the profile file and the key; nothing runs) (message on stderr, no JSON).
# Requires: bash, jq, mikefarah yq v4, git; worktree-setup.sh and rules-setting.sh beside this script.

set -euo pipefail

# shellcheck source=../../../lib/workflow-paths.sh
. "$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../../lib/workflow-paths.sh"

die() { echo "run-toolchain.sh: $*" >&2; exit 2; }

# tree_hash DIR : print the tree hash of DIR's repository content, without the workflow data folders and the Tier A files nothing reads.
tree_hash() {
  local top real idx err rc=0 hash="" path
  local left_out=("$WF_SPECS" "$WF_INITIATIVES" "$WF_DEFERRED" "$WF_DECISIONS" "$WF_HANDOFF" "$WF_WORKTREES" "$WF_STANDARDS_STAGING"
    "$WF_CAPABILITIES" "$WF_REVIEW_LESSONS" "$WF_GLOSSARY" "$WF_MODEL_MAP")
  local excludes=()
  top=$(git -C "$1" rev-parse --show-toplevel 2>/dev/null) || die "--cwd is not inside a git repository: $1"
  # git add refuses a pathspec naming an ignored path, even an exclude; git add skips ignored paths anyway.
  for path in "${left_out[@]}"; do
    git -C "$top" check-ignore -q -- "$path" || excludes+=(":(exclude)$path")
  done
  real=$(git -C "$top" rev-parse --path-format=absolute --git-path index) || die "cannot locate the git index for $top"
  idx=$(mktemp "${TMPDIR:-/tmp}/run-toolchain-index.XXXXXX") || die "cannot create a temporary index"
  err=$idx.err
  # Starting from the checkout's own index keeps git's file-stat cache, so unchanged files are not read and hashed again.
  # An empty file is not a valid index, so without one git must start from nothing.
  if [ -f "$real" ]; then cp "$real" "$idx"; else rm -f "$idx"; fi
  hash=$(
    exec 2>"$err"
    cd "$top" || exit 1
    export GIT_INDEX_FILE="$idx"
    git rm -r -q --cached --ignore-unmatch -- "${left_out[@]}" >/dev/null &&
      git add -A -- . "${excludes[@]}" &&
      git write-tree
  ) || rc=$?
  if [ "$rc" -ne 0 ] || [ -z "$hash" ]; then
    local msg
    msg=$(tail -n 5 "$err" | tr '\n' ' ')
    rm -f "$idx" "$idx.lock" "$err"
    die "cannot hash the checkout at $top: $msg"
  fi
  rm -f "$idx" "$idx.lock" "$err"
  printf '%s\n' "$hash"
}

spec_dir="" task_id="" cwd="." work_type="" profile="" want_e2e=0 tail_n=40 skips=" " excl_unfinished=0 reuse=0 reuse_check=0 tree_only=0
while [ $# -gt 0 ]; do
  case "$1" in
    --spec-dir) [ $# -ge 2 ] || die "--spec-dir needs a value"; spec_dir=$2; shift 2 ;;
    --task-id) [ $# -ge 2 ] || die "--task-id needs a value"; task_id=$2; shift 2 ;;
    --cwd) [ $# -ge 2 ] || die "--cwd needs a value"; cwd=$2; shift 2 ;;
    --work-type) [ $# -ge 2 ] || die "--work-type needs a value"; work_type=$2; shift 2 ;;
    --profile) [ $# -ge 2 ] || die "--profile needs a value"; profile=$2; shift 2 ;;
    --e2e) want_e2e=1; shift ;;
    --skip)
      [ $# -ge 2 ] || die "--skip needs a value"
      case "$2" in lint|typecheck|format|boundary|test|e2e) ;; *) die "--skip: unknown key '$2' (valid: lint, typecheck, format, boundary, test, e2e)" ;; esac
      skips="$skips$2 "; shift 2 ;;
    --tail) [ $# -ge 2 ] || die "--tail needs a value"; tail_n=$2; shift 2 ;;
    --exclude-unfinished) excl_unfinished=1; shift ;;
    --reuse) reuse=1; shift ;;
    --reuse-check) reuse_check=1; shift ;;
    --tree-hash) tree_only=1; shift ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d'; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

[ -d "$cwd" ] || die "--cwd is not a directory: $cwd"
cwd=$(cd "$cwd" && pwd)
if [ "$tree_only" -eq 1 ]; then
  tree_hash "$cwd"
  exit 0
fi

[ -n "$spec_dir" ] || die "missing --spec-dir"
[ -n "$task_id" ] || die "missing --task-id"
[ "$reuse" -eq 0 ] || [ "$reuse_check" -eq 0 ] || die "--reuse and --reuse-check cannot be combined"
case "$tail_n" in ''|*[!0-9]*) die "--tail must be a non-negative integer" ;; esac
command -v jq >/dev/null 2>&1 || die "jq not found"
command -v yq >/dev/null 2>&1 || die "yq not found (mikefarah yq v4 required)"
yq --version 2>&1 | grep -q 'mikefarah' || die "yq is not mikefarah yq v4"

# Spec checkout: gitignored state and evidence live there, not in the agent worktree the commands run in.
spec_root=$(wf_project_root "$cwd" 2>/dev/null) || die "--cwd is not inside a git repository: $cwd"

# The link check and the isolation values belong to worktree-setup.sh; --reuse-check runs and writes nothing, so it skips both
# (env may take the spec worktree's slot).
setup_script=$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)/worktree-setup.sh
iso_env="" services_root=""
if [ "$reuse_check" -eq 0 ]; then
  link_rc=0
  link_report=$(bash "$setup_script" check "$cwd" 2>&1 >/dev/null) || link_rc=$?
  if [ "$link_rc" -eq 1 ]; then
    printf '%s\n' "$link_report" >&2
    echo "run-toolchain.sh: refused: $cwd holds a link into another checkout of this repository; nothing ran" >&2
    exit 1
  fi
  [ "$link_rc" -eq 0 ] || die "the link check could not run on $cwd: $link_report"
  setup_err=$(mktemp "${TMPDIR:-/tmp}/run-toolchain-setup.XXXXXX") || die "cannot create a temporary file"
  iso_env=$(bash "$setup_script" env "$cwd" 2>"$setup_err") || die "cannot read the isolation values of $cwd: $(tr '\n' ' ' <"$setup_err")"
  rm -f "$setup_err"
  # The values stay out of this script's own environment; each command gets them in its own subshell.
  services_root=$(eval "$iso_env" && printf '%s' "$WF_SPEC_ROOT") || die "cannot read the isolation values of $cwd"
fi

case "$spec_dir" in
  /*) spec_abs=$spec_dir ;;
  *) spec_abs=$spec_root/$spec_dir ;;
esac

# Profile resolution.
if [ -z "$profile" ]; then
  if [ -z "$work_type" ]; then
    tasks_file=$spec_abs/tasks.md
    [ -f "$tasks_file" ] || tasks_file=$cwd/$spec_dir/tasks.md
    [ -f "$tasks_file" ] || die "no --work-type or --profile, and tasks.md not found at $spec_abs/tasks.md"
    work_type=$(TID=$task_id yq --front-matter=extract '.tasks[] | select(.id == strenv(TID)) | .work_type // ""' "$tasks_file" 2>/dev/null | head -n1) \
      || die "cannot read tasks.md frontmatter: $tasks_file"
    [ -n "$work_type" ] || die "task $task_id has no work_type in $tasks_file (or the task does not exist)"
  fi
  for d in "$cwd/$WF_PROFILES" "$spec_root/$WF_PROFILES"; do
    if [ -f "$d/$work_type.md" ]; then profile=$d/$work_type.md; break; fi
  done
  [ -n "$profile" ] || die "profile not found: $WF_PROFILES/$work_type.md (looked in $cwd and $spec_root)"
fi
[ -f "$profile" ] || die "profile not found: $profile"
[ -n "$work_type" ] || work_type=$(basename "$profile" .md)

# Extract the first fenced yaml block under the "## Toolchain" heading.
block=$(awk '
  /^## /{ if (intool) exit; intool = ($0 ~ /^## Toolchain[[:space:]]*$/); next }
  intool && !infence && /^```ya?ml[[:space:]]*$/ { infence=1; next }
  intool && infence && /^```[[:space:]]*$/ { exit }
  intool && infence { print }
' "$profile")
[ -n "$block" ] || die "no yaml block under '## Toolchain' in $profile"
printf '%s\n' "$block" | yq '.' >/dev/null 2>&1 || die "Toolchain yaml block does not parse in $profile"

# cwd_holds_task_head TASK_ID : true when TASK_ID's result file records a head commit that is in the history of --cwd's HEAD.
#   No result file, no head_commit in it or a commit this repository does not hold is false; a result file yq cannot read dies.
cwd_holds_task_head() {
  local result_file=$spec_abs/artifacts/$1/implementation.yaml head rc=0
  [ -f "$result_file" ] || return 1
  head=$(yq '.head_commit // "" | select(tag == "!!str")' "$result_file" 2>/dev/null) || die "cannot read the result file of task $1: $result_file"
  [ -n "$head" ] || return 1
  git -C "$cwd" rev-parse -q --verify "$head^{commit}" >/dev/null 2>&1 || return 1
  git -C "$cwd" merge-base --is-ancestor "$head" HEAD 2>/dev/null || rc=$?
  case "$rc" in
    0) return 0 ;;
    1) return 1 ;;
    *) die "cannot tell whether $cwd holds task $1's head commit $head (git merge-base exit $rc)" ;;
  esac
}

# Test scoping: selectors of Phase 1 tests owned by tasks whose change the tested checkout does not hold are excluded from `test`:
# unfinished tasks, and done tasks whose head commit is not in --cwd's history (a sibling task branch cut before their merge).
excl_list="" own_list="" phase1_list="" impl_base=""
scope_tasks=$spec_abs/tasks.md
if [ -f "$scope_tasks" ]; then
  # The baseline is captured after the Phase 1 tests are committed, so their red state must never pass for an old failure.
  phase1_list=$(yq --front-matter=extract '.tasks[] | (.tests // [])[] | select(tag == "!!str")' "$scope_tasks" 2>/dev/null || true)
  has_rec=$(TID=$task_id yq --front-matter=extract '[.tasks[] | select(.id == strenv(TID))] | length' "$scope_tasks" 2>/dev/null || echo 0)
  if [ "$has_rec" = 1 ] || [ "$excl_unfinished" -eq 1 ]; then
    excl_list=$(TID=$task_id yq --front-matter=extract '.tasks[] | select(.id != strenv(TID) and .status != "done") | (.tests // [])[] | select(tag == "!!str")' "$scope_tasks" 2>/dev/null || true)
    own_list=$(TID=$task_id yq --front-matter=extract '.tasks[] | select(.id == strenv(TID)) | (.tests // [])[] | select(tag == "!!str")' "$scope_tasks" 2>/dev/null || true)
    done_with_tests=$(TID=$task_id yq --front-matter=extract '.tasks[] | select(.id != strenv(TID) and .status == "done" and ((.tests // []) | length) > 0) | .id' "$scope_tasks" 2>/dev/null) \
      || die "cannot read the done task records in $scope_tasks"
    while IFS= read -r done_id; do
      [ -n "$done_id" ] || continue
      cwd_holds_task_head "$done_id" && continue
      done_tests=$(ID=$done_id yq --front-matter=extract '.tasks[] | select(.id == strenv(ID)) | (.tests // [])[] | select(tag == "!!str")' "$scope_tasks" 2>/dev/null) \
        || die "cannot read the tests of task $done_id in $scope_tasks"
      [ -z "$done_tests" ] || excl_list=${excl_list:+$excl_list$'\n'}$done_tests
    done <<<"$done_with_tests"
  fi
fi
[ ! -f "$spec_abs/spec.md" ] || impl_base=$(yq --front-matter=extract '.impl_base_revision // "" | select(tag == "!!str")' "$spec_abs/spec.md" 2>/dev/null || true)
n_excl=0 n_own=0
[ -z "$excl_list" ] || n_excl=$(printf '%s\n' "$excl_list" | grep -c .)
[ -z "$own_list" ] || n_own=$(printf '%s\n' "$own_list" | grep -c .)

# Changed-file scoping: in an agent worktree, the files that differ from where its branch left the spec branch. The spec checkout
# itself (a gate, sign-off) gets no changed set, so the whole suite runs there.
changed_list="" changed_base="" n_changed=0 scope_changed=0
spec_branch=spec/$(basename "$spec_abs")
if [ "$cwd" != "$spec_root" ] && git -C "$cwd" rev-parse -q --verify "refs/heads/$spec_branch" >/dev/null 2>&1 \
  && [ "$(git -C "$cwd" symbolic-ref -q --short HEAD 2>/dev/null || true)" != "$spec_branch" ] \
  && changed_base=$(git -C "$cwd" merge-base HEAD "$spec_branch" 2>/dev/null) && [ -n "$changed_base" ]; then
  scope_changed=1
  cwd_top=$(git -C "$cwd" rev-parse --show-toplevel) || die "cannot find the top level of $cwd"
  changed_list=$( { git -C "$cwd_top" diff --name-only --no-renames "$changed_base" -- . && git -C "$cwd_top" ls-files -o --exclude-standard -- .; } | sort -u) \
    || die "cannot list the files changed since $changed_base in $cwd_top"
  [ -z "$changed_list" ] || n_changed=$(printf '%s\n' "$changed_list" | grep -c .)
fi

tree=$(tree_hash "$cwd")
evidence_dir=$spec_abs/artifacts/$task_id

keys=(lint typecheck format boundary test)   # serve, serve_ready, config, rule_set are never run
[ "$want_e2e" -eq 1 ] && keys+=(e2e)

# Decide each key's command before running anything, so a reuse lookup can compare against the exact commands this run would execute.
# plan_skip[i] is the skip reason ("" when the key runs); plan_scoped[i] is "" (no scoping), true or false.
plan_cmd=() plan_skip=() plan_scoped=()
planned='[]' test_planned=0 e2e_planned=0 test_scoped_planned=false
for i in "${!keys[@]}"; do
  key=${keys[$i]}
  cmd="" skip="" scoped=""
  case "$skips" in
    *" $key "*) skip="skipped by caller" ;;
    *)
      cmd=$(printf '%s\n' "$block" | K=$key yq '.[strenv(K)] // "" | select(tag == "!!str")' 2>/dev/null || true)
      if [ "$key" = test ] && [ -n "$cmd" ] && { [ "$n_own" -gt 0 ] || [ "$n_excl" -gt 0 ] || [ "$scope_changed" -eq 1 ]; }; then
        scmd=$(printf '%s\n' "$block" | yq '.test_scoped // "" | select(tag == "!!str")' 2>/dev/null || true)
        if [ -n "$scmd" ]; then cmd=$scmd scoped=true test_scoped_planned=true
        elif [ "$n_excl" -gt 0 ]; then scoped=false
        fi
      fi
      [ -n "$cmd" ] || skip="no command"
      ;;
  esac
  plan_cmd[i]=$cmd plan_skip[i]=$skip plan_scoped[i]=$scoped
  [ -z "$skip" ] || continue
  planned=$(jq -c --arg k "$key" --arg c "$cmd" '. + [{key:$k, command:$c}]' <<<"$planned")
  case "$key" in test) test_planned=1 ;; e2e) e2e_planned=1 ;; esac
done

test_report=$(printf '%s\n' "$block" | yq '.test_report // "" | select(tag == "!!str")' 2>/dev/null || true)
reuse_inert=$(printf '%s\n' "$block" | yq '.reuse_inert // [] | (select(tag == "!!str"), (select(tag == "!!seq") | .[] | select(tag == "!!str")))' 2>/dev/null || true)

# refuse_placeholder KEY VALUE : stop with exit 2 when VALUE, the profile's KEY, still starts with `TODO:`.
# A placeholder left by project setup would run as a command named `TODO:` and fail with a message that hides the cause.
refuse_placeholder() {
  case "${2#"${2%%[![:space:]]*}"}" in
    TODO:*) die "the Toolchain key '$1' in $profile is still a placeholder ('$2'), so nothing ran. Replace it with the real command, or \"\" when the key does not apply, then run again." ;;
  esac
}
if [ "$reuse_check" -eq 0 ]; then
  for i in "${!keys[@]}"; do
    [ -z "${plan_skip[i]}" ] || continue
    todo_key=${keys[$i]}
    [ "${plan_scoped[i]}" != true ] || todo_key=test_scoped
    refuse_placeholder "$todo_key" "${plan_cmd[i]}"
  done
  [ "$test_planned" -eq 0 ] || refuse_placeholder test_report "$test_report"
  if [ "$test_planned" -eq 1 ] || [ "$e2e_planned" -eq 1 ]; then
    while IFS= read -r inert_glob; do refuse_placeholder reuse_inert "$inert_glob"; done <<<"$reuse_inert"
  fi
fi

# The selection records which tests a test or e2e run covered, so a result is only reused for a run that would select the same tests.
# services_up belongs to it because the services a run starts can change what the tests see.
selection=null services_cmd=""
if [ "$test_planned" -eq 1 ] || [ "$e2e_planned" -eq 1 ]; then
  # --reuse-check skips the isolation values, so it reads the setting from the checkout --cwd sits in, which is the spec worktree there.
  [ -n "$services_root" ] || services_root=$spec_root
  setting_err=$(mktemp "${TMPDIR:-/tmp}/run-toolchain-setting.XXXXXX") || die "cannot create a temporary file"
  services_cmd=$(bash "$(dirname "$setup_script")/rules-setting.sh" services_up --cwd "$services_root" 2>"$setting_err") \
    || die "cannot read services_up for $services_root: $(tr '\n' ' ' <"$setting_err")"
  rm -f "$setting_err"
  e2e_selected=false
  [ "$e2e_planned" -eq 0 ] || e2e_selected=true
  selection=$(jq -cn --arg own "$own_list" --arg excluded "$excl_list" --arg changed "$changed_list" \
    --argjson scoped "$test_scoped_planned" --argjson e2e "$e2e_selected" --arg services_up "$services_cmd" '
    def sorted_lines: split("\n") | map(select(. != "")) | sort;
    {own: ($own | sorted_lines), excluded: ($excluded | sorted_lines), changed: ($changed | sorted_lines),
     scoped: $scoped, e2e: $e2e, services_up: $services_up}') || die "cannot build the test selection"
fi

# The rule every reuse decision applies to one result of a candidate record, so the whole-record, per-key and reuse_inert lookups
# cannot drift apart. A scoped result is trusted only for the task that ran it, because test_scoped receives WF_TASK_ID.
# shellcheck disable=SC2016 # a jq program: its $names are jq variables, not shell ones
reuse_rule='
  def counts_as_passed: . == "pass" or . == "expected" or . == "baseline";
  def can_stand_in($rec; $key; $command; $selection; $task):
    .key == $key and .command == $command and (.status | counts_as_passed)
    and (.scoped != true or $rec.task_id == $task)
    and (($key != "test" and $key != "e2e") or ($rec.selection // null) == $selection);
'

# reuse_match FILE : true when the toolchain.json at FILE is a passing record that this run would only repeat.
# An unreadable or older record without a tree is not an error, only a miss: the commands then run as usual.
reuse_match() {
  [ -f "$(dirname "$1")/toolchain.txt" ] || return 1
  jq -e --arg tree "$tree" --arg task "$task_id" --argjson need "$planned" --argjson selection "$selection" "$reuse_rule"'
    . as $rec
    | .status == "pass" and .tree == $tree and (.selection // null) == $selection
      and all($need[]; . as $n | any($rec.results[]; can_stand_in($rec; $n.key; $n.command; $selection; $task)))' "$1" >/dev/null 2>&1
}

# reused_key FILE KEY COMMAND [TREE [REASON]] : print KEY's result from the record at FILE, stamped with the run that produced it, when
# it can stand in for running COMMAND on TREE (this checkout's tree by default); print nothing otherwise. REASON is added as `reason`.
reused_key() {
  jq -c --arg tree "${4:-$tree}" --arg task "$task_id" --arg k "$2" --arg c "$3" --argjson selection "$selection" --arg reason "${5:-}" \
    --arg src "$(dirname "$1")/toolchain.txt" "$reuse_rule"'
    select(.status == "pass" and .tree == $tree) | . as $rec
    | first(.results[] | select(can_stand_in($rec; $k; $c; $selection; $task)))
    | . + {reused_from: (.reused_from // $rec.reused_from // $rec.task_id), reused_tree: (.reused_tree // $rec.reused_tree // $rec.tree),
           reused_at: (.reused_at // $rec.reused_at // $rec.ran_at), reused_txt: $src}
    | if $reason == "" then . else . + {reason: $reason, reused_across: true} end' "$1" 2>/dev/null || true
}

# only_inert_paths_differ TREE_A TREE_B : true when every path that differs between the two trees matches a reuse_inert glob.
# A tree git no longer holds makes the diff fail, which counts as a real change, so the tests run.
only_inert_paths_differ() {
  local inert_glob outside_inert
  local pathspecs=(':(top)')
  while IFS= read -r inert_glob; do
    [ -z "$inert_glob" ] || pathspecs+=(":(top,exclude,glob)$inert_glob")
  done <<<"$reuse_inert"
  [ "${#pathspecs[@]}" -gt 1 ] || return 1
  outside_inert=$(git -C "$cwd" diff --name-only --no-renames "$1" "$2" -- "${pathspecs[@]}" 2>/dev/null) || return 1
  [ -z "$outside_inert" ]
}

# reused_across_inert_change FILE KEY COMMAND : as reused_key, for a test or e2e key, when the record at FILE passed on a tree that
# differs from this one only in reuse_inert paths; the result carries the reason.
reused_across_inert_change() {
  local cand_tree
  [ -n "$reuse_inert" ] || return 0
  cand_tree=$(jq -r '.tree // ""' "$1" 2>/dev/null || true)
  [ -n "$cand_tree" ] && [ "$cand_tree" != "$tree" ] || return 0
  only_inert_paths_differ "$cand_tree" "$tree" || return 0
  reused_key "$1" "$2" "$3" "$cand_tree" "only paths matching the profile's reuse_inert globs changed since that run"
}

plan_reused=()
for i in "${!keys[@]}"; do plan_reused[i]=""; done
if [ "$reuse" -eq 1 ] || [ "$reuse_check" -eq 1 ]; then
  own_record=$evidence_dir/toolchain.json
  candidates=()
  [ ! -f "$own_record" ] || candidates+=("$own_record")
  # Newest evidence first, so a stale record is the last one tried; a record without ran_at predates the field and sorts last.
  tab=$(printf '\t')
  while IFS="$tab" read -r _ cand; do candidates+=("$cand"); done < <(
    for cand in "$spec_abs"/artifacts/*/toolchain.json; do
      if [ -f "$cand" ] && [ "$cand" != "$own_record" ]; then
        printf '%s\t%s\n' "$(jq -r '.ran_at // "0000"' "$cand" 2>/dev/null || echo 0000)" "$cand"
      fi
    done | sort -t "$tab" -k1,1r -k2,2)
  hit=""
  for cand in ${candidates[@]+"${candidates[@]}"}; do
    if reuse_match "$cand"; then hit=$cand; break; fi
  done
  if [ "$reuse_check" -eq 1 ]; then
    [ -n "$hit" ] || exit 1
    jq -r '.reused_from // .task_id' "$hit" || die "cannot read $hit"
    exit 0
  fi
  if [ -n "$hit" ]; then
    hit_dir=$(dirname "$hit")
    mkdir -p "$evidence_dir" || die "cannot create $evidence_dir"
    summary=$(jq --arg task "$task_id" --arg wt "$work_type" --arg profile "$profile" --arg cwd "$cwd" --arg ev "$evidence_dir" \
      '. + {task_id:$task, work_type:$wt, profile:$profile, cwd:$cwd, evidence_dir:$ev, reused_from:(.reused_from // .task_id),
            reused_tree:(.reused_tree // .tree), reused_at:(.reused_at // .ran_at)}' "$hit") || die "cannot read $hit"
    if [ "$hit_dir" != "$evidence_dir" ]; then
      for copied in toolchain.txt excluded-tests.txt task-tests.txt changed-files.txt; do
        [ ! -f "$hit_dir/$copied" ] || cp "$hit_dir/$copied" "$evidence_dir/$copied" || die "cannot copy $hit_dir/$copied"
      done
    fi
    printf '%s\n' "$summary" > "$evidence_dir/toolchain.json" || die "cannot write $evidence_dir/toolchain.json"
    rm -f "$evidence_dir/toolchain-digest.txt"
    printf '%s\n' "$summary"
    exit 0
  fi
  for i in "${!keys[@]}"; do
    [ -z "${plan_skip[$i]}" ] || continue
    for cand in ${candidates[@]+"${candidates[@]}"}; do
      plan_reused[i]=$(reused_key "$cand" "${keys[$i]}" "${plan_cmd[$i]}")
      [ -z "${plan_reused[$i]}" ] || break
    done
    [ -z "${plan_reused[$i]}" ] || continue
    case "${keys[$i]}" in test|e2e) ;; *) continue ;; esac
    for cand in ${candidates[@]+"${candidates[@]}"}; do
      plan_reused[i]=$(reused_across_inert_change "$cand" "${keys[$i]}" "${plan_cmd[$i]}")
      [ -z "${plan_reused[$i]}" ] || break
    done
  done
fi

services_state=""
results='[]' digest="" uncounted_note="" ran=0 failed=0 running_key="" running_cmd="" key_log=""
ran_at=$(date -u +%Y-%m-%dT%H:%M:%SZ) || die "cannot read the clock"
baseline_list=$spec_abs/artifacts/baseline/test-failures.txt
report_path=""
if [ -n "$test_report" ]; then
  case "$test_report" in /*) report_path=$test_report ;; *) report_path=$cwd/$test_report ;; esac
fi

# write_record STATUS : write the run's summary with STATUS to toolchain.json and print it on stdout.
write_record() {
  summary=$(jq -n --arg status "$1" --arg task "$task_id" --arg wt "$work_type" --arg profile "$profile" \
    --arg cwd "$cwd" --arg ev "$evidence_dir" --arg tree "$tree" --arg ran_at "$ran_at" --argjson ran "$ran" \
    --argjson selection "$selection" --argjson results "$results" --arg digest "$digest" \
    '{status:$status, task_id:$task, work_type:$wt, profile:$profile, cwd:$cwd, evidence_dir:$ev, tree:$tree, ran_at:$ran_at, ran:$ran}
     + (if $selection == null then {} else {selection:$selection} end) + {results:$results, digest:$digest}') \
    || die "cannot build the summary for $evidence_dir/toolchain.json"
  printf '%s\n' "$summary" > "$evidence_dir/toolchain.json" || die "cannot write $evidence_dir/toolchain.json"
  printf '%s\n' "$summary"
}

# stop_on_signal NAME : record the key that was running as interrupted, write a failing record and exit 1, so a stopped run
#   leaves a failing record that says why it ended, never a passing one.
# shellcheck disable=SC2329 # called by the INT and TERM traps below
stop_on_signal() {
  trap - INT TERM
  if [ -n "$running_key" ]; then
    {
      printf '== %s: %s\n' "$running_key" "$running_cmd"
      [ ! -f "$key_log" ] || cat "$key_log"
      printf '== %s interrupted by SIG%s\n\n' "$running_key" "$1"
    } >> "$evidence_dir/toolchain.txt" || die "cannot write $evidence_dir/toolchain.txt"
    rm -f "$key_log"
    results=$(jq -c --arg k "$running_key" --arg c "$running_cmd" --arg r "stopped by SIG$1" \
      '. + [{key:$k, command:$c, status:"interrupted", exit_code:null, reason:$r}]' <<<"$results") || die "cannot record the interrupted key"
  fi
  digest="Toolchain run for task $task_id was stopped by SIG$1${running_key:+ while $running_key ran}; the keys after it did not run.
Full output: $evidence_dir/toolchain.txt"
  printf '%s' "$digest" > "$evidence_dir/toolchain-digest.txt" || die "cannot write $evidence_dir/toolchain-digest.txt"
  write_record fail
  printf '%s\n' "$digest" >&2
  exit 1
}

mkdir -p "$evidence_dir" || die "cannot create $evidence_dir"
rm -f "$evidence_dir/toolchain.json" "$evidence_dir/toolchain-digest.txt" || die "cannot remove the old record in $evidence_dir"
: > "$evidence_dir/toolchain.txt" || die "cannot write $evidence_dir/toolchain.txt"
trap 'stop_on_signal INT' INT
trap 'stop_on_signal TERM' TERM

# run_key KEY CMD DIR : run CMD with `bash -c` in DIR with the isolation values (and the test scoping values for KEY test), append its
#   section to toolchain.txt and count it; sets key_rc and leaves the output in key_log for the caller to read and remove.
run_key() {
  local key=$1 cmd=$2 dir=$3
  key_log=$(mktemp "${TMPDIR:-/tmp}/run-toolchain-log.XXXXXX") || die "cannot create a temporary file"
  running_key=$key running_cmd=$cmd
  set +e
  (
    cd "$dir" || exit 125
    eval "$iso_env" || exit 125
    if [ "$key" = test ]; then
      WF_EXCLUDE_TESTS=$(printf '%s' "$excl_list" | tr '\n' ' ') WF_TASK_TESTS=$(printf '%s' "$own_list" | tr '\n' ' ')
      WF_CHANGED_FILES=$(printf '%s' "$changed_list" | tr '\n' ' ') WF_CHANGED_BASE=$changed_base
      WF_EXCLUDE_TESTS_FILE=$evidence_dir/excluded-tests.txt WF_TASK_TESTS_FILE=$evidence_dir/task-tests.txt WF_CHANGED_FILES_FILE=$evidence_dir/changed-files.txt
      { [ -z "$excl_list" ] || printf '%s\n' "$excl_list"; } > "$WF_EXCLUDE_TESTS_FILE"
      { [ -z "$own_list" ] || printf '%s\n' "$own_list"; } > "$WF_TASK_TESTS_FILE"
      { [ -z "$changed_list" ] || printf '%s\n' "$changed_list"; } > "$WF_CHANGED_FILES_FILE"
      WF_TASK_ID=$task_id WF_IMPL_BASE=$impl_base
      export WF_EXCLUDE_TESTS WF_TASK_TESTS WF_CHANGED_FILES WF_CHANGED_BASE WF_EXCLUDE_TESTS_FILE WF_TASK_TESTS_FILE WF_CHANGED_FILES_FILE WF_TASK_ID WF_IMPL_BASE
    fi
    bash -c "$cmd"
  ) >"$key_log" 2>&1
  key_rc=$?
  set -e
  ran=$((ran + 1))
  {
    printf '== %s: %s\n' "$key" "$cmd"
    cat "$key_log"
    printf '== %s exit %d\n\n' "$key" "$key_rc"
  } >> "$evidence_dir/toolchain.txt" || die "cannot write $evidence_dir/toolchain.txt"
  running_key="" running_cmd=""
}

# add_failure KEY CMD [WHY] : count KEY as failed and add its exit code, WHY and the tail of key_log to the digest.
add_failure() {
  failed=$((failed + 1))
  digest+=$(printf '[%s] %s exited %d%s. Last %d lines:\n%s\n\n' "$1" "$2" "$key_rc" "${3:+ ($3)}" "$tail_n" "$(tail -n "$tail_n" "$key_log" | cut -c1-500)")$'\n'
}

# read_test_report : print {ran, failing: [{id, classname}]} from the JUnit report at report_path; fail when it is missing or yq cannot
#   read it. A testcase with a skipped element did not run; one with a failure or error element failed.
read_test_report() {
  [ -f "$report_path" ] || return 1
  yq -p xml -o json --xml-attribute-prefix='+@' '.' "$report_path" 2>/dev/null | jq -ce '
    select(type == "object" and (has("testsuites") or has("testsuite")))
    | [.. | objects | .testcase? // empty | if type == "array" then .[] else . end | objects | select(has("skipped") | not)]
    | {ran: length,
       failing: [.[] | select(has("failure") or has("error"))
                 | {id: ((if .["+@classname"] then .["+@classname"] + "." else "" end) + (.["+@name"] // "")), classname: (.["+@classname"] // "")}]}' 2>/dev/null
}

# read_baseline_ids : print the test ids of the baseline list, one per line; nothing when there is no list.
read_baseline_ids() {
  [ -f "$baseline_list" ] || return 0
  # grep exits 1 when every line is blank or a note, which is an empty list, not an error.
  grep -v -e '^[[:space:]]*#' -e '^[[:space:]]*$' "$baseline_list" || true
}

# A task's tests selector names a failing test by its id or by its classname, which covers a whole suite file.
# shellcheck disable=SC2016 # $selectors is a jq variable in this program, not a shell one
named_by_def='
  def named_by($selectors): .id as $id | .classname as $class | any($selectors[]; . == $id or . == $class);
'

# write_baseline_list RC REPORT_JSON : write the failing test ids of the baseline run to the baseline list, or one `#` line saying
#   why none could be recorded.
write_baseline_list() {
  mkdir -p "$(dirname "$baseline_list")" || die "cannot create $(dirname "$baseline_list")"
  if [ -z "$test_report" ]; then
    echo "# no failing test ids recorded: $profile declares no test_report, so the tests that fail cannot be named"
  elif [ "$1" -ge 128 ] || [ -z "$2" ]; then
    echo "# no failing test ids recorded: the test command was stopped (exit $1) or left no readable report at $report_path"
  else
    jq -r --arg phase1 "$phase1_list" "$named_by_def"'
      ($phase1 | split("\n") | map(select(. != ""))) as $phase1_selectors
      | .failing[] | select(named_by($phase1_selectors) | not) | .id' <<<"$2"
  fi > "$baseline_list" || die "cannot write $baseline_list"
}

# classify_test_run RC REPORT_JSON : set test_status, test_reason and test_detail for a test key that exited RC, from the JUnit report
#   read after it (REPORT_JSON, "" when it could not be read). See Test outcomes in the header.
classify_test_run() {
  local rc=$1 report_json=$2
  test_status="" test_reason="" test_detail=""
  if [ -z "$test_report" ]; then
    if [ "$rc" -eq 0 ]; then test_status=pass; else test_status=fail; fi
    return 0
  fi
  if [ "$rc" -ge 128 ]; then
    test_status=interrupted test_reason="exit $rc: the test command was stopped by a signal"
    return 0
  fi
  if [ -z "$report_json" ]; then
    test_status=interrupted
    if [ -f "$report_path" ]; then test_reason="the test report $report_path could not be read"
    else test_reason="the test command left no report at $report_path"
    fi
    return 0
  fi
  test_detail=$(jq -c --arg excluded "$excl_list" --arg phase1 "$phase1_list" --arg baseline "$(read_baseline_ids)" "$named_by_def"'
    def listed: split("\n") | map(select(. != ""));
    ($excluded | listed) as $owned | ($phase1 | listed) as $phase1_selectors | ($baseline | listed) as $known
    | def owned_by_excluded_task: named_by($owned);
      def failing_at_base: .id as $id | (named_by($phase1_selectors) | not) and any($known[]; . == $id);
      {ran,
       failed: [.failing[] | select((owned_by_excluded_task | not) and (failing_at_base | not)) | .id],
       expected: [.failing[] | select(owned_by_excluded_task) | .id],
       baseline: [.failing[] | select((owned_by_excluded_task | not) and failing_at_base) | .id]}' <<<"$report_json") \
    || die "cannot classify the test report $report_path"
  test_status=$(jq -r --argjson rc "$rc" '
    if .ran == 0 then "empty"
    elif (.failed | length) > 0 then "fail"
    elif (.baseline | length) > 0 then "baseline"
    elif (.expected | length) > 0 then "expected"
    elif $rc != 0 then "fail"
    else "pass" end' <<<"$test_detail") || die "cannot classify the test report $report_path"
  case "$test_status" in
    empty) test_reason="the test report holds no test that ran" ;;
    fail) test_reason=$(jq -r --argjson rc "$rc" 'if (.failed | length) > 0 then "failing tests: \(.failed | join(" "))"
      else "exit \($rc) with no failing test in the report" end' <<<"$test_detail") || die "cannot read the test classification" ;;
    expected|baseline)
      uncounted_note+=$(jq -r '"[test] status \(if (.baseline | length) > 0 then "baseline" else "expected" end): these tests fail but do not fail the run."
        + (if (.expected | length) > 0 then " Owned by tasks whose change this checkout does not hold: \(.expected | join(" "))." else "" end)
        + (if (.baseline | length) > 0 then " Already failing at the base revision: \(.baseline | join(" "))." else "" end)' <<<"$test_detail")$'\n' \
        || die "cannot read the test classification" ;;
  esac
}

for i in "${!keys[@]}"; do
  key=${keys[$i]} cmd=${plan_cmd[$i]} scoped=${plan_scoped[$i]}
  if [ -n "${plan_skip[$i]}" ]; then
    results=$(jq -c --arg k "$key" --arg r "${plan_skip[$i]}" '. + [{key:$k, command:"", status:"skipped", exit_code:null, reason:$r}]' <<<"$results")
    continue
  fi
  if [ -n "${plan_reused[$i]}" ]; then
    why=$(jq -r 'if .reused_across then "passed in \(.reused_txt) on a tree that differs only in reuse_inert paths"
      else "passed on this tree in \(.reused_txt)" end' <<<"${plan_reused[$i]}")
    printf '== %s: %s\n(not run: %s)\n== %s exit 0\n\n' "$key" "$cmd" "$why" "$key" >> "$evidence_dir/toolchain.txt"
    results=$(jq -c --argjson r "${plan_reused[$i]}" '. + [$r | del(.reused_txt, .reused_across)]' <<<"$results")
    continue
  fi
  case "$key" in
    test|e2e)
      # One services_up call serves every key that needs the services; it runs in the spec worktree, whichever worktree --cwd is.
      if [ -n "$services_cmd" ] && [ -z "$services_state" ]; then
        run_key services_up "$services_cmd" "$services_root"
        if [ "$key_rc" -eq 0 ]; then services_state=up st=pass
        else services_state=failed st=fail; add_failure services_up "$services_cmd"
        fi
        rm -f "$key_log"
        results=$(jq -c --arg c "$services_cmd" --arg s "$st" --argjson r "$key_rc" \
          '. + [{key:"services_up", command:$c, status:$s, exit_code:$r}]' <<<"$results")
      fi
      if [ "$services_state" = failed ]; then
        printf '== %s: %s\n(not run: services_up failed)\n== %s not run\n\n' "$key" "$cmd" "$key" >> "$evidence_dir/toolchain.txt"
        results=$(jq -c --arg k "$key" --arg c "$cmd" '. + [{key:$k, command:$c, status:"skipped", exit_code:null, reason:"services_up failed"}]' <<<"$results")
        continue
      fi
      ;;
  esac
  # A report left by an earlier run would be read as this run's.
  [ "$key" != test ] || [ -z "$report_path" ] || rm -f "$report_path" || die "cannot remove the old test report $report_path"
  run_key "$key" "$cmd" "$cwd"
  rc=$key_rc st="" result_reason="" tests_detail=""
  if [ "$key" = test ]; then
    report_json=""
    [ -z "$report_path" ] || [ "$rc" -ge 128 ] || report_json=$(read_test_report) || report_json=""
    [ "$task_id" != baseline ] || write_baseline_list "$rc" "$report_json"
    classify_test_run "$rc" "$report_json"
    st=$test_status result_reason=$test_reason tests_detail=$test_detail
  elif [ "$rc" -eq 0 ]; then st=pass
  else st=fail
  fi
  case "$st" in fail|empty|interrupted) add_failure "$key" "$cmd" "$result_reason" ;; esac
  rm -f "$key_log"
  changed_count=""
  [ "$key" != test ] || [ "$scope_changed" -eq 0 ] || changed_count=$n_changed
  results=$(jq -c --arg k "$key" --arg c "$cmd" --arg s "$st" --argjson r "$rc" --arg sc "$scoped" --argjson ne "$n_excl" --argjson no "$n_own" --arg changed_count "$changed_count" \
    --arg why "$result_reason" --arg tests "$tests_detail" \
    '. + [{key:$k, command:$c, status:$s, exit_code:$r} + (if $why == "" then {} else {reason: $why} end)
          + (if $sc == "" then {} else {scoped: ($sc == "true"), own: $no, excluded: $ne} end)
          + (if $changed_count == "" then {} else {changed: ($changed_count | tonumber)} end)
          + (if $tests == "" then {} else {tests: ($tests | fromjson)} end)]' <<<"$results") || die "cannot record the $key result"
done

if [ "$failed" -gt 0 ]; then
  digest="Toolchain failed for task $task_id ($failed of $ran commands). Fix these in the same context, then stop again.
Full output: $evidence_dir/toolchain.txt

$digest$uncounted_note"
  printf '%s' "$digest" > "$evidence_dir/toolchain-digest.txt" || die "cannot write $evidence_dir/toolchain-digest.txt"
  status=fail
else
  digest=$uncounted_note
  status=pass
fi

trap - INT TERM
write_record "$status"
[ -z "$digest" ] || printf '%s\n' "$digest" >&2
[ "$failed" -eq 0 ] || exit 1
exit 0
