# Verification plan: Runnable targets at verification setup

Spec: [spec.md](spec.md)

## End state

- [ ] CAP-NEW-target-preflight: 1.1 launches review-targets with `mode: preflight` after filling Targets, fixes and reruns failing rows, and records a reason for a row that still cannot run, all before 1.2.
- [ ] CAP-NEW-target-preflight: resolve-launch.sh accepts `mode: preflight` for review-targets only and refuses it for other task types.
- [ ] CAP-NEW-target-preflight: the review-targets definition describes preflight: check prerequisites, inputs, services (via services_up) and output format, read a baseline, mark a row that depends on feature work, write artifacts/targets-preflight/review-targets.yaml.
- [ ] CAP-NEW-target-preflight: check-review-findings.sh validates the preflight file (result runnable, baseline, depends, not_runnable; reason required for the last two).
- [ ] CAP-NEW-target-preflight: the Targets template has Baseline and Depends on columns, and 3.16 runs the first check of a row whose dependency task just merged.
- [ ] CAP-NEW-target-preflight: review-targets starts services through services_up itself; the claim that 3.9 already started them is gone.

## Journeys

| Id | Journey | Proves | Steps | Expected outcome | Check |
| --- | --- | --- | --- | --- | --- |
| JRN-001 | 1.1 runs the preflight | CAP-NEW-target-preflight | 1. Read verification-setup 1.1. | Preflight launch, fix loop and reason rule present before 1.2. | MISSING |
| JRN-002 | Launch header accepts preflight | CAP-NEW-target-preflight | 1. resolve-launch.sh with review-targets and mode preflight. 2. With implementation and mode preflight. | 1 allowed; 2 denied. | MISSING |
| JRN-003 | Preflight result checked | CAP-NEW-target-preflight | 1. check-review-findings.sh on valid and invalid preflight files. | Valid exits 0; missing reason or unknown result exits 1. | MISSING |
| JRN-004 | Agent knows preflight | CAP-NEW-target-preflight | 1. Read review-targets.md. | Preflight procedure, services_up start, output path; no stale 3.9 claim. | MISSING |
| JRN-005 | Template and wave merge | CAP-NEW-target-preflight | 1. Read assets/verification-plan.md and implementation-waves 3.16. | Baseline and Depends on columns; dependent-target check at 3.16. | MISSING |

## Fixtures and oracles

| Fixture or oracle | What it provides | Source | Used by |
| --- | --- | --- | --- |
| Launch payloads | Agent tool payloads for resolve-launch | Existing pre-launch suite helpers | JRN-002 |
| Preflight files | Valid and invalid YAML | Inline | JRN-003 |
| Document search | Strings per file | A doc lint suite | JRN-001, JRN-004, JRN-005 |

## Targets

<Filled at 1.1.>

## Suites

<Filled at 1.5.>
