# 1.4 known-bad record: 00022-honest-test-results

- Build: the spec branch at the Phase 1 merge (720c2b6): baseline plus the Phase 1 tests only.
- Command: `tests/run-all.sh` in a scratch worktree; output in harness.txt; exit 1.
- Result: 56 failures in five suites. Every new test of JRN-001 to JRN-007 and JRN-009 failed on an assertion (FAIL lines in harness.txt), none on setup: scripts/run-toolchain (37), scripts/run-all-selection (7), scripts/task-breakdown (3, rewritten `unscoped` cases), lint/honest-results-docs (8).
- hooks/codex-adapters showed failed=1 with no RESULT line in the parallel run; run alone on the same build it passed 97 of 97 (load-sensitive, as `.workflow/deferred/concurrency-check-timing.md` describes); not a Phase 1 test.
- JRN-008 (hooks/evidence-capture-fixture) passes: the fixture fix is test code merged in Phase 1, and the suite fails against the old fixture, as the build's result file records.
- Browser suite: none (1.3 skipped).

## Tests in tasks: T5 (change request D7)

- Known-bad build: spec tip with T5 merged-to-be (9a4d9aa), `tests/run-all.sh` put back as it was at d4fed74 (before T5).
- Command: `tests/run-all.sh --suite scripts/run-all-selection`, exit 1. Output: `harness-T5.txt`.
- Both new JRN-007 step 2 cases fail on an assertion ("--junit into a missing folder creates it and writes the same testcases", "the report written into the new folder parses with yq"); the other 94 pass. The "gamma check" line is the suite's own failing fixture.
- Pass.
