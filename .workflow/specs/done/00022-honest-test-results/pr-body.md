## Link to issue

No tracker issue yet: the workflow does not create one when a spec starts.

## What changed

- `run-toolchain.sh` reuses an earlier pass only when the tree, the commands and the test selection match: own, excluded and changed selectors, whether `test_scoped` ran, the e2e flag and the `services_up` command. A reused record names `reused_from`, `reused_tree` and `reused_at`.
- Reuse across changed files happens only for paths a profile lists in the new `reuse_inert` key; the built-in "docs and comments are inert" rule is gone.
- With a profile `test_report` (a JUnit XML file), a test run is pass, empty, interrupted, expected (owned by an unfinished task), baseline (already failing at the base) or fail; only empty, interrupted and fail fail the run. Without a report, any nonzero test exit fails: the `unscoped` warning is gone.
- 3.1 captures the tests already failing at the implementation base; a Phase 1 test is never counted as baseline.
- An interrupted run leaves no stale passing record behind.
- `tests/run-all.sh --junit <file>` writes a JUnit report, one testcase per suite, creating the report's folder when it is missing.
- This repo's three profiles now write `test-results/harness.xml` (ignored) and name it as `test_report`, so this repo's own gates classify the harness from it.
- The evidence-capture test fixture no longer writes into the calling checkout, and suite setup failures now stop the suite.
- Step files 3.1, 3.5, 3.8, 3.9, 5.4, 6.3 and the report template describe the new outcomes; the project-setup template and module document `test_report` and `reuse_inert`.

## Why the change

- A gate could pass on a reused result whose test selection no longer matched the gate, and Markdown changes, which are this repo's tested instructions, counted as inert (audit item 2).
- With no `test_scoped`, any nonzero test exit, a crash or an unrelated regression included, was downgraded to a warning (audit item 3).
- The evidence-capture fixture wrote to the caller's `.git/info/exclude` and still reported passes after setup failed (audit item 9).

## Why this approach

- Placement: feature-workflow owns `run-toolchain.sh` and the step files; the fixture fix stays in tests; no module or boundary changed (design-log Assumed: placement).
- JUnit over exit codes: vitest, pytest, Playwright and jest all write JUnit, and yq reads XML, so outcomes come from what ran instead of guesses (D2). Baseline failures are reported as known gaps rather than failing gates (D3). Cross-tree reuse moved to an explicit profile list (D4).
- Impact: the toolchain record and its test statuses were extended, reuse identity refactored, two descriptive profile keys and the baseline list created (design-log Impact classification).

## Special things to note

- Report: [report.md](.workflow/specs/done/00022-honest-test-results/report.md). Task PRs: none (gh is not installed; tasks merged locally).
- Change request D7: at the first sign-off the harness passed but the profiles' report folder did not exist, so the test key read `interrupted`; `--junit` now creates the folder (T5).
- Proposal P4 narrows this repo's `reuse_inert` to `*.html`: README.md and PLAN/** are read by four lint suites (review finding F8).
- Browser-suite gate skipped: this repo has no e2e-browser profile ([browser-suite.md](.workflow/deferred/browser-suite.md)).
- `run-toolchain.sh` is now 511 code lines and `tests/run-all.sh` 355, over the pr-quality complexity threshold of 300; the run-toolchain split is backlog B2.
- The run-toolchain suite takes about six minutes, the longest suite in the harness.

## How to test

1. `tests/run-all.sh --suite scripts/run-toolchain --suite scripts/run-all-selection --suite lint/honest-results-docs`: all pass.
2. `tests/run-all.sh --suite hooks/evidence-capture-fixture`: passes and leaves the caller's exclude file unchanged.
3. `tests/run-all.sh --junit test-results/harness.xml` in a fresh worktree: creates `test-results/`, 5,017 passed, 0 failed.

## Blast radius

- Every toolchain run: 3.5 stop audits, 3.9 gates, 5.4 and the 5.8 `--reuse-check` go through the changed reuse and outcome logic in `run-toolchain.sh`, and `post-implementation-audit.sh` calls it.
- Projects with no `test_scoped` and unfinished Phase 1 tests now see a failing test as a failure instead of a warning.
- Documentation only: the feature-workflow step files, the report template, the project-setup profile template and module, and the project-standards coverage list.
- Untouched: hooks other than the audit header, install.sh, the workflow scripts other than run-toolchain.sh.

## Risk and reversibility

Risk: Medium - every gate runs through the new reuse and outcome code; a wrong classification could pass or fail a gate it should not, mitigated by 5,017 passing tests and three review passes over two review cycles.
Reversibility: Easy - revert the merge commit; no data or settings migrate.

## Areas, concepts and seams changed

- `run-toolchain.sh` CLI and `toolchain.json` (shape extended: `selection`, `reused_tree`, `reused_at`, test outcomes, `tests` detail).
- Work profile Toolchain keys `test_report` and `reuse_inert` (new, descriptive).
- `tests/run-all.sh` CLI (`--junit`, which creates the report's folder).
- Step files 3.1, 3.5-3.6, 3.8, 3.9, 5.4 and 6.3.

## How to undo this PR

Revert the merge commit of `spec/00022-honest-test-results`. Nothing outside the repository changes, and records written by the new script stay readable as plain pass or fail.
