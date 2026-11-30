---
spec: .workflow/specs/done/00018-ignore-e2e-output
date: 2026-11-30
verdict: accepted-with-open-items
---

# Retrospective: Keep e2e test output out of git

## Summary

- Spec: `.workflow/specs/done/00018-ignore-e2e-output/spec.md` (capabilities: CAP-019)
- Report: `.workflow/specs/done/00018-ignore-e2e-output/report.md`
- Tasks: 5 done, 0 split out
- Evidence available:
  - `spec.md`, `verification-plan.md`, `report.md`, `tasks.md`, `design-log.md` (one triage pass), `proposals.md`
  - `artifacts/` for T1-T5, phase 1, the 3.9 gates, review pass 1 and sign-off 5.4
  - the shelf files `tracked-evidence-cleanup.md` and `evidence-rerun-leftovers.md`
  - git from `7b39f4e` (baseline) to `9c049a4`
- Evidence missing:
  - Session logs were not read, so process lessons come from `design-log.md` and the artifacts.
  - No backlog list exists for this spec.
  - No browser-suite evidence exists, because this repo has no browser suite.

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | First log entry 2026-11-17. Spec branch commits from 2026-11-30T10:34:45 to 12:56:39 (-05:00), a span of 2 h 22 min. Discovery stopped from 2026-11-17 to 2026-11-30 waiting on round 1. |
| Waits | 5 answers recorded; minutes not recorded |
| Agent launches | implementation 6 (5 tasks + phase 1), mini-review 5, integration 0, review lenses 3; discovery not recorded (retrieval and module audit leave no file) |
| Harness runs | 9 recorded with `test` run (6 pass, 3 fail); a floor, as each evidence dir keeps its newest run |
| Findings by class | triage: 0 high, 0 medium, 3 low, 1 false, 0 unproven, plus 1 low dismissed; routes: 3 patch, 0 decision needed, 0 discovered work, 0 proposal, 2 none; mini-review fails 1 (T3, wording, patched) |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-019: commits never carry run output or evidence, and the evidence stays on disk | yes | report.md Capabilities; `artifacts/sign-off-5.4/toolchain.txt` (4976/0) |
| Constraint: the hook exits 0, and its ignore file is written before any evidence | yes | JRN-003 in `hooks/evidence-capture`; `evidence-capture.sh:218` follows `mkdir` |
| Constraint: the ignore file names only the hook's outputs | yes | JRN-002 checks for no `*` and the exact set |
| Constraint: this repo's block equals `GI_ENTRIES` | yes | JRN-005 in `scripts/install-payload` |
| Success signal: a sign-off PR with no screenshot, trace, video, log or report | partly | proven on a fixture report only; no real Playwright run (report.md Known gaps) |
| JRN-001 to JRN-006 | yes | report.md Journeys |
| Targets: script, harness and agent-docs lint | yes | report.md Targets vs measured |
| Targets: hook time, hook errors, line coverage | not measured | report.md Targets vs measured |

Built but not asked for: a fix to `tests/hooks/evidence-capture.sh`, which wrote to `.git/info/exclude` through a relative path (phase 1 build).

## Behavior verification

The hook ran end to end in fixture git repos against a Playwright-shaped report with attachments. `git status`, `git check-ignore` and a real `commit-workflow-data.sh` commit showed the evidence ignored and the toolchain records tracked. No real Playwright run in a target project was exercised.

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| No real Playwright run proves the success signal | review-end-state not_verifiable; report.md Known gaps | accept: this repo has no browser suite; the first target-project spec that runs one settles it | `.workflow/deferred/browser-suite.md` |
| Codex firing the hook live was not checked | review-end-state not_verifiable | accept: needs a live Codex run | - |
| PQ1: lint helpers repeated across suites | `artifacts/sign-off-5.4/pr-quality.md` | accept: low; a shared helper is a separate cleanup | - |
| PQ2: the hook's output list in three places | `evidence-capture.sh:218`, `:221`, `:28-29` | accept: low; the 00026 gotcha names the list | - |
| Evidence committed by earlier specs stays tracked | module audit | kept | `.workflow/deferred/tracked-evidence-cleanup.md` |
| An interrupted run's leftovers are not cleared | module audit | kept | `.workflow/deferred/evidence-rerun-leftovers.md` |

