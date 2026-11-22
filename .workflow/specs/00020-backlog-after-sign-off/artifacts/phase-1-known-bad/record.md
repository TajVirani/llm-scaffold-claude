# 1.4 Known-bad build: spec 00020

- Fault: the baseline itself (HEAD after the `phase-1-test-harness` merge; no feature code).
- Where: scratch worktree `.workflow/.worktrees/s00020_known_bad`, removed afterwards.
- Command: `tests/run-all.sh` (profile `test` key); output in [harness.txt](harness.txt). Exit 1.
- TOTAL passed=4944 failed=13 (81 suites). Failed suites: `scripts/check-write-paths` (4), `hooks/codex-adapters` (1), `hooks/write-guards` (1), `lint/done-folder-docs` (4), `lint/pr-quality-docs` (3).
- Every failure is a new 00020 check, each on its assertion: JRN-001 and both JRN-002 allow cases denied ("at step 5.7", "at step <none>"); the JRN-003 message check (no "append", still names 00.26/5.9); both JRN-005 hook allow cases denied; seven JRN-006 wording checks (phrase missing or stale phrase present).
- The 10 "(guard)" deny checks pass by design, as planned; no pre-existing check failed. Browser suite: not applicable.
- Result: pass.
