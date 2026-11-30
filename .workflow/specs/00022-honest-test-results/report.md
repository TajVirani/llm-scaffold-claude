# Report: Honest test results

Spec: [spec.md](spec.md) · Verification plan: [verification-plan.md](verification-plan.md) · Baseline: `c7b004eb76abfb5f5ce0836e47f2108f3adbe2c9` · Head: `d5a1f07`

## Summary

run-toolchain.sh now reuses a pass only when the tree, the commands and the test selection match, reuses across trees only for a profile's `reuse_inert` paths, and with a profile `test_report` (JUnit) gives a test run one of six outcomes, only empty, interrupted and fail failing it; without a report any nonzero exit fails, and `unscoped` is gone. tests/run-all.sh writes JUnit with `--junit`, and the evidence-capture fixture no longer touches the caller's checkout. The whole harness passes (5,015 tests); the most important gap is that this repo's own profiles adopt `test_report` and `reuse_inert` only through proposal P2.

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-018 Honest toolchain results | PASS | [E1], [E2], [E3] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (3.9, 5.4) | `tests/run-all.sh` | 5,015 passed / 0 failed / 5,015 total, 83 suites; exit 0 (5.4 reused the run on the same tree, wording-p2-docs) | [E1] |
| CI | none | no CI in this repo (ADR-0001) | — |

Tool audit (3.5) per task:

| Task | Result | Output |
| --- | --- | --- |
| T1 | clean (rework 1, two readable-code patches) | [artifacts/T1/](artifacts/T1/) |
| T2 | clean | [artifacts/T2/](artifacts/T2/) |
| T3 | clean (rework 1, one fix round) | [artifacts/T3/](artifacts/T3/) |
| T4 | clean | [artifacts/T4/](artifacts/T4/) |

## Targets vs measured

| Target | Threshold | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- |
| Script lint clean | exit 0; 0 findings | exit 0, 0 findings | PASS | shell-scripts profile `lint` key | [E4] |
| Test lint clean | exit 0 | exit 0 | PASS | test-harness profile `lint` key | [E4] |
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
| JRN-007 Harness writes JUnit | PASS | tests/scripts/run-all-selection.sh in [E1] |
| JRN-008 Fixture stays inside itself | PASS | tests/hooks/evidence-capture-fixture.sh in [E1] |
| JRN-009 Step files name the outcomes | PASS | tests/lint/honest-results-docs.sh in [E1] |

Behaviour verification: the journeys run run-toolchain.sh and run-all.sh against fixture repositories with stub test commands writing real JUnit files; the new 3.1 baseline capture has not yet run in a live spec (this spec's 3.1 ran before T3).

## Review outcome

- Review passes: 2 (rework 1 of 5) · Findings: 6 patched (F1 high and F2 by rework; F3 to F6 applied directly), 0 left open, 0 dismissed (design-log.md triage entries)
- Follow-up review recommended: no
- PR quality (5.4): 1 orphan (pre-existing `xfail()` in tests/lib/common.sh), 1 complexity issue (run-toolchain.sh at 511 code lines, threshold 300), payload bookkeeping clean; duplicate, seam, doc and commit-hygiene checks skipped as settled by Phase 4 · [pr-quality.md](artifacts/sign-off-5.4/pr-quality.md)
- Size budget: 4 of 10 tasks, 12 of 30 changed files (budget-check.sh at 5.4) · within

## Known gaps

- Gate skipped (3.10 browser suite): this repo has no e2e-browser profile. Handoff: [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md)
- This repo's profiles name no `test_report` or `reuse_inert` until P2 is applied at 5.3; .workflow/profiles/TEMPLATE.md and the per-task-scoped-runs shelf item still describe `unscoped` until P3 (triage pass 2 gaps).
- Agents following the new 3.1, 3.5, 3.9 and 5.4 wording is not observed in a live run (end-state lens, not_verifiable).
- `--reuse-check` across differing services_up values cannot occur here (both empty).
- Load-sensitive suites: hooks/codex-adapters died once in a parallel full run and scripts/next-spec-number failed one fixture under load; both passed on rerun of the same tree.
- PR quality: `run-toolchain.sh` is 511 code lines, over the 300-line complexity threshold (split suggested in [pr-quality.md](artifacts/sign-off-5.4/pr-quality.md#complexity-issues)); `tests/lib/common.sh:42` `xfail()` has no caller (pre-existing).
- Tests already failing at the implementation base (`baseline` status): none (no `test_report` in this repo's profiles yet).

## Deferred

- [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md): this repo has no browser suite (3.14 line added).

## How to verify

1. `tests/run-all.sh --suite scripts/run-toolchain --suite scripts/run-all-selection --suite lint/honest-results-docs`: all pass.
2. `tests/run-all.sh --suite hooks/evidence-capture-fixture`: passes, and the caller's exclude file is unchanged.
3. After P2 is applied, `tests/run-all.sh --junit test-results/harness.xml` writes one testcase per suite.

## Evidence

- [E1] artifacts/wording-p2-docs/toolchain.txt (whole harness on the final tree) and artifacts/sign-off-5.4/toolchain.json (reused_from wording-p2-docs)
- [E2] artifacts/phase-1-known-bad/record.md (every new test red before the build)
- [E3] artifacts/review/cycle-1/pass-2/ (lens files)
- [E4] artifacts/review/cycle-1/pass-2/review-targets.yaml and targets/
