# Proposals: Honest test results

Spec: [spec.md](spec.md) · Report: [report.md](report.md)

Status values: `proposed` · `approved` · `modified` · `rejected`

## Capabilities

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P1 | `.workflow/capabilities.md` | CAP-018 \| Honest toolchain results: `run-toolchain.sh` reuses a pass only when tree, commands and the test selection (own, excluded and changed selectors, test_scoped, e2e, services_up) match, reuses across trees only for a profile's `reuse_inert` paths, and with a profile `test_report` (JUnit) classifies the test key as pass, empty, interrupted, expected, baseline or fail, only empty, interrupted and fail failing the run; without a report any nonzero exit fails; 3.1 captures the base's failing tests, never a Phase 1 test; `tests/run-all.sh --junit` writes the report \| [.workflow/specs/done/00022-honest-test-results](specs/done/00022-honest-test-results/spec.md) | Without it, 0.3.1 would not find the reuse and outcome rules when a later request touches test results. | spec.md § Capabilities | approved | approved at 5.5 ("Approve all") |

## Profiles

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P2 | `.workflow/profiles/shell-scripts.md`, `test-harness.md`, `agent-docs.md` § Toolchain, and `.gitignore` | `test: "tests/run-all.sh --junit test-results/harness.xml"`; `test_scoped` gains the same `--junit test-results/harness.xml`; `test_report: "test-results/harness.xml"`; `reuse_inert: ["README.md", "PLAN/**", "*.html"]`; `.gitignore` gains `/test-results/` | Without it this repo's own gates get no test outcomes (every nonzero exit is a plain fail, no expected or baseline) and every README or PLAN edit reruns the five-minute harness. | design-log D4, Assumed: harness report in this repo | approved | approved at 5.5 ("Approve all") |
| P3 | `.workflow/profiles/TEMPLATE.md` § Toolchain, and `.workflow/deferred/per-task-scoped-runs.md` | Replace the `test_scoped` comment's "a failing test is recorded `unscoped` (a warning, not a failure)" with "a failing test fails the run unless `test_report` lets it be told apart"; add commented `test_report` and `reuse_inert` lines as in the project-setup template; in the shelf item, drop the `unscoped` description | Without it, a work type created from this repo's template would expect the removed `unscoped` warning. | 1.2 discovered-work ruling; review pass 2 gaps | approved | approved at 5.5 ("Approve all") |
| P4 | `.workflow/profiles/shell-scripts.md`, `test-harness.md`, `agent-docs.md` § Toolchain | `reuse_inert: ["*.html"]`: drop `README.md` and `PLAN/**`, which lint/install-matcher-docs, lint/review-escalation-docs, lint/review-lessons and lint/step-list read | Without it a README-only or PLAN-only edit that breaks one of those suites reuses an earlier test pass at 3.9 and 5.4. | F8 (review cycle 2, pass 1); corrects D4 | approved | approved at 5.5 ("Approve all") |
