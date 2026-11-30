# T01: run-toolchain honest results

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** run-toolchain.sh reports a test result that describes exactly what ran. Reuse (whole record and per key) matches only when tree, command and a new `selection` record match (sorted own, excluded and changed selectors, whether `test_scoped` ran, the e2e flag, the services_up command); a reused record names `reused_from`, `reused_tree` and `reused_at`, and candidates are tried own record first, then newest first. Cross-tree reuse of `test`/`e2e` happens only when every changed path matches the profile's `reuse_inert` globs (the built-in docs-and-comments rule goes). With a profile `test_report` (JUnit XML path relative to the run dir) the test key's status is pass, empty, interrupted, expected, baseline or fail as `data-model.md` § TestOutcome defines, with per-key `tests` detail; only empty, interrupted and fail fail the run. With no `test_report`, any nonzero test exit is `fail`; `unscoped` is never written. `--task-id baseline` writes `artifacts/baseline/test-failures.txt` (the failing test ids, or a "no report" line); later runs classify against it. A run stopped by a signal leaves no stale passing `toolchain.json` (remove it before the first key, write it last, trap INT/TERM to write an interrupted record). The header documents every new key, field and status.

**Seam:** the `run-toolchain.sh` CLI and the `toolchain.json` it writes, driven by `tests/scripts/run-toolchain.sh` fixtures with stub test commands.

**Acceptance criteria:**

- [ ] Every JRN-001 to JRN-006 case and the TERM case in `tests/scripts/run-toolchain.sh` passes, as do the rewritten no-test_scoped cases in `tests/scripts/task-breakdown.sh`.
- [ ] `--reuse-check` after an unchanged merge still hits the `sign-off-5.4` record (equal selections with no excluded or changed set).
- [ ] Exit codes keep their meaning: 0 pass or reuse hit, 1 a failing outcome or reuse-check miss, 2 usage or config.
- [ ] A descriptive key (`test_report`, `reuse_inert`) still holding a `TODO:` placeholder is refused like a command key.
- [ ] shellcheck and check-comments clean; bash 3.2.

**Predicted files:** `.agents/skills/feature-workflow/scripts/run-toolchain.sh`

**Phase 1 tests:** `tests/scripts/run-toolchain.sh`, `tests/scripts/task-breakdown.sh`

**Size:** M (1 file, about 350 changed lines).

**Mode:** afk.

**Notes:** None. This repo's profiles gain `test_report` and `reuse_inert` only at 5.3 (proposals), so the scaffold's own gates keep running without a report until then.
