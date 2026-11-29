# 1.4 known-bad record: 00022-honest-test-results

- Build: the spec branch at the Phase 1 merge (720c2b6): baseline plus the Phase 1 tests only.
- Command: `tests/run-all.sh` in a scratch worktree; output in harness.txt; exit 1.
- Result: 56 failures in five suites. Every new test of JRN-001 to JRN-007 and JRN-009 failed on an assertion (FAIL lines in harness.txt), none on setup: scripts/run-toolchain (37), scripts/run-all-selection (7), scripts/task-breakdown (3, rewritten `unscoped` cases), lint/honest-results-docs (8).
- hooks/codex-adapters showed failed=1 with no RESULT line in the parallel run; run alone on the same build it passed 97 of 97 (load-sensitive, as `.workflow/deferred/concurrency-check-timing.md` describes); not a Phase 1 test.
- JRN-008 (hooks/evidence-capture-fixture) passes: the fixture fix is test code merged in Phase 1, and the suite fails against the old fixture, as the build's result file records.
- Browser suite: none (1.3 skipped).
