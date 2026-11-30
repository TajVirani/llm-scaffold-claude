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
| JRN-001 | Plan template carries purpose and surface | CAP-NEW-test-purpose | 1. Read assets/verification-plan.md and discovery-impact 0.5.2. | Purpose and Surface columns; the cheapest-surface rule and the existing-check link are stated. | MISSING |
| JRN-002 | 1.4 judges by purpose | CAP-NEW-test-purpose | 1. Read verification-setup 1.4. | Changed, preserved and fault rules present; no blanket fault-run requirement. | MISSING |
| JRN-003 | Fault check from a green control | CAP-NEW-test-purpose | 1. Read implementation-finish 3.10-3.11. | Control then perturbed run for each fault journey, with pass conditions. | MISSING |
| JRN-004 | Browser suite only when needed | CAP-NEW-test-purpose | 1. Read verification-setup 1.3, implementation-waves 3.13, the tests-in-tasks rule. | 1.3 runs only for browser journeys; 3.13 reads surfaces. | MISSING |
| JRN-005 | Result files carry purpose | CAP-NEW-test-purpose | 1. check-task-result.sh on a result file with purpose on each tests_added. 2. One missing purpose with a plan that has the column. 3. One missing purpose with an older plan. | 1 passes; 2 exits 1 naming the entry; 3 passes. | MISSING |
| JRN-006 | Agents know the rules | CAP-NEW-test-purpose | 1. Read implementation.md and review-end-state.md. | Implementation writes purpose and never weakens a preserved test to make it fail; end-state judges by purpose. | MISSING |

## Fixtures and oracles

| Fixture or oracle | What it provides | Source | Used by |
| --- | --- | --- | --- |
| Document search | Required and forbidden strings per file | A doc lint suite beside `tests/lint/stakeholder-asks-docs.sh` | JRN-001 to JRN-004, JRN-006 |
| Result-file fixtures | implementation.yaml variants and plan variants | `tests/fixtures/result-briefs.sh` style inline files | JRN-005 |

## Targets

<Filled at 1.1.>

## Suites

<Filled at 1.5.>
