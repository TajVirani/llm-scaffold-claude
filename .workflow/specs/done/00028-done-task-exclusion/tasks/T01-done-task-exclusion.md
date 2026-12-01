# T01: Done-task exclusion follows the branch

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** In `run-toolchain.sh`, a done task's Phase 1 tests join the excluded set when the tested checkout's HEAD does not hold that task's change: its recorded head commit, `head_commit` in `<spec>/artifacts/T<n>/implementation.yaml`, is not an ancestor of the `--cwd` HEAD (`git merge-base --is-ancestor`), or no head commit is recorded or resolvable. Unfinished tasks stay excluded as today; a done task whose head commit is an ancestor of HEAD keeps its tests in the run. Failing excluded tests keep the existing `expected` outcome. Update the wording that describes the excluded set as "every other task not yet done": the script header (run-toolchain.sh lines 34-38 and 67-70), implementation-gates.md 3.5 (line 16), and the post-implementation-audit.sh header (line 36).

**Seam:** the `run-toolchain.sh` CLI and the `toolchain.json` selection it records, driven by `tests/scripts/run-toolchain.sh` fixtures.

**Acceptance criteria:**

- [ ] A fixture spec with T1 done (its result file's head commit on a branch the task worktree does not contain) and T2 in a task worktree cut before T1's merge: T2's gate excludes T1's tests and a failure in them is `expected`.
- [ ] After T1's merge is merged into T2's branch, T2's gate runs T1's tests and a failure in them is `fail`.
- [ ] A done task with no result file, or a head commit the repo cannot resolve, keeps its tests excluded.
- [ ] A gate in the spec checkout (`--exclude-unfinished`, the 3.9 shape) runs every done task's tests whose head commit is in the spec branch, as before.
- [ ] Tests written test-first (red before the change); every existing run-toolchain case still passes; bash 3.2; shell-scripts and test-harness lints clean.

**Predicted files:** `.agents/skills/feature-workflow/scripts/run-toolchain.sh`, `tests/scripts/run-toolchain.sh`, `.agents/skills/feature-workflow/modules/implementation-gates.md`, `.agents/hooks/post-implementation-audit.sh`

**Phase 1 tests:** None (light path: tests written in the task).

**Size:** S (4 files, about 80 changed lines).

**Mode:** afk.

**Notes:** D2 (head commit ancestry, no new task-record field); design-log Assumed: report as expected, spec-branch gates unchanged.
