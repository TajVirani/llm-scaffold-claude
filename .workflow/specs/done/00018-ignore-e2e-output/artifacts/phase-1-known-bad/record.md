# Phase 1 known-bad run (1.4)

- Build: the baseline is the known-bad build: spec branch at `4906c87` (Phase 1 tests merged, no feature code), in scratch worktree `s00018_known_bad`.
- Fault: none injected; the feature does not exist yet. No browser suite in this repo, so no e2e run.
- Command: `tests/run-all.sh` (exit 1). Full log: [harness.txt](harness.txt).
- Result: `TOTAL passed=4956 failed=20 skipped=0 xfail=0 (82 suites)`. Every failure is a new Phase 1 check failing on its assertion; no pre-existing check failed.

| Suite | Failed | New checks failing |
| --- | --- | --- |
| `hooks/evidence-capture` | 6 | JRN-001 (2), JRN-002 (3), JRN-003 (1) |
| `scripts/commit-workflow-data` | 1 | JRN-004 |
| `scripts/install-payload` | 6 | JRN-005 |
| `lint/e2e-evidence-docs` | 7 | JRN-006 |

StrykerJS: not applicable (bash scaffold, no mutation tool installed).
