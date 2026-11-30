---
spec: .workflow/specs/00020-backlog-after-sign-off
date: 2026-11-30
verdict: accepted-with-open-items
---

# Retrospective: Record leftovers found after sign-off in the work backlog

## Summary

- Spec: `.workflow/specs/00020-backlog-after-sign-off/spec.md` (capabilities: CAP-NEW-late-backlog-writes)
- Report: `.workflow/specs/00020-backlog-after-sign-off/report.md`
- Tasks: 7 done (T1-T4 first build, T5-T7 the 5.6 change request), 0 split out
- Evidence available: spec.md, verification-plan.md, report.md, tasks.md, design-log.md (two review cycles, two 5.4 pr-quality entries, the 5.5 rulings, the 5.6 change request, round 3, "Main moved since handoff"), proposals.md, artifacts/ (phase-1 rounds 1-2, T1-T7, gates w1-w3, r1, r2, review-cycle-1/pass-1, review/pass-1, sign-off-5.4 with pr-quality.md and pr-quality-r1.md), git `31f2f0b^..HEAD`, previous retrospective 00022
- Evidence missing: session logs (not read); browser evidence (no browser suite)

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | first build 2026-11-22 to the first 5.5 on 2026-11-23; change request 2026-11-29 to 2026-11-30 (resumed from a handoff after six idle days) |
| Waits | first cycle 11 answers; change request 3 asks (round 3, breakdown quiz, this 5.5); minutes: not recorded |
| Agent launches | first cycle: implementation 6, mini-review 5, review lenses 3, pr-quality 7. Change request: fact-lookup 1, module-audit 1, implementation 6 (Phase 1, T5-T7, T5 and T7 rework), mini-review 5 plus 2 resumes for invalid result files, review lenses 3, pr-quality 7 |
| Harness runs | change request: full run at resume (one load-sensitive suite failed, passed alone), 3.9 wave 3 4980/0, 3.9 after rework 4981/0, 5.4 after merging main (see report.md) |
| Findings by class | cycle 1 triage: 1 medium, 1 low (rework 1). Cycle 2 triage: 1 medium (F3, RL-008 repeated), 2 low (F4, F5), all patched in rework 2. pr-quality 5.4: first sign-off 13 waiting items (8 folded in); second sign-off 5 fold in, 2 keep, 1 drop group |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-NEW-late-backlog-writes success (1) pr-quality `--out` and `Recommended:` | yes | T4; "00020 JRN-006" in `lint/pr-quality-docs` |
| success (2) 5.4 findings become `to ask` items, 5.9 keeps them | partly | 5.4 to 5.5 ran twice (design-log 5.4 entries); 5.9 has not run yet for this spec (review-end-state not_verifiable) |
| success (3) done-spec append allowed, everything else denied | yes | T1, T5; JRN-001 to JRN-003 |
| success (4) existing verdicts unchanged | yes | JRN-004 |
| success (5) `tests/run-all.sh` passes | yes | report.md Tests and CI |
| Constraints (sub-agents denied, Done folder untouched, ruling first, pr-quality self-contained, no yq in branch, seven places agree, `check-write.sh` under 300 code lines) | yes | review-end-state 0 findings both cycles; review-targets 294 code lines |
| D13 change request items 1-8 | yes | T5-T7; JRN-007 to JRN-009; review-end-state cycle 2 |
| Success signal | partly | text and fixtures prove it; no live session added a late line |
| Targets: both load budgets, `check-write.sh` size | yes | 54991 of 55000; 41390 of 45000; 294 of 300 |

Built but not asked for: `codex_patch_apply` hunk applier (first cycle); T6 also closed the same fail-open on the Codex spec.md Update path with a negative check (design-log 3.4 T6 note).

## Behavior verification

