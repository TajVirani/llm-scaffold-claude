# Phase 1 known-bad record: 00023-test-purpose-and-surface

## Harness at the spec-branch tip (1.4, step 1)

- Build: spec branch at 3610bc4 (baseline 0fb8032 plus the Phase 1 harness only), in scratch worktree s00023_known_bad.
- Command: `tests/run-all.sh -v --junit <spec checkout>/.workflow/specs/done/00023-test-purpose-and-surface/artifacts/phase-1-known-bad/harness.xml`, exit 1. Output: `harness.txt`, `harness.xml`.
- TOTAL passed=5017 failed=47 (86 suites).
- Every new check fails on an assertion:
  - lint/test-purpose-plan-docs: 8 failed (JRN-001), 3 passed (section-exists and shellcheck checks).
  - lint/test-purpose-rules-docs: 21 failed (JRN-002 to JRN-004), 5 passed (section-exists and shellcheck checks).
  - lint/test-purpose-agents-docs: 5 failed (JRN-006), 1 passed (shellcheck).
  - scripts/check-task-result: the two JRN-005 cases for a missing and an unknown purpose under a plan with a Purpose column fail (exit 0 today). The two JRN-005 cases that pin kept behaviour (every entry has a purpose; a missing purpose under an older plan) pass by design (data-model M1).
- Other failures, from load: scripts/run-all-selection (HUP case, 464 s), scripts/spec-worktree (1), hooks/audit-sync-resume (7, 1014 s) and lint/workflow-load-size ("the hook offers the one in-flight draft spec": the session-start hook hit its time limit). Two other full-harness runs were going on the same machine. Rerun alone on the same tree they pass: TOTAL passed=261 failed=0 (4 suites), `rerun-load-suites.txt`. Same class as work backlog 00022 B1, which the second test-trim pass (`chore/trim-tests-2`) is fixing.
- Browser suite: none (no e2e-browser profile; no journey with a browser surface). StrykerJS: not applicable (bash harness).
- Pass.
