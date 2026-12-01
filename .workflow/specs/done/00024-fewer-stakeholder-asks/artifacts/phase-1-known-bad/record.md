# Phase 1 known-bad record: 00024-fewer-stakeholder-asks

## Harness at the spec-branch tip (1.4, step 1)

- Build: spec branch at 526e294 (baseline fce72b6 plus the Phase 1 harness only), in scratch worktree s00024_known_bad.
- Command: `tests/run-all.sh -v --junit <spec checkout>/.workflow/specs/done/00024-fewer-stakeholder-asks/artifacts/phase-1-known-bad/harness.xml`, exit 1. Output: `harness.txt`, `harness.xml`.
- TOTAL passed=5104 failed=32 (94 suites). The only failing suites are the five new ones, each failing on assertions:
  - lint/assumptions-rule-docs: 9 failed (JRN-001, JRN-002); 4 passed (shellcheck and kept-behaviour guards).
  - lint/breakdown-shown-docs: 10 failed (JRN-003, JRN-005); 3 passed.
  - lint/one-goal-docs: 5 failed (JRN-004 loop part); 2 passed.
  - lint/deeper-prompt-goal-docs: 2 failed (JRN-004 skill part); 1 passed.
  - lint/signoff-assumptions-docs: 6 failed (JRN-006); 2 passed.
- The passing checks in those suites are shellcheck and guards for behaviour that must stay (a preserved purpose): the Breakdown shape keeps its Size line, 1.2 still drafts the breakdown, a correction reopens the frontier, 00.25 has no veto question, 2.1 asks only the split and hitl questions.
- The trimmed tests/lint/stakeholder-asks-docs.sh passes (89 checks).
- No other suite failed: no load failure in this run (the second test trim is on main).
- JRN-007 is the existing tests/lint/workflow-load-size.sh, green.
- Browser suite: none (no e2e-browser profile; no journey has a browser surface). StrykerJS: not applicable (bash harness).
- Pass.
