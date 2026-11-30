---
spec: .workflow/specs/done/00020-backlog-after-sign-off
date: 2026-11-30
verdict: accepted-with-open-items
---

# Retrospective: Record leftovers found after sign-off in the work backlog

## Summary

- Spec: `.workflow/specs/done/00020-backlog-after-sign-off/spec.md` (capabilities: CAP-019)
- Report: `.workflow/specs/done/00020-backlog-after-sign-off/report.md`
- Tasks: 10 done (T1-T4 first build, T5-T7 the first 5.6 change request, T8-T10 the second), 0 split out
- Evidence available: spec.md, verification-plan.md, report.md, tasks.md, design-log.md (three review cycles, three 5.4 pr-quality entries, three 5.5 sign-off entries, two 5.6 change requests, rounds 3 and 4, two "Main moved" entries), proposals.md, artifacts/ (phase-1 rounds 1-2, T1-T10, gates w1-w4, r1, r2, review-cycle-1, review-cycle-2, review/pass-1, sign-off-5.4 with pr-quality.md, pr-quality-r1.md, pr-quality-r2.md), git `31f2f0b^..HEAD`, previous retrospective 00022
- Evidence missing: session logs (not read); browser evidence (no browser suite)

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | first build 2026-11-22 to the first 5.5 on 2026-11-23; first change request 2026-11-29 to 2026-11-30; second change request 2026-11-30 (one session, resumed from a handoff) |
| Waits | first cycle 11 answers; first change request 3 asks; second change request 3 asks (round 4 summary, breakdown quiz, the third 5.5); minutes: not recorded |
| Agent launches | first cycle: implementation 6, mini-review 5, review lenses 3, pr-quality 7. First change request: fact-lookup 1, module-audit 1, implementation 6, mini-review 5 plus 2 resumes, review lenses 3, pr-quality 7. Second change request: implementation 3 plus 1 resume (T10 stalled), mini-review 3 plus 2 resumes for invalid result files, review lenses 3, pr-quality 3 (four checks skipped by Step 0) |
| Harness runs | second change request: full run at resume (8 load flakes in 4 suites; all passed alone, 228/0), 3.9 wave 4 5065/0, two wording-p1 runs with load flakes (passed alone), 5.4 after merging main 5009/0 (85 suites) |
| Findings by class | cycle 1: 1 medium, 1 low (rework 1). Cycle 2: 1 medium, 2 low (rework 2). Cycle 3: 1 low (F6, patched directly). pr-quality 5.4: first sign-off 13 waiting items (8 folded in); second 5 fold in, 2 keep, 1 drop group; third 1 drop |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-019 success (1) pr-quality `--out` and `Recommended:` | yes | T4; "00020 JRN-006" in `lint/pr-quality-docs` |
| success (2) 5.4 findings become `to ask` items, 5.9 keeps them | yes | 5.4 to 5.5 ran three times (design-log 5.4 entries); 5.9 wrote B1-B6 to `.workflow/specs/work-backlog/00020-backlog-after-sign-off.md` from the 5.5 keep rulings |
| success (3) done-spec append allowed, everything else denied | yes | T1, T5, T8; JRN-001 to JRN-003 |
| success (4) existing verdicts unchanged | yes | JRN-004 |
| success (5) `tests/run-all.sh` passes | yes | report.md Tests and CI (5009/0) |
| Constraints (sub-agents denied, Done folder untouched, ruling first, pr-quality self-contained, no yq in branch, seven places agree, `check-write.sh` under 300 code lines) | yes | review-end-state 0 findings in all three cycles; review-targets 293 code lines |
| D13 change request items 1-8 | yes | T5-T7; JRN-007 to JRN-009 |
| D15 change request items 1-5 | yes | T8-T10; review pass 1 of cycle 3, 0 findings from all lenses |
| Success signal | partly | text, fixtures and this spec's own 5.9 prove it; no live session added a late line to a done spec's list |
| Targets: both load budgets, `check-write.sh` size | yes | 54983 of 55000; 41390 of 45000; 293 of 300 |

Built but not asked for: `codex_patch_apply` hunk applier (first cycle); T6 also closed the same fail-open on the Codex spec.md Update path with a negative check (design-log 3.4 T6 note).

## Behavior verification

