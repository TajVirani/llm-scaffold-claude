# Phase 1 known-bad record: 00025-runnable-targets-at-setup

## Harness at the spec-branch tip (1.4, step 1)

- Build: spec branch at a1cc164 (baseline cacc148 plus the Phase 1 harness only), in scratch worktree s00025_known_bad.
- Command: `tests/run-all.sh -v --junit <spec checkout>/.workflow/specs/done/00025-runnable-targets-at-setup/artifacts/phase-1-known-bad/harness.xml`, exit 1. Output: `harness.txt`, `harness.xml`.
- TOTAL passed=5153 failed=23 (95 suites). The only failing suites are the three new or extended ones, and only their new changed checks fail, each on an assertion:
  - lint/target-preflight-docs: 18 failed (JRN-001: 3, JRN-004: 12, JRN-005: 3), each a missing or still-present string in the doc it reads; 1 passed (shellcheck).
  - scripts/resolve-launch: 1 failed (JRN-002 review-targets: mode preflight accepted; exit 2, want 0: header fields {mode, spec_dir} do not match). The preserved check JRN-002 implementation: mode preflight denied passed.
  - scripts/check-review-findings: 4 failed (JRN-003 valid file exits 1, want 0; three invalid files print the pass-field and result errors instead of the one named line). The preserved check JRN-003 a review pass file still refuses a preflight result passed.
- No other suite failed.
- Browser suite: none (no e2e-browser profile; no journey has a browser surface). StrykerJS: not applicable (bash harness).
- Pass.

## Doc suites after the 1.2 round-2 split (1.4 re-run)

- Build: spec branch at 5df1e43 (round 2 moved the JRN-004 checks into their own suite), in scratch worktree s00025_known_bad.
- Command: `tests/run-all.sh -v --suite lint/target-preflight-docs --suite lint/review-targets-preflight-docs --junit <spec checkout>/.workflow/specs/done/00025-runnable-targets-at-setup/artifacts/phase-1-known-bad/harness-r2.xml`, exit 1. Output: `harness-r2.txt`, `harness-r2.xml`.
- lint/target-preflight-docs: 6 failed (JRN-001: 3, JRN-005: 3), each a missing string; 1 passed (shellcheck).
- lint/review-targets-preflight-docs: 12 failed (JRN-004), each a missing or still-present string; 1 passed (shellcheck).
- Only the doc suites changed in round 2; the scripts/resolve-launch and scripts/check-review-findings results above stand.
- Pass.

## Fold-in suites after the 5.6 change request (1.4, third run)

- Build: spec branch after the 1.2 merge of be03e27 (the fold-in suites only), in scratch worktree s00025_known_bad.
- Command: `tests/run-all.sh -v --suite lint/preflight-depends-docs --suite lint/review-targets-preflight-steps-docs --suite lint/preflight-mentions-docs --suite lint/setup-preflight-docs --suite lint/target-preflight-docs --junit <spec checkout>/.workflow/specs/done/00025-runnable-targets-at-setup/artifacts/phase-1-known-bad/harness-r3.xml`, exit 1. Output: `harness-r3.txt`, `harness-r3.xml`.
- lint/preflight-depends-docs: 11 failed (JRN-006, JRN-007, JRN-008 3.16 and 2.5 parts), each a missing or still-present phrase; 1 passed (shellcheck).
- lint/review-targets-preflight-steps-docs: 4 failed (JRN-006, JRN-008 agent parts); 1 passed (shellcheck).
- lint/preflight-mentions-docs: 7 failed (JRN-009 feature-workflow part); 1 passed (shellcheck).
- lint/setup-preflight-docs: 7 failed (JRN-009 project-setup and README part); 1 passed (shellcheck).
- lint/target-preflight-docs (its old 2.5 check removed): 11 passed, as a preserved suite must.
- No failure is a setup error. Pass.

## JRN-010 suite after the second 5.6 change request (1.4, fourth run)

- Build: spec branch after the 1.2 merge of 05eb41c, in scratch worktree s00025_known_bad.
- Command: `tests/run-all.sh -v --suite lint/preflight-services-route-docs --junit <spec checkout>/.workflow/specs/done/00025-runnable-targets-at-setup/artifacts/phase-1-known-bad/harness-r4.xml`, exit 1. Output: `harness-r4.txt`, `harness-r4.xml`.
- lint/preflight-services-route-docs: 2 failed (JRN-010), each on an assertion (the line and the exception are missing); 1 passed (shellcheck). Pass.

## JRN-011 suite after the third 5.6 change request (1.4, fifth run)

- Build: spec branch after the 1.2 merge of 88b902b, in scratch worktree s00025_known_bad.
- Command: `tests/run-all.sh -v --suite lint/preflight-blocked-rerun-docs --junit <spec checkout>/.workflow/specs/done/00025-runnable-targets-at-setup/artifacts/phase-1-known-bad/harness-r5.xml`, exit 1. Output: `harness-r5.txt`, `harness-r5.xml`.
- lint/preflight-blocked-rerun-docs: 2 failed (JRN-011), each on an assertion; 1 passed (shellcheck). Pass.
