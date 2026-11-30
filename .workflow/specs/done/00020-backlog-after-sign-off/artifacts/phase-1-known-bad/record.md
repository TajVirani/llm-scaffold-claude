# 1.4 Known-bad build: spec 00020

- Fault: the baseline itself (HEAD after the `phase-1-test-harness` merge; no feature code).
- Where: scratch worktree `.workflow/.worktrees/s00020_known_bad`, removed afterwards.
- Command: `tests/run-all.sh` (profile `test` key); output in [harness.txt](harness.txt). Exit 1.
- TOTAL passed=4944 failed=13 (81 suites). Failed suites: `scripts/check-write-paths` (4), `hooks/codex-adapters` (1), `hooks/write-guards` (1), `lint/done-folder-docs` (4), `lint/pr-quality-docs` (3).
- Every failure is a new 00020 check, each on its assertion: JRN-001 and both JRN-002 allow cases denied ("at step 5.7", "at step <none>"); the JRN-003 message check (no "append", still names 00.26/5.9); both JRN-005 hook allow cases denied; seven JRN-006 wording checks (phrase missing or stale phrase present).
- The 10 "(guard)" deny checks pass by design, as planned; no pre-existing check failed. Browser suite: not applicable.
- Result: pass.

## 2026-11-30 Re-entry after the 5.6 change request (JRN-007 to JRN-009)

Scratch worktree `s00020_known_bad` at the spec-branch tip after the Phase 1 merge (tests only, no change-request code).

| Run | Fault | Command | Exit | New checks red, first error |
| --- | --- | --- | --- | --- |
| Baseline | none (feature not built) | `tests/run-all.sh --suite hooks/codex-adapters` (`cr-baseline-hooks-codex-adapters.txt`) | 1 | JRN-008 "spec.md Add whose content cannot be built -> deny (fail closed)" and "the deny comes from the content build, not the patch parse": the hook allows (exit 0, empty stdout) |
| Baseline | none | `tests/run-all.sh --suite lint/done-folder-docs` (`cr-baseline-lint-done-folder-docs.txt`) | 1 | all 7 JRN-009 phrase checks fail on their assertions |
| Baseline | none | `tests/run-all.sh --suite scripts/commit-workflow-data` (`cr-baseline-scripts-commit-workflow-data.txt`) | 0 | none: JRN-007 checks existing behaviour |
| Injected | `wf_norm_folder` no longer accepts a Done folder spec dir (`if false &&` on the Done folder branch, `.agents/lib/workflow-paths.sh:180`) | `tests/run-all.sh --suite scripts/commit-workflow-data` (`cr-fault-commit-workflow-data.txt`) | 1 | all 4 JRN-007 checks fail on assertions |

The other JRN-008 checks (same-content Add, changed-status Add, done-spec list append and edit) assert existing verdicts and pass on the baseline, as JRN-004 does.