The guard and both hooks were exercised end to end through fixtures (`check-write.sh` calls, Edit and apply_patch payloads, `commit-workflow-data.sh` on a Done folder spec dir). F6 was settled with one `check-write.sh` probe in a scratch repo. This spec's own 5.9 wrote its backlog list through the live Claude write guard. No live session appended a late line to a done spec's list.

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| F1, F2 (cycle 1) | review-cycle-1 pass 1 | accept: fixed in rework 1 | - |
| F3, F4, F5 (cycle 2: RL-008 repeated, PROVENANCE, suite shellcheck) | review-cycle-2 pass 1 | accept: fixed in rework 2 | - |
| F6 (cycle 3: 00.26's done spec variant, read literally, made a first list the rule denies) | review pass 1 (second change request cycle); scratch-repo probe | accept: patched directly (`d9f6bb2`) | - |
| Codex spec.md Add and Update failed open when the content could not be built | `artifacts/phase-1-known-bad/record.md` (re-entry); T6 | accept: fixed in T6 | - |
| First and second sign-off pr-quality items | `artifacts/sign-off-5.4/pr-quality-r1.md`, `pr-quality-r2.md` | 13 folded in; 6 kept; 2 groups dropped | kept: `.workflow/specs/work-backlog/00020-backlog-after-sign-off.md` B1-B6 |
| Third sign-off pr-quality item (`done-backlog-helper-usage`) | `artifacts/sign-off-5.4/pr-quality.md` | accept: dropped at the third 5.5 | - |
| Reused harness record after rework (cycle 1) | `artifacts/gate-3.9-r1/toolchain.json` | accept: spec 00022, merged into this branch, refuses reuse across a different selection or tree | design-log "Main moved since handoff" |
| Live hook behaviour, post-merge commits in target projects | review gaps | accept: fail closed | - |

## Previous-retrospective follow-through

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| 00022 action items | not read in detail | 00022 finished while this spec was paused; its reuse fix landed (`.workflow/specs/done/00022-honest-test-results/spec.md:23`) |
| This spec's first-draft L2 (make `--reuse` refuse a changed tree) | yes, elsewhere | spec 00022 CAP-018 success line; merged into this branch |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| L1: I merged T2's rework (cycle 1) in the same batch of calls as its mini-review file check; the check failed, so the merge went in before its gate passed. A merge must be sent only after the gate's result is read. Not repeated in cycles 2 and 3. | checklist line (judgement) | action item 1 |
| L2: each 5.4 pr-quality run returned small defects in this spec's own changed lines (8 the first time, 5 the second: four wording, one argument refactor), and each fold-in cost a full change-request cycle (questioning loop, breakdown, wave, review, a new 5.4). 5.4 could patch wording-only own-change findings directly, as review-triage 6.3 "Patch it yourself first" does, and send only behaviour changes back to 5.5. | checklist line (judgement) | action item 2 |
| L3: the JRN-009 phrase checks I briefed for 5.8 required the commit command in 5.8 as well as in 00.26, so the lint enforced the duplicate RL-008 forbids, and review found it (F3). A doc check should test for the pointer, not copy the rule text into a second file. | review lesson | `.workflow/review-lessons.md RL-008` (symptom extended) |

## Pitfalls

| Failure observed | Where | Prevented by | pitfalls.md entry |
| --- | --- | --- | --- |
| L4: under bash 3.2, a fail-closed EXIT trap that prints its deny to stdout runs while a `cmd >"$file"` redirect is still open, so the deny goes into the file and the hook exits 0 with empty stdout, which counts as allow | `.agents/hooks/codex-write-guard.sh` spec.md Add and Update (before T6); JRN-008 | the helper checks its own errors and calls `deny_json` outside any redirect (T6) | "Call a fail-closed deny outside any `>file` redirect" |
| L7: on a loaded machine (load average about 15), the parallel harness fails single timing-sensitive checks (`scripts/install-upgrade` JRN-012 `got=124`, session-start hook checks in `hooks/audit-sync-resume` and `lint/workflow-load-size`); each passed when its suite ran alone | design-log 2026-11-30 resume, 3.5 T10 and 4.8 wording-p1 entries | re-run the failing suite alone before acting on it | already present: "Track a suite that fails only under load the first time it fails a full run" (backlog `00022-honest-test-results` B1) |

## Feature notes

- L5: check main with a dry merge at every 5.4, not only at a resume (recorded in design-log.md, Retrospective notes, 2026-11-30)

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| profile-mini-review | claude | L6: six result files failed their check (missing `location`: T1, T2 rework, T6, T9; unquoted `: `: T7 rework, T8); one resume fixed each; the T10 brief named both rules and passed first time. Recorded in `.workflow/model-map.yaml` | none |
| implementation | claude | L8: T10 ran its toolchain in the background and stalled until the 600 s watchdog; resumed with "run in the foreground", it finished. Recorded in `.workflow/model-map.yaml` | none |

## Action items

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| 1. Add a line to `.agents/skills/feature-workflow/modules/implementation-gates.md` 3.16 (or the wave loop's 3.16): never send a merge in the same batch as the check that gates it (L1) | scaffold maintainer | yes |
| 2. Add a 5.4 rule to `.agents/skills/feature-workflow/modules/sign-off.md`: patch wording-only pr-quality findings on this spec's own changed lines directly, as review-triage 6.3 does, and send only behaviour changes to the 5.5 list (L2) | scaffold maintainer | yes |

## Acceptance verdict

Machine verdict: `accepted-with-open-items`. Stakeholder decision: approved at the third 5.5 ("Approve both (Recommended)"). Every spec item is met except the live-session part of the success signal; all ten tasks are `done`. Open items: six kept backlog lines (B1-B6) and fixture-only hook coverage.

## Open questions

None.
