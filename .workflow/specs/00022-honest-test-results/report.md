# Report: Honest test results

Spec: [spec.md](spec.md) · Verification plan: [verification-plan.md](verification-plan.md) · Baseline: `c7b004eb76abfb5f5ce0836e47f2108f3adbe2c9` · Head: `74646be`

## Summary

run-toolchain.sh now reuses a pass only when the tree, the commands and the test selection match. It reuses across trees only for a profile's `reuse_inert` paths. With a profile `test_report` (JUnit) it gives a test run one of six outcomes, and only empty, interrupted and fail fail it; without a report any nonzero exit fails, and `unscoped` is gone. tests/run-all.sh writes JUnit with `--junit` and creates the report's folder (change request D7, T5), and the evidence-capture fixture no longer touches the caller's checkout. This repo's profiles now use the report (P2): the whole harness passes on it, 5,017 tests in 83 suites. The most important open item is proposal P4: this repo's `reuse_inert` list names README.md and PLAN/**, which four lint suites read.

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-018 Honest toolchain results | PASS | [E1], [E2], [E3] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (3.9, 5.4) | `tests/run-all.sh --junit test-results/harness.xml` | 5,017 passed / 0 failed / 5,017 total, 83 suites; exit 0; test key read from the JUnit report (83 ran, 0 failed, 0 expected, 0 baseline) | [E1] |
| CI | none | no CI in this repo (ADR-0001) | — |

Tool audit (3.5) per task:

| Task | Result | Output |
| --- | --- | --- |
| T1 | clean (rework 1, two readable-code patches) | [artifacts/T1/](artifacts/T1/) |
| T2 | clean | [artifacts/T2/](artifacts/T2/) |
| T3 | clean (rework 1, one fix round) | [artifacts/T3/](artifacts/T3/) |
| T4 | clean | [artifacts/T4/](artifacts/T4/) |
| T5 | clean (change request D7) | [artifacts/T5/](artifacts/T5/) |

## Targets vs measured

| Target | Threshold | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- |
| Script lint clean | exit 0; 0 findings | exit 0, 0 findings | PASS | shell-scripts profile `lint` key | [E4] |
| Test lint clean | exit 0 | exit 0, 0 findings over 94 files | PASS | test-harness profile `lint` key | [E4] |
| Doc lints clean | exit 0 | 129 passed / 0 failed | PASS | `tests/run-all.sh --suite lint/frontmatter --suite lint/step-list --suite lint/symlinks --suite lint/upstream-lineage` | [E4] |
| Report classification adds little time | not measured | not measured: no command (one yq read per run) | not measured | — | [E4] |

## Journeys

| Journey | Result | Artifacts |
| --- | --- | --- |
| JRN-001 Reuse refused when the selection changed | PASS | tests/scripts/run-toolchain.sh in [E1] |
| JRN-002 Reuse taken when everything matches | PASS | tests/scripts/run-toolchain.sh in [E1] |
| JRN-003 Cross-tree reuse only for inert paths | PASS | tests/scripts/run-toolchain.sh in [E1] |
| JRN-004 Outcomes from a JUnit report | PASS | tests/scripts/run-toolchain.sh in [E1] |
| JRN-005 No report means a failure is a failure | PASS | tests/scripts/run-toolchain.sh, tests/scripts/task-breakdown.sh in [E1] |
| JRN-006 Baseline captured and surfaced | PASS | tests/scripts/run-toolchain.sh in [E1] |
| JRN-007 Harness writes JUnit (step 2: into a missing folder) | PASS | tests/scripts/run-all-selection.sh in [E1]; step 2 red on the old run-all.sh in [E2] |
| JRN-008 Fixture stays inside itself | PASS | tests/hooks/evidence-capture-fixture.sh in [E1] |
| JRN-009 Step files name the outcomes | PASS | tests/lint/honest-results-docs.sh in [E1] |

Behaviour verification: the journeys run run-toolchain.sh and run-all.sh against fixture repositories with stub test commands writing real JUnit files. This repo's own 3.9 and 5.4 runs now classify the harness from its JUnit report, and a docs-only rerun reused the test pass of the same tree (wording-c2p1-docs). The new 3.1 baseline capture has not yet run in a live spec (this spec's 3.1 ran before T3).

## Review outcome

- Review cycles: 2 (the second after change request D7) · passes: 3 (rework 1 of 5) · Findings: 9 patched (F1 high and F2 by rework; F3 to F7, F9 and F10 applied directly), 1 routed to proposal P4 (F8), 0 dismissed (design-log.md triage entries)
- Follow-up review recommended: no
- PR quality (5.4): 0 orphans, 4 complexity issues (run-toolchain.sh size and nesting, already backlog B2; tests/run-all.sh at 355 code lines; a seventh copy of the lint `section()` helper), payload bookkeeping clean; duplicate, seam, doc and commit-hygiene checks skipped as settled by Phase 4 · [pr-quality.md](artifacts/sign-off-5.4/pr-quality.md)
- Size budget: 5 of 10 tasks, 19 of 30 changed files (budget-check.sh at 5.4) · within

## Known gaps

- Gate skipped (3.10 browser suite): this repo has no e2e-browser profile. Handoff: [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md)
- F8 (medium) until P4 is applied: this repo's `reuse_inert` names README.md and PLAN/**, which lint/install-matcher-docs, lint/review-escalation-docs, lint/review-lessons and lint/step-list read, so a README-only or PLAN-only edit reuses an earlier test pass.
- With `test_report` declared, a task whose changed files no suite covers and which owns no tests gets `empty` and fails its gate, as the spec intends (end-state lens, not_verifiable).
- Agents following the new 3.1, 3.5, 3.9 and 5.4 wording is not observed in a live run (end-state lens, not_verifiable).
- JRN-007's yq reads use yq's default XML attribute prefix; an early yq v4 release with another default is untested (standards lens, not_checked).
- `--reuse-check` across differing services_up values cannot occur here (both empty).
- Load-sensitive suites: hooks/codex-adapters died once in a parallel full run and scripts/next-spec-number failed one fixture under load; both passed on rerun of the same tree (backlog B1).
- PR quality: `run-toolchain.sh` is 511 code lines with a four-level key loop (backlog B2; [pr-quality.md](artifacts/sign-off-5.4/pr-quality.md#complexity-issues)); `tests/run-all.sh` is 355 code lines, over the 300-line threshold; `tests/lint/honest-results-docs.sh:27-37` adds a seventh copy of the lint `section()` helper.
- Tests already failing at the implementation base (`baseline` status): none (5.4 run: baseline list empty).

## Deferred

- [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md): this repo has no browser suite (3.14 line added).

## How to verify

1. `tests/run-all.sh --suite scripts/run-toolchain --suite scripts/run-all-selection --suite lint/honest-results-docs`: all pass.
2. `tests/run-all.sh --suite hooks/evidence-capture-fixture`: passes, and the caller's exclude file is unchanged.
3. In a fresh worktree, `tests/run-all.sh --junit test-results/harness.xml` creates `test-results/` and writes one testcase per suite.

## Evidence

- [E1] artifacts/sign-off-5.4/toolchain.txt and toolchain.json (whole harness on the final tree, classified from the JUnit report); artifacts/gate-3.9-cr/ (3.9 after T5)
- [E2] artifacts/phase-1-known-bad/record.md, harness.txt and harness-T5.txt (every new test red before the build)
- [E3] artifacts/review/pass-1/ (review cycle 2 lens files); artifacts/review/cycle-1/ (first cycle)
- [E4] artifacts/review/pass-1/review-targets.yaml and targets/
