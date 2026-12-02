# Report: Runnable targets at verification setup

Spec: [spec.md](spec.md) · Design log: [design-log.md](design-log.md) · Proposals: [proposals.md](proposals.md)

## Summary

Verification setup now proves every Targets command before any feature code exists. At 1.1 each Targets row is written with its Depends on (or `none`), then the main session launches review-targets with `mode: preflight`: it runs each command once in the spec worktree (starting services through `services_up`), records a Baseline value, or marks a row `depends` and keeps its command, and writes `artifacts/targets-preflight/review-targets.yaml`, which `check-review-findings.sh` validates. 1.2 and 3.16 rerun it for rows whose dependency has just been built; the sign-off report shows each Baseline beside the measured value; the 4.3 measurement stays independent. Ten tasks in four builds (T5-T10 from three 5.6 change requests), one rework, `cacc148`..`89f7cd54`.

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-NEW-target-preflight Target commands proven at verification setup | PASS (JRN-001 to JRN-011) | [E1] [E2] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (3.9) | `tests/run-all.sh --junit test-results/harness.xml` | 5251 passed / 0 failed / 5251 total (102 suites), exit 0 | [E1] |
| CI | none: this repo has no CI | not run | |

| Task | Result | Output |
| --- | --- | --- |
| T1 | clean (mini-review R1 names patched) | [artifacts/T1/](artifacts/T1/) |
| T2 | clean (one 3.8 fix round) | [artifacts/T2/](artifacts/T2/) |
| T3 | clean (mini-review R1 name patched) | [artifacts/T3/](artifacts/T3/) |
| T4 | clean (R4 patched; merge conflict resolved; rework 1 for F1) | [artifacts/T4/](artifacts/T4/) |
| T5 | clean | [artifacts/T5/](artifacts/T5/) |
| T6 | clean | [artifacts/T6/](artifacts/T6/) |
| T7 | clean | [artifacts/T7/](artifacts/T7/) |
| T8 | clean (mini-review R5 wording patched) | [artifacts/T8/](artifacts/T8/) |
| T9 | clean | [artifacts/T9/](artifacts/T9/) |
| T10 | clean | [artifacts/T10/](artifacts/T10/) |

## Targets vs measured

| Target | Threshold | Baseline | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- | --- |
| Script lint clean | exit 0; 0 shellcheck and comment findings | exit 0 (1.1, run by hand) | 0 findings, exit 0 | PASS | the `lint` key of `.workflow/profiles/shell-scripts.md` | [E3] |
| Test lint clean | exit 0 | exit 0 (1.1, run by hand) | 0 findings, exit 0 | PASS | the `lint` key of `.workflow/profiles/test-harness.md` | [E3] |
| Doc lints clean | exit 0 | 129 passed (1.1, run by hand) | 129 passed, 0 failed (4 suites) | PASS | `tests/run-all.sh --suite lint/frontmatter --suite lint/step-list --suite lint/symlinks --suite lint/upstream-lineage` | [E3] |
| Load budget kept | start ≤ 45,000 B, resume ≤ 55,000 B | resume 54,933 B (1.1) | start 41,366 B, resume 54,904 B | PASS | `tests/run-all.sh --suite lint/workflow-load-size` | [E3] |

This spec's own Targets table predates the Baseline column; the Baseline values are the 1.1 dry runs logged in design-log.md ("Targets filled (1.1)").

## Journeys

| Journey | Result | Evidence (local path) |
| --- | --- | --- |
| JRN-001 1.1 runs the preflight | PASS | `artifacts/gate-3.9-w2/` (lint/target-preflight-docs) |
| JRN-002 Launch header accepts preflight | PASS | `artifacts/gate-3.9-w2/` (scripts/resolve-launch) |
| JRN-003 Preflight result checked | PASS | `artifacts/gate-3.9-w2/` (scripts/check-review-findings) |
| JRN-004 Agent knows preflight | PASS | `artifacts/gate-3.9-w2/` (lint/review-targets-preflight-docs) |
| JRN-005 Template and wave merge | PASS | `artifacts/gate-3.9-w2/` (lint/target-preflight-docs) |
| JRN-006 Depends on written with the row | PASS | `artifacts/gate-3.9-w2/` (lint/preflight-depends-docs, lint/review-targets-preflight-steps-docs) |
| JRN-007 Report shows Baseline | PASS | `artifacts/gate-3.9-w2/` (lint/preflight-depends-docs) |
| JRN-008 Preflight doc gaps closed | PASS | `artifacts/gate-3.9-w2/` (lint/preflight-depends-docs, lint/review-targets-preflight-steps-docs) |
| JRN-009 Preflight named where it runs | PASS | `artifacts/gate-3.9-w3/` (lint/preflight-mentions-docs, lint/setup-preflight-docs) |
| JRN-010 Preflight services failure has one route | PASS | `artifacts/gate-3.9-w4/` (lint/preflight-services-route-docs) |
| JRN-011 Blocked rerun keeps copied rows | PASS | `artifacts/gate-3.9-w4/` (lint/preflight-blocked-rerun-docs) |