## Previous-retrospective follow-through

From `00019-deep-dive-discussion.md`:

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| L1: `commit-workflow-data.sh` leaves out or warns about another spec's uncommitted glossary hunks | no | It recurred here. This spec's two glossary entries, written on 2026-11-17, were committed in `55d8ecf` "Spec 00019-deep-dive-discussion" (`git log -S'Browser-suite run output' -- .workflow/GLOSSARY.md`). `commit-workflow-data.sh:6` still stages everything outside other spec folders. |
| L2: `questioning-loop.md` 0.3.19 does not add the summary question while a module audit is out | no evidence found | No such line in `questioning-loop.md` |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| Reviewers left `location` off not-applicable mini-review items twice (T3, T2), so each review cost a resume. | rule (agent instructions) | proposals.md P2 |
| L1: Several tasks shared one Phase 1 suite (`lint/browser-suite-evidence-docs` covered T3, T4 and T5). Each task's scoped audit then failed on the passages the other tasks own, and needed an Assumed ruling. Task breakdown should give each task the Phase 1 checks it alone turns green, or one suite per task. | checklist line (judgement) | action item (L1, approved at 5.5) |

## Pitfalls

| Failure observed | Where | Prevented by | pitfalls.md entry |
| --- | --- | --- | --- |
| L2: T1, T2 and T3 implementation agents backgrounded their own toolchain runs, then stalled ("no progress for 600s"). T1 and T2 left uncommitted work and no result file until resumed. | Phase 3 implementation launches (3.3) | nothing yet | added |
| L3: Under parallel load from other specs' harness runs, three suites failed once on time-bound checks (`hooks/audit-sync-resume`, `scripts/spec-worktree`, `scripts/install-upgrade` "ends within 20 s"), and each passed when rerun alone. That cost a second full 3.9 run. | 3.6, 3.9 and 4.x toolchain runs | nothing yet | already present (00022 entry "Track a suite that fails only under load the first time it fails a full run") |

## Feature notes

- L4: The ignore file lists itself (`.gitignore`) so a direct run's folder adds nothing to git; spec 00026 must add its new hook outputs to the same `printf` (design-log.md, 2026-11-30 Retrospective notes section).

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| implementation | claude | L5: 3 of 5 wave-1 agents stalled waiting on background test runs on a loaded machine (T1, T2, T3), while the 1-file doc tasks T4 and T5 finished cleanly. | none (recorded in `.workflow/model-map.yaml` implementation observations) |

## Action items

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| L1: add a line to `task-breakdown.md` 2.5 step 5: when several tasks' Phase 1 checks live in one suite, split the suite per task (or name each task's checks), so a task's scoped audit never fails on another task's passages | scaffold maintainer | yes |
| Carried from 00019 L1: have `commit-workflow-data.sh` leave out, or warn about, another in-flight spec's uncommitted glossary hunks (it recurred here) | scaffold maintainer | yes |
| PQ2: define the evidence-capture hook's output names once and build both the `.gitignore` write and the re-run cleanup from it, before spec 00026 adds outputs | scaffold maintainer (spec 00026) | yes |

## Acceptance verdict

`accepted-with-open-items`. Every capability, constraint and journey is met. Every task is `done`. The full harness passes 4976/0 at the sign-off HEAD. Still open, and accepted or shelved:
- the success signal is proven on a fixture only;
- Codex live firing is unchecked;
- PQ1 and PQ2 are open;
- two items are deferred.

## Open questions

- Does a real Playwright run in a target project leave the sign-off PR diff free of evidence? Only a target-project spec that runs its browser suite after reinstalling can answer it.

Stakeholder decision at 5.5: approved the work ("Approve both (Recommended)"); matches the machine verdict.
