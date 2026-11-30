# T03: step-file outcomes

Index: [../tasks.md](../tasks.md) · Blocked by: T1 run-toolchain honest results · Parallel with: None

**What to build:** the step files say what the new outcomes mean. 3.1 (implementation-setup) captures the baseline with `run-toolchain.sh --task-id baseline` in the spec checkout while HEAD is `impl_base_revision`, skipped when `artifacts/baseline/test-failures.txt` exists. 3.5-3.6 (implementation-gates) and 3.9 (implementation-waves) treat `expected` and `baseline` as reported, not failed, and fail `empty` and `interrupted`; the `unscoped` text goes, and `reused_from` is described as the task id that ran the commands, with `reused_tree` and `reused_at`. 5.4 (sign-off) lists a baseline outcome on the Known gaps line and fills report.md's test counts from the record's `tests` detail when present. No file under the feature-workflow skill mentions `unscoped`.

**Seam:** step-file text, driven by `tests/lint/honest-results-docs.sh`.

**Acceptance criteria:**

- [ ] Every JRN-009 case in `tests/lint/honest-results-docs.sh` passes.
- [ ] `lint/step-list`, `lint/step-routing`, `lint/md-links` and `lint/workflow-load-size` still pass.

**Predicted files:** `.agents/skills/feature-workflow/modules/implementation-setup.md`, `.agents/skills/feature-workflow/modules/implementation-gates.md`, `.agents/skills/feature-workflow/modules/implementation-waves.md`, `.agents/skills/feature-workflow/modules/sign-off.md`, `.agents/skills/feature-workflow/assets/report.md`

**Phase 1 tests:** `tests/lint/honest-results-docs.sh`

**Size:** S (5 files, about 60 changed lines).

**Mode:** afk.

**Notes:** None.
