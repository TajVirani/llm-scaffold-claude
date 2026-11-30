# Verification plan: Fewer stakeholder asks

Spec: [spec.md](spec.md)

## End state

- [ ] CAP-NEW-standing-assumptions: conventions.md says assumptions are listed with reasons in the next stakeholder update and stand unless the stakeholder objects; no step file or asset contains "Keep these assumptions?".
- [ ] CAP-NEW-standing-assumptions: the blocking rule names observable behaviour, acceptance criteria, scope and publication, plus hard-to-reverse actions.
- [ ] CAP-NEW-standing-assumptions: task breakdown shows the breakdown with reasons and asks only an over-budget split or a hitl task; "breakdown quiz" no longer names an ask.
- [ ] CAP-NEW-standing-assumptions: the questioning loop merges deeper-prompt agreement and goal confirmation into one question when the first round has no decision question.
- [ ] CAP-NEW-standing-assumptions: task-breakdown states test-to-task assignment, test file placement and shared test files are the agent's call.
- [ ] CAP-NEW-standing-assumptions: sign-off 5.5 and discovered-work 00.25 ask no veto question; report.md lists the spec's assumptions.
- [ ] CAP-NEW-standing-assumptions: `lint/workflow-load-size` passes.

## Journeys

| Id | Journey | Proves | Steps | Expected outcome | Check |
| --- | --- | --- | --- | --- | --- |
| JRN-001 | Assumptions shown and standing | CAP-NEW-standing-assumptions | 1. Read conventions.md Asking the stakeholder and the Assumed shape. | Shown-and-stand rule and the Shown line present; no veto question anywhere under .agents/. | `tests/lint/assumptions-rule-docs.sh`, cases titled JRN-001 |
| JRN-002 | Blocking list | CAP-NEW-standing-assumptions | 1. Read the blocking rule. | Names observable behaviour, acceptance criteria, scope, publication and hard-to-reverse actions. | `tests/lint/assumptions-rule-docs.sh`, cases titled JRN-002 |
| JRN-003 | Breakdown shown, not quizzed | CAP-NEW-standing-assumptions | 1. Read task-breakdown 2.1-2.3 and verification-setup 1.2. | Breakdown entry shown with reasons; only split and hitl asked. | `tests/lint/breakdown-shown-docs.sh`, cases titled JRN-003 |
| JRN-004 | One goal, one question | CAP-NEW-standing-assumptions | 1. Read questioning-loop Entry and 0.3.19 and the deeper-prompt skill. | The merge condition and the single question are stated. | `tests/lint/one-goal-docs.sh` and `tests/lint/deeper-prompt-goal-docs.sh`, cases titled JRN-004 |
| JRN-005 | Test ownership is the agent's | CAP-NEW-standing-assumptions | 1. Read task-breakdown 2.5. | Assignment, placement and shared test files stated as the agent's call. | `tests/lint/breakdown-shown-docs.sh`, cases titled JRN-005 |
| JRN-006 | No veto at sign-off or discovered work | CAP-NEW-standing-assumptions | 1. Read sign-off 5.4-5.5 and discovered-work 00.25. | No veto question; report lists assumptions. | `tests/lint/signoff-assumptions-docs.sh`, cases titled JRN-006 |
| JRN-007 | Load budget holds | CAP-NEW-standing-assumptions | 1. `tests/run-all.sh --suite lint/workflow-load-size`. | Passes. | `tests/lint/workflow-load-size.sh` |

## Fixtures and oracles

| Fixture or oracle | What it provides | Source | Used by |
| --- | --- | --- | --- |
| Document search | Required and forbidden strings per file | Updated `tests/lint/stakeholder-asks-docs.sh` | JRN-001 to JRN-006 |
| Load budget lint | Byte count of the start path | `tests/lint/workflow-load-size.sh` | JRN-007 |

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
