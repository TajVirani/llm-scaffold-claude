---
spec: .workflow/specs/00025-runnable-targets-at-setup
date: 2026-12-01
verdict: accepted-with-open-items
---

# Retrospective: Runnable targets at verification setup

## Summary

- Spec: `.workflow/specs/00025-runnable-targets-at-setup/spec.md` (capabilities: CAP-NEW-target-preflight, proposed as CAP-023)
- Report: `.workflow/specs/00025-runnable-targets-at-setup/report.md`
- Tasks: 9 done, 0 split out (T5-T9 from two 5.6 change requests)
- Evidence available: report.md, verification-plan.md, tasks.md, design-log.md (triage pass 1, the 5.4 discovered-work entries), proposals.md, artifacts/ (T1-T4, phase-1-known-bad, gate-3.9-w1, gate-3.9-r1, review/pass-1, sign-off-5.4 including pr-quality.md), git `cacc148..HEAD`
- Evidence missing: session logs (process lessons come from design-log.md and the orchestrator's record); no work-backlog list or deferred file for this spec yet (written at 5.9)

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | first log entry 2026-11-29 (origin); commits 2026-12-01T07:44 to 15:08 (-05:00), 7 h 24 min |
| Waits | 4 answers recorded (all in the 2026-11-29 combined questioning round); minutes: not recorded |
| Agent launches | implementation 9 (Phase 1: 2 rounds; T1-T4 rounds and rework), mini-review 7, integration 0, review lenses 3; discovery: not recorded |
| Harness runs | 8 test records run (7 pass, 1 fail: T4's run killed by SIGTERM when its agent stalled), the rest reused; each dir keeps only its newest run, so a floor |
| Findings by class | triage: 0 high, 1 medium, 1 low, 0 false, 0 unproven, 1 settled gap; routes: 2 patch (1 rework, 1 direct), 0 decision needed, 0 discovered work, 0 proposal, 1 none; mini-review fails 3 (T1 R1, T3 R1, T4 R4, all patched directly); pr-quality at 5.4: 18 findings (7 to fold in, 1 keep, 6 drop or covered, 4 keep-for-later items grouped as drop) |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-NEW-target-preflight: 1.1 launches the preflight, which checks prerequisites, inputs, services and output format and records a baseline | yes | report.md Capabilities; JRN-001, JRN-004 |
| CAP-NEW-target-preflight: a row that needs what the feature supplies is marked `depends` and checked after its task merges | yes | After the 5.6 fold-in: Depends on is written with the row at 1.1 (D4); 1.2 and 3.16 rerun the preflight; JRN-006 |
| CAP-NEW-target-preflight: the lens and preflight start services themselves | yes | review-targets.md:43-47; JRN-004 |
| Constraint: the 4.3 final measurement stays independent | yes | review-targets.md Preflight writes only targets-preflight/; lint/target-preflight-docs (1.1 and 3.16 never let review reuse the preflight result) |
| Constraint: a preflight never blocks the spec | yes | verification-setup.md:61-63; lint/target-preflight-docs |
| Success signal: every target command ran once before feature code, with a baseline or a named dependency | yes | JRN-001, JRN-006; Baseline shown in the report (D5, JRN-007) |
| JRN-001 to JRN-010 | yes | report.md Journeys; gate-3.9-w3 (5248 passed) |
| Targets: script lint, test lint, doc lints, load budget | yes | report.md Targets vs measured (all PASS; resume 54,884 of 55,000 B) |

Built but not asked for: None.

## Behavior verification

Exercised by the harness only: the launch header (resolve-launch.sh), the result checker (check-review-findings.sh) and the presence of the step and agent text (doc lints). No live review-targets preflight was run: whether an agent follows the Preflight section is unverified, and the Depends on defect shows the doc lints prove phrases, not the order steps run in.

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| Depends on never filled before the preflight reads it | pr-quality doc conformance, first sign-off | fixed (folded in at 5.6: T5) | - |
| Preflight doc gaps and docs this change left incomplete | pr-quality, first sign-off | fixed (folded in at 5.6: T5-T8) | - |
| In a preflight, a `services_up` failure had two routes | pr-quality complexity, second sign-off | fixed (folded in at 5.6: T9) | - |
| A blocked rerun that names some rows overwrites the copied rows (review-targets.md:238) | pr-quality complexity, third sign-off | fix now (recommended fold in at 5.5) | - |
| services_up start logic in three places | pr-quality duplicate, complexity, seam | kept (recommended) | backlog line written at 5.9 |
| Live preflight not exercised | review-end-state not_verifiable | accept: settled by the first real 1.1 preflight on a later spec | - |

## Previous-retrospective follow-through

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| 00028 L1: Phase 0 greps `.agents/` for the phrase stating the behaviour a change alters and lists every hit in codebase-map.md | no evidence found | no step file in `.agents/skills/feature-workflow/modules/` holds the rule; this spec's codebase map missed the `serve` and `services_up` descriptions in project-setup that pr-quality flagged as drift |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| All four implementation briefs said "do not change the test"; every implementer read it as "add no tests", so each failed gate 3.4 and needed one more round. The implementation-waves brief rules should say the Phase 1 cases stay unchanged and the task adds its own negative and edge cases beside them. | skill change | proposed L1 |
| A capability whose path crosses steps (one step writes a field another reads) passed doc lints and all three lenses with the writer missing; only pr-quality's doc conformance traced it. | review lesson | proposed L2 |
| After a rework with no verified high patch, review triage ends Phase 4 without writing an `Outcome: ... to sign-off` line, so pr-quality Step 0 found `rework 1 of 5` and re-ran the duplicate, seam, doc and covered project checks the review had settled. | skill change | proposed L3 |

## Pitfalls

| Failure observed | Where | Prevented by | pitfalls.md entry |
| --- | --- | --- | --- |
| T3 and T4 each changed their row in tests/README.md, which neither predicted; T4's 3.16 merge conflicted | task breakdown 2.1 | nothing yet | proposals.md P3 (asked with the proposals) |

## Feature notes

None.

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| implementation | claude | T4's agent ran its final toolchain in the background and stalled (stream watchdog, 600 s); the run was killed and left a fail record. Briefs since say to run everything in the foreground. | none (proposed L4) |

## Action items

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| Pending the 5.5 answers. | - | - |

## Acceptance verdict

Machine verdict: `accepted-with-open-items`. After the 5.6 fold-in every spec item, journey and target is met and every task is done (gate-3.9-w2: 5245 passed). One finding is open: a blocked preflight rerun overwrites copied rows (review-targets.md:238; recommended fold in).

## Open questions

None.
