# Verification plan: Test purpose and surface

Spec: [spec.md](spec.md)

## End state

- [ ] CAP-NEW-test-purpose: the verification-plan template's Journeys table has Purpose and Surface columns, and 0.5.2 tells the writer to choose the cheapest surface that crosses the journey's boundary or link an existing check.
- [ ] CAP-NEW-test-purpose: 1.4 states the three purpose rules: changed must fail on the known-bad build on an assertion, preserved must pass on both the known-bad build and after, fault is not judged at 1.4; the blanket "every journey fails under E2E_INJECT_FAULT" rule is gone.
- [ ] CAP-NEW-test-purpose: 3.11 runs each fault journey twice on the green build, a control run that must pass and a perturbed run that must show the declared outcome.
- [ ] CAP-NEW-test-purpose: 1.3 builds a browser suite only for browser-surface journeys, and 3.13 no longer says both suites always exist on the full path.
- [ ] CAP-NEW-test-purpose: the implementation agent writes `purpose` on each `tests_added` entry and check-task-result.sh rejects a missing or unknown purpose when the spec's plan has a Purpose column.
- [ ] CAP-NEW-test-purpose: the review end-state lens judges a test against its declared purpose.

## Journeys

| Id | Journey | Proves | Steps | Expected outcome | Check |
| --- | --- | --- | --- | --- | --- |
| JRN-001 | Plan template carries purpose and surface | CAP-NEW-test-purpose | 1. Read assets/verification-plan.md and discovery-impact 0.5.2. | Purpose and Surface columns; the cheapest-surface rule and the existing-check link are stated. | `tests/lint/test-purpose-plan-docs.sh`, cases titled JRN-001 |
| JRN-002 | 1.4 judges by purpose | CAP-NEW-test-purpose | 1. Read verification-setup 1.4. | Changed, preserved and fault rules present; no blanket fault-run requirement. | `tests/lint/test-purpose-rules-docs.sh`, cases titled JRN-002 |
| JRN-003 | Fault check from a green control | CAP-NEW-test-purpose | 1. Read implementation-finish 3.10-3.11. | Control then perturbed run for each fault journey, with pass conditions. | `tests/lint/test-purpose-rules-docs.sh`, cases titled JRN-003 |
| JRN-004 | Browser suite only when needed | CAP-NEW-test-purpose | 1. Read verification-setup 1.3, implementation-waves 3.13, the tests-in-tasks rule. | 1.3 runs only for browser journeys; 3.13 reads surfaces. | `tests/lint/test-purpose-rules-docs.sh`, cases titled JRN-004 |
| JRN-005 | Result files carry purpose | CAP-NEW-test-purpose | 1. check-task-result.sh on a result file with purpose on each tests_added. 2. One missing purpose with a plan that has the column. 3. One missing purpose with an older plan. | 1 passes; 2 exits 1 naming the entry; 3 passes. | `tests/scripts/check-task-result.sh`, cases titled JRN-005 |
| JRN-006 | Agents know the rules | CAP-NEW-test-purpose | 1. Read implementation.md and review-end-state.md. | Implementation writes purpose and never weakens a preserved test to make it fail; end-state judges by purpose. | `tests/lint/test-purpose-agents-docs.sh`, cases titled JRN-006 |

## Fixtures and oracles

| Fixture or oracle | What it provides | Source | Used by |
| --- | --- | --- | --- |
| Document search | Required and forbidden strings per file | A doc lint suite beside `tests/lint/stakeholder-asks-docs.sh` | JRN-001 to JRN-004, JRN-006 |
| Result-file fixtures | implementation.yaml variants and plan variants | `tests/fixtures/result-briefs.sh` style inline files | JRN-005 |

## Targets

Run every command in bash from the spec checkout root.

| Target | Kind | Threshold | How measured (exact command) | Source of the threshold |
| --- | --- | --- | --- | --- |
| Script lint clean | errors | exit 0; 0 shellcheck and comment findings | the `lint` key of `.workflow/profiles/shell-scripts.md`, run as written there | `.workflow/profiles/shell-scripts.md` § Toolchain |
| Test lint clean | errors | exit 0 | the `lint` key of `.workflow/profiles/test-harness.md`, run as written there | `.workflow/profiles/test-harness.md` § Toolchain |
| Doc lints clean | errors | exit 0 | `tests/run-all.sh --suite lint/frontmatter --suite lint/step-list --suite lint/symlinks --suite lint/upstream-lineage` | `.workflow/profiles/agent-docs.md` § Toolchain |
| Load budget kept | performance | exit 0: new-feature start at most 45,000 bytes, implementation resume at most 55,000 | `tests/run-all.sh --suite lint/workflow-load-size` | spec.md constraint (ADR-0004 byte budget) |

## Suites

| Suite | Profile key | Command (copied from the profile) | CI check | Known-bad-build evidence (1.4) |
| --- | --- | --- | --- | --- |
| Harness | `test` | `tests/run-all.sh --junit test-results/harness.xml` | none | `artifacts/phase-1-known-bad/harness.txt`, `harness.xml`, `record.md` |
| Browser | `e2e` | none: no e2e-browser profile and no journey with a browser surface | none | none (1.3 skipped) |
