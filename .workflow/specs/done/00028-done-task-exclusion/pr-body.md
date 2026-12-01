## Link to issue

No tracker issue yet: the workflow does not create one when a spec starts.

## What changed

- `run-toolchain.sh` now adds a done task's Phase 1 tests to the excluded set when the tested checkout does not hold that task's change: the task's recorded head commit (`head_commit` in its result file, `artifacts/T<n>/implementation.yaml`) is not an ancestor of the `--cwd` HEAD, or no usable head commit is recorded. Failures in those tests are reported `expected`, as for an unfinished task's tests. Once the branch holds the merge, the tests run and count.
- A done task's result file that yq cannot read now stops the run with exit 2 and names the file, instead of silently excluding its tests.
- In the spec checkout (the 3.9 and 5.4 gates), which holds every merge, every done task's tests run as before.
- The `run-toolchain.sh` header, implementation-gates.md 3.5, the `post-implementation-audit.sh` header and project-setup's `profiles.md` now describe the excluded set as the tests of tasks whose change the tested checkout does not hold. The jq def `owned_by_unfinished_task` is renamed `owned_by_excluded_task`.
- `tests/scripts/run-toolchain.sh` gains a `done_task_merge` section: a sibling worktree cut before a done task's merge, the same worktree after the merge, a done task with no result file, an unknown head commit or none, the spec-checkout gate, and an unreadable result file. Existing fixtures with done tasks (`tests/scripts/run-toolchain.sh`, `tests/scripts/task-breakdown.sh`) now give those tasks a result file holding the fixture's commit; their assertions are unchanged.

## Why the change

- In a parallel wave, the first task to merge is marked done, and every sibling's gate then ran its tests although the sibling branch, cut before that merge, does not hold its change. Each sibling failed and needed the spec branch merged in and a rerun: T3 and T4 in 00023, T1, T2 and T3 in 00024.
- CAP-018 (honest toolchain results): a gate's test result should describe exactly what ran, so a done task's tests count only on a branch that holds its change.
- Origin: work backlog 00023 B1, started at 00024's sign-off ("start B1 next") and retrospective 00024 L1.

## Why this approach

- Placement: every path is in feature-workflow (`run-toolchain.sh`, the gate step text), with its tests in the tests module; no placement ADR was needed.
- The check uses head-commit ancestry (D2): the head commit already sits in each task's result file, so no new task-record field is added and `toolchain.json` gains no new outcome. The other options were recording the merge commit in the task record at 3.16 (a new field) and never running another task's Phase 1 tests in a task branch (which would also skip a sibling's tests after its merge is present).
- An unknown head commit counts as not held, so a doubtful case excludes tests rather than failing a sibling on tests it cannot pass.
- What is extended: the excluded-set build in `run-toolchain.sh` (a new `cwd_holds_task_head` helper and a loop over done tasks). Nothing is created or refactored beyond the rename.

## Special things to note

- Report: [report.md](report.md). Task PR: none (`gh` is not installed; T1 merged locally into the spec branch).
- Not yet seen in a live parallel wave: this spec has one task, so the `done_task_merge` fixture stands in; the next multi-task wave confirms it.
- A done task with no usable head commit (no result file, none recorded, an unknown commit or a non-string value) keeps its tests excluded even in the spec checkout. This is intended, and the implementation agent always writes the result file.
- `run-toolchain.sh:49` and `implementation-waves.md:169` still say "not yet done", which stays accurate on the spec branch except for that case.
- `run-toolchain.sh` is now 533 code lines (+22); splitting it is already work backlog 00022 B2.
- Proposal P1 adds this behaviour to the CAP-018 row in `.workflow/capabilities.md`; it is applied at 5.3 once approved.

## How to test

1. Run `tests/run-all.sh`: expect `TOTAL passed=5150 failed=0` over 94 suites.
2. Run `tests/run-all.sh --suite scripts/run-toolchain`: expect 186 passed, 0 failed, including the `done_task_merge` cases: the sibling cut before the merge reports the done task's failing test as `expected`, the merged sibling reports it as `fail`, and an unreadable result file exits 2.
3. Run `.agents/skills/feature-workflow/scripts/run-toolchain.sh --spec-dir <spec> --exclude-unfinished --task-id gate-x --cwd "$PWD"` in a spec checkout whose done tasks are all merged: `selection.excluded` in the new `toolchain.json` lists only the unfinished tasks' tests.

## Blast radius

- `.agents/skills/feature-workflow/scripts/run-toolchain.sh`: the test selection of every toolchain run that has task records (the 3.5 stop audit, the 3.9 and 5.4 gates). Only the excluded set changes, plus a new exit 2 for an unreadable result file; runs without `tasks.md` and the other command keys are untouched.
- `.agents/hooks/post-implementation-audit.sh`: header wording only; no logic changed.
- `.agents/skills/feature-workflow/modules/implementation-gates.md` and `.agents/skills/project-setup/modules/profiles.md`: wording only.
- Target projects get the change on their next `install.sh` run.

## Risk and reversibility

Risk: Low - a done task with no usable head commit now has its tests excluded even on the spec branch, so a failure there would be reported `expected`; the implementation agent always records the head commit, and the live parallel-wave case is proven only by the fixture.
Reversibility: Easy - revert the merge commit on `main` and re-run `install.sh` in target projects.

## Areas, concepts and seams changed

- `run-toolchain.sh` CLI and the `toolchain.json` selection it records: the shape is unchanged, but `selection.excluded` and the `expected` outcome now also cover done tasks whose change `--cwd` does not hold; a new exit 2 case (unreadable result file).
- Result file (`implementation.yaml`): its `head_commit` is now read by `run-toolchain.sh`.
- Modules: feature-workflow (scripts, implementation-gates 3.5), hooks (audit header), project-setup (profiles guide).
- Concepts: CAP-018 Honest toolchain results; Phase 1 tests; Result file; Task branch.

## How to undo this PR

Revert the merge commit on `main` (`git revert -m 1 <merge sha>`), then re-run `install.sh` in each target project that was updated. No data or settings need restoring.