All journeys have Surface `harness`, red on the baseline at 1.4 ([E4]) and green at 3.9.

## Review outcome

Four review cycles, no failed lens. Cycle 1: F1 (medium) fixed in rework 1 of 5, F2 (low) patched directly. Cycle 2: F4 (low, wording) patched directly. Cycle 3: F5, F6 (low, wording) and F7 (R3 comment) patched directly. Cycle 4: F8 (low, wording) patched directly; outcome clean, to sign-off. `followup_review_recommended: false`.

## Known gaps

- No live target preflight has run: the agent text is proven by doc lints only; the first real 1.1 preflight on a later spec settles it.
- The targets lens ran its lint rows without sourcing isolation.env, which this session's worktree isolation refused; the rows read no isolation value.
- CI: none in this repo.

## Assumptions

- Placement: feature-workflow with the review-targets agent definition; no placement ADR (no new module or boundary).
- Failing preflight: fixed and rerun once at 1.1, then given its reason (moves an existing outcome earlier).
- Baseline column: a Baseline column in Targets (additive).
- Services claim: the lens and the preflight start services through services_up themselves (fixes a doc-vs-code mismatch).
- Linking a target to the work it waits for: Depends on names what the feature supplies, never a task id.
- Preflight file shape: the checker recognises the targets-preflight path and the four preflight results.
- Journey purpose and surface: every journey is `changed` and `harness`.
- Interfaces under test: resolve-launch.sh, check-review-findings.sh and doc lints (existing seams).
- One doc-lint suite per task: test selection is per suite.
- Dependencies Phase 1 supplies: 1.2 reruns the preflight for rows its harness supplies.
- A service in Depends on: `depends` until a rerun that names the row runs its command.
- A Baseline read at 3.16: kept, labelled with where it was read.
- D7 and D8 (not asked again): the stakeholder's rulings named the services-failure and blocked-rerun fixes.

## Open items

None waiting: every item found at sign-off is ruled (services-start-entry-point kept for later; four items dropped).

## Deferred

None.

## How to verify

```bash
tests/run-all.sh --suite lint/target-preflight-docs --suite lint/review-targets-preflight-docs --suite lint/preflight-depends-docs --suite lint/review-targets-preflight-steps-docs --suite lint/preflight-mentions-docs --suite lint/setup-preflight-docs --suite scripts/resolve-launch --suite scripts/check-review-findings
tests/run-all.sh -v --suite lint/workflow-load-size
```

## Size budget

10 of 10 tasks, 18 of 30 changed files (excluding tests and the spec folder): within. Files: `.agents/agents/review-targets.md`; feature-workflow `assets/report.md`, `assets/verification-plan.md`, `modules/implementation-waves.md`, `modules/sign-off.md`, `modules/task-breakdown.md`, `modules/verification-setup.md`, `references/launching.md`, `scripts/check-review-findings.sh`, `scripts/resolve-launch.sh`, `scripts/rules-setting.sh`, `scripts/run-toolchain.sh`; project-setup `assets/docs/rules.md`, `assets/profiles/TEMPLATE.md`, `assets/profiles/examples/e2e-browser.md`, `modules/files.md`, `modules/profiles.md`; `README.md`.

## PR quality

Duplicate, seam, doc and commit-hygiene checks skipped (settled by the review); 0 orphans, 0 complexity findings, 0 payload findings ([pr-quality.md](artifacts/sign-off-5.4/pr-quality.md)).

## Evidence

- [E1] [artifacts/gate-3.9-w4/toolchain.txt](artifacts/gate-3.9-w4/toolchain.txt); [artifacts/sign-off-5.4/toolchain.json](artifacts/sign-off-5.4/toolchain.json) (reused)
- [E2] [artifacts/review/pass-1/review-end-state.yaml](artifacts/review/pass-1/review-end-state.yaml)
- [E3] [artifacts/review/pass-1/review-targets.yaml](artifacts/review/pass-1/review-targets.yaml)
- [E4] [artifacts/phase-1-known-bad/record.md](artifacts/phase-1-known-bad/record.md)
