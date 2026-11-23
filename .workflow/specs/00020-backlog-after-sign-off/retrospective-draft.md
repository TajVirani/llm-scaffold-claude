---
spec: .workflow/specs/00020-backlog-after-sign-off
date: 2026-11-23
verdict: accepted-with-open-items
---

# Retrospective: Record leftovers found after sign-off in the work backlog

## Summary

- Spec: `.workflow/specs/00020-backlog-after-sign-off/spec.md` (capabilities: CAP-NEW-late-backlog-writes)
- Report: `.workflow/specs/00020-backlog-after-sign-off/report.md`
- Tasks: 4 done, 0 split out
- Evidence available: spec.md, verification-plan.md, report.md, tasks.md, design-log.md (triage pass 1, rework close, 5.4 pr-quality entries), proposals.md, artifacts/ (phase-1, T1-T4, gates, review pass 1, sign-off-5.4 incl. pr-quality.md), git `31f2f0b^..3685836` (25 commits), previous retrospective 00019
- Evidence missing: session logs (not read); browser evidence (no browser suite)

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | first log entry 2026-11-22; first commit 2026-11-22T14:06:57-05:00, last 2026-11-22T15:26:21-05:00 before sign-off; span 1 h 19 min (Phase 0 before the first commit: not recorded) |
| Waits | 11 answers recorded plus 0 deep dive exchanges; minutes: not recorded |
| Agent launches | implementation 6 (Phase 1, T1-T4, T2 rework), mini-review 5, integration 0, review lenses 3, pr-quality 7; discovery: not recorded (retrieval, module-audit) |
| Harness runs | 5 run (5 pass, 0 fail) plus one full run by hand after rework; several records reused |
| Findings by class | triage: 0 high, 1 medium, 1 low; routes: 2 patch (rework 1); mini-review fails 2 (T1, T3, both patched at 3.8); pr-quality 5.4: 13 waiting items (8 fold in, 4 keep, 1 drop group) plus 1 duplicate of `00014` B2 |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-NEW-late-backlog-writes success (1) pr-quality `--out` and `Recommended:` | yes | T4; "00020 JRN-006" in `lint/pr-quality-docs` |
| success (2) 5.4 findings become `to ask` items, 5.9 keeps them | yes | T2; JRN-006; this sign-off is the first run of it (design-log 5.4 entry) |
| success (3) done-spec append allowed, everything else denied | yes | T1; JRN-001 to JRN-003 |
| success (4) existing verdicts unchanged | yes | JRN-004 |
| success (5) `tests/run-all.sh` passes | yes | 4961 passed, 0 failed (report.md E1) |
| Constraints (sub-agents denied, Done folder untouched, ruling first, pr-quality self-contained, no yq in branch, seven places agree) | yes | review-end-state 0 findings; pr-quality seam check |
| Success signal | partly | text and fixtures prove it; no live session added a late line |
| Targets: both load budgets | yes | 54991 of 55000; 41390 of 45000 |

Built but not asked for: `codex_patch_apply` hunk applier in `_codex-patch.sh` (needed for the Codex hook; outside T3's predicted files); `tests/README.md` row updates.

## Behavior verification

The guard and both hooks were exercised end to end through fixtures (`check-write.sh` calls, Edit and apply_patch payloads). No live Claude Code or Codex session wrote a backlog line.

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| F1, F2 (comment; 00.26 done-spec dead end) | review pass 1 | accept: fixed in rework 1 | - |
| 13 pr-quality items at 5.4 | `artifacts/sign-off-5.4/pr-quality.md` | as ruled at 5.5 | design-log Sign-off entry |
| The 3.9 gate and the 5.4 record reused the wave-2 harness run after rework changed tracked files | `artifacts/gate-3.9-r1/toolchain.json` `reused_from: gate-3.9-w2` | fix now (action item L2) | - |
| Live hook behaviour, CRLF lists, post-merge commits in target projects | review gaps | accept: fail closed | - |

## Previous-retrospective follow-through

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| 00019 L1: `commit-workflow-data.sh` leaves out another draft spec's glossary lines | no evidence found | no change to `commit-workflow-data.sh` in this branch or on main since |
| 00019 L2: no Last round summary while a module audit is out | partly | not in `questioning-loop.md`, but followed here: round 1 carried no summary, the audit's gaps were folded in before round 2's summary, which held (design-log rounds 1-2) |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| L1: I merged T2's rework in the same batch of calls as its mini-review file check; the check failed (missing `location`), so the merge went in before its gate passed. A merge must be sent only after the gate's result is read. | checklist line (judgement) | proposed L1: action item, a line in `implementation-gates.md` 3.16 or the orchestrator's habits: never batch a merge with the check that gates it |
| L2: `run-toolchain.sh --reuse` copied the wave-2 harness record at the post-rework 3.9 gate and again at 5.4, although the rework changed `discovered-work.md` and `tests/lint/pr-quality-docs.sh`; a stale pass was reported until the whole harness was run by hand. | tool rule (mechanical) | proposed L2: action item, find why the tree hash matched and make `--reuse` refuse a record whose tree differs |

## Pitfalls

| Failure observed | Where | Prevented by | pitfalls.md entry |
| --- | --- | --- | --- |
| L3: a 3.9 gate reported pass from a reused record although the merged tree had changed | `run-toolchain.sh --reuse`, gate-3.9-r1 and sign-off-5.4 | nothing yet (action item L2) | proposed L3 |

## Feature notes

- L4: this spec was the first to run the new 5.4 routing; pr-quality returned 13 waiting items for one ruling question, eight of them small fix-recommended doc edits, so the 5.5 list can grow long (proposed L4: design-log.md, Retrospective notes section)

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| profile-mini-review | claude | L5: wrote a result file that failed its shape check twice in this spec (missing `location` on items, T1 and T2 rework); each time a resume fixed it; the T2 rework file marked all seven items not applicable | none (proposed L5) |

## Action items

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| (filled at finish from the approved lessons) | | |

## Acceptance verdict

Machine verdict: `accepted-with-open-items`. Every spec item is met and all four tasks are `done`; open items are the 5.4 pr-quality findings waiting for a ruling, the fixture-only hook coverage and the reuse defect.

## Open questions

(filled at finish)
