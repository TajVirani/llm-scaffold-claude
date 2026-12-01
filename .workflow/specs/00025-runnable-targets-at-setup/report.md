# Report: Runnable targets at verification setup

Spec: [spec.md](spec.md) · Design log: [design-log.md](design-log.md) · Proposals: [proposals.md](proposals.md)

## Summary

Verification setup now proves every Targets command before any feature code exists. At 1.1 the main session launches review-targets with `mode: preflight`; it runs each command once in the spec worktree (starting services through `services_up`), records a Baseline value or marks a row `depends`, and writes `artifacts/targets-preflight/review-targets.yaml`, which `check-review-findings.sh` validates. 3.16 reruns it for rows whose dependency a merged task supplied, and the 4.3 measurement stays independent. Four tasks in one wave, one rework (F1), `cacc148`..`d2ade93`. pr-quality at 5.4 found a defect in the dependent-target path (Depends on is never filled before the preflight reads it): see Open items.

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-NEW-target-preflight Target commands proven at verification setup | PASS for the launch header, result check, agent procedure, template columns and 3.16 rerun (JRN-001-005); the dependent-target path is defective as written (Open items, depends-on-never-filled) | [E1] [E2] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (3.9) | `tests/run-all.sh --junit test-results/harness.xml` | 5196 passed / 0 failed / 5196 total (96 suites), exit 0; reused from gate-3.9-r1 | [E1] |
| CI | none: this repo has no CI | not run | |

| Task | Result | Output |
| --- | --- | --- |
| T1 | clean (mini-review R1 names patched) | [artifacts/T1/](artifacts/T1/) |
| T2 | clean (one 3.8 fix round: blank-reason check limited to the preflight file) | [artifacts/T2/](artifacts/T2/) |
| T3 | clean (mini-review R1 name patched) | [artifacts/T3/](artifacts/T3/) |
| T4 | clean (R4 comment patched; 3.16 merge conflict in tests/README.md resolved; rework 1 for F1) | [artifacts/T4/](artifacts/T4/) |

## Targets vs measured

| Target | Threshold | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- |
| Script lint clean | exit 0; 0 shellcheck and comment findings | 0 shellcheck findings, 0 comment findings (exit 0) | PASS | the `lint` key of `.workflow/profiles/shell-scripts.md` | [E3] |
| Test lint clean | exit 0 | 0 shellcheck findings, 0 comment findings (exit 0) | PASS | the `lint` key of `.workflow/profiles/test-harness.md` | [E3] |
| Doc lints clean | exit 0 | 129 passed, 0 failed across 4 suites (exit 0) | PASS | `tests/run-all.sh --suite lint/frontmatter --suite lint/step-list --suite lint/symlinks --suite lint/upstream-lineage` | [E3] |
| Load budget kept | new-feature start ≤ 45,000 B, implementation resume ≤ 55,000 B | exit 0; 14 passed (54,884 B resume, 41,366 B start, measured at triage) | PASS | `tests/run-all.sh --suite lint/workflow-load-size` | [E3] |

## Journeys

| Journey | Result | Evidence (local path) |
| --- | --- | --- |
| JRN-001 1.1 runs the preflight | PASS | `artifacts/gate-3.9-r1/` (lint/target-preflight-docs) |
| JRN-002 Launch header accepts preflight | PASS | `artifacts/gate-3.9-r1/` (scripts/resolve-launch) |
| JRN-003 Preflight result checked | PASS | `artifacts/gate-3.9-r1/` (scripts/check-review-findings) |
| JRN-004 Agent knows preflight | PASS | `artifacts/gate-3.9-r1/` (lint/review-targets-preflight-docs) |
| JRN-005 Template and wave merge | PASS | `artifacts/gate-3.9-r1/` (lint/target-preflight-docs) |

All five journeys have Surface `harness`: their checks are doc lints and script tests, red on the baseline at 1.4 ([E4]) and green at 3.9.

## Review outcome

One review pass, no failed lens. F1 (RE-1, medium: the preflight rerun renamed the file it copies rows from) was fixed in rework 1 of 5; F2 (RS-1, low, R3 comment) was patched directly; F3 settled a gap. `followup_review_recommended: false`. pr-quality at 5.4: 18 findings over 7 checks, recorded below.