The guard and both hooks were exercised end to end through fixtures (`check-write.sh` calls, Edit and apply_patch payloads, `commit-workflow-data.sh` on a Done folder spec dir). No live Claude Code or Codex session wrote a backlog line.

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| F1, F2 (cycle 1) | review-cycle-1 pass 1 | accept: fixed in rework 1 | - |
| F3, F4, F5 (cycle 2: RL-008 repeated, PROVENANCE, suite shellcheck) | review pass 1 (change request cycle) | accept: fixed in rework 2 | - |
| Codex spec.md Add and Update failed open when the content could not be built | `artifacts/phase-1-known-bad/record.md` (re-entry); T6 | accept: fixed in T6 | - |
| First sign-off pr-quality items | `artifacts/sign-off-5.4/pr-quality-r1.md` | as ruled at the first 5.5 (8 folded in through 5.6, 4 kept, 1 group dropped) | design-log Sign-off entry |
| Second sign-off pr-quality items | `artifacts/sign-off-5.4/pr-quality.md` | as ruled at this 5.5 | design-log 5.4 entry (change request cycle) |
| Reused harness record after rework (cycle 1) | `artifacts/gate-3.9-r1/toolchain.json` | accept: the change request ran 3.9 without `--reuse`; spec 00022, merged into this branch, now refuses reuse across a different selection or tree | design-log "Main moved since handoff" |
| Live hook behaviour, post-merge commits in target projects | review gaps | accept: fail closed | - |

## Previous-retrospective follow-through

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| 00022 action items | not read in detail | 00022 finished while this spec was paused; its reuse fix landed (`.workflow/specs/done/00022-honest-test-results/spec.md:23`) |
| This spec's first-draft L2 (make `--reuse` refuse a changed tree) | yes, elsewhere | spec 00022 CAP-018 success line; merged into this branch at 5.4 |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| L1: I merged T2's rework (cycle 1) in the same batch of calls as its mini-review file check; the check failed, so the merge went in before its gate passed. A merge must be sent only after the gate's result is read. Not repeated in cycle 2. | checklist line (judgement) | proposed L1: action item, a line in `implementation-gates.md` 3.16: never batch a merge with the check that gates it |
| L2: each 5.4 pr-quality run returned wording-only defects in this spec's own changed lines (8 the first time, 4 of 5 the second), and each fold-in costs a full change-request cycle (questioning loop, Phase 1, breakdown, wave, review). 5.4 could patch wording-only own-change findings directly, as review-triage 6.3 "Patch it yourself first" does, and send only behaviour changes back to 5.5. | checklist line (judgement) | proposed L2: action item, a 5.4 rule in `sign-off.md` |
| L3: the JRN-009 phrase checks I briefed for 5.8 required the commit command in 5.8 as well as in 00.26, so the lint enforced the duplicate RL-008 forbids, and review found it (F3). A doc check should test for the pointer, not copy the rule text into a second file. | checklist line (judgement) | proposed L3: review lesson update, add this shape to RL-008's symptom in `.workflow/review-lessons.md` |

## Pitfalls

| Failure observed | Where | Prevented by | pitfalls.md entry |
| --- | --- | --- | --- |
| L4: under bash 3.2, a fail-closed EXIT trap that prints its deny to stdout runs while a `cmd >"$file"` redirect is still open, so the deny goes into the file and the hook exits 0 with empty stdout, which counts as allow | `.agents/hooks/codex-write-guard.sh` spec.md Add and Update (before T6); JRN-008 | the helper checks its own errors and calls `deny_json` outside any redirect (T6) | proposed L4 |

## Feature notes

- L5: a spec resumed from a handoff after main moved needs main merged before 5.4, because main's step-file changes (here 00022's 5.4 report rules) change what sign-off writes; the dry merge (`git merge-tree`) found two append-only conflicts (proposed L5: design-log.md, Retrospective notes section)

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| profile-mini-review | claude | L6: wrote a result file that failed its check four times in this spec (missing `location`: T1, T2 rework, T6; unquoted `: ` breaking the YAML: T7 rework); each time one resume fixed it. Two reviews marked every item not applicable (T2 rework, T7) | none (proposed L6) |

## Action items

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| (filled at finish from the approved lessons) | | |

## Acceptance verdict

Machine verdict: `accepted-with-open-items`. Every spec item is met except the parts only a later 5.9 or a live session can show, and all seven tasks are `done`; open items are the second sign-off's pr-quality findings waiting for a ruling and the fixture-only hook coverage.

## Open questions

(filled at finish)