## Known gaps

- Whether a live review-targets agent follows the Preflight section: proven only through doc lints; the first real 1.1 preflight on a later spec settles it.
- The targets lens ran its lint rows without sourcing isolation.env, which this session's worktree isolation refused; the rows read no isolation value.
- Defect in the dependent-target path (Open items, depends-on-never-filled).
- CI: none in this repo.

## Assumptions

- Placement: feature-workflow with the review-targets agent definition; no placement ADR (no new module or boundary).
- Failing preflight: fixed and rerun once at 1.1, then given its reason (moves an existing outcome earlier; nothing new blocks).
- Baseline column: a Baseline column in Targets, with the preflight output under artifacts/targets-preflight/ (additive column; the lens ignores it).
- Services claim: the lens and the preflight start services through services_up themselves (fixes a doc-vs-code mismatch; no behaviour removed).
- Linking a target to the work it waits for: Depends on names what the feature supplies, never a task id; 2.5 writes the criterion into the supplying task (keeps the behaviour without a schema change).
- Preflight file shape: check-review-findings.sh recognises the targets-preflight path, needs no pass number, and accepts runnable, baseline, depends, not_runnable (contained in the checker; 4.3 files unchanged).
- Journey purpose and surface: every journey is `changed` and `harness` (each reads a doc or runs a script).
- Interfaces under test: resolve-launch.sh, check-review-findings.sh, and doc lints over the step files and agent (existing seams).
- One doc-lint suite per task: JRN-004 split into its own suite (test selection is per suite).

## Open items

- depends-on-never-filled (convoluted, found at 5.4): Depends on is never written before the preflight reads it, so a target whose script the feature supplies is "fixed" at 1.1 and loses its command. Recommended: fold in.
- preflight-doc-gaps (convoluted, found at 5.4): ambiguous step numbers in the Preflight section, 3.16 not naming `mode: preflight`, the 2.5 criterion, an unread Baseline, the template header, the Depends on list, and the services_up caller lists. Recommended: fold in.
- preflight-mentions-elsewhere (scope-expanding, found at 5.4): docs this change left incomplete (1.1-only mentions, `serve` and `services_up` descriptions, README). Recommended: fold in.
- services-start-entry-point (scope-expanding, found at 5.4): services_up start logic in three places. Recommended: keep for later.
- resolve-launch-header-tidy, review-targets-preflight-split, stale-lineage-reason (found at 5.4), blank reason in review pass files (found at 3.7): Recommended: drop.

## Deferred

None.

## How to verify

```bash
tests/run-all.sh --suite lint/target-preflight-docs --suite lint/review-targets-preflight-docs --suite scripts/resolve-launch --suite scripts/check-review-findings
tests/run-all.sh -v --suite lint/workflow-load-size
```

## Size budget

4 of 10 tasks, 9 of 30 changed files (excluding 6 test files and the spec folder): within. Files: `.agents/agents/review-targets.md`, `.agents/skills/feature-workflow/assets/verification-plan.md`, `modules/implementation-waves.md`, `modules/task-breakdown.md`, `modules/verification-setup.md`, `references/launching.md`, `scripts/check-review-findings.sh`, `scripts/resolve-launch.sh`, `scripts/rules-setting.sh`.

## PR quality

2 duplicate patterns, 3 orphan findings, 5 complexity issues, 0 seam violations (4 seam findings), 2 doc mismatches + 7 drift notes, 3 commit-hygiene findings (the workflow-data subjects already open as 00014 B2), 1 payload-bookkeeping note ([pr-quality.md](artifacts/sign-off-5.4/pr-quality.md)).

## Evidence

- [E1] [artifacts/sign-off-5.4/toolchain.txt](artifacts/sign-off-5.4/toolchain.txt) (reused from gate-3.9-r1)
- [E2] [artifacts/review/pass-1/review-end-state.yaml](artifacts/review/pass-1/review-end-state.yaml)
- [E3] [artifacts/review/pass-1/review-targets.yaml](artifacts/review/pass-1/review-targets.yaml)
- [E4] [artifacts/phase-1-known-bad/record.md](artifacts/phase-1-known-bad/record.md)
