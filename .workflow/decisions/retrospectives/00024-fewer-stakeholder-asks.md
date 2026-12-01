---
spec: .workflow/specs/done/00024-fewer-stakeholder-asks
date: 2026-11-30
verdict: accepted-with-open-items
---

# Retrospective: Fewer stakeholder asks

## Summary

- Spec: `.workflow/specs/done/00024-fewer-stakeholder-asks/spec.md` (capability CAP-022, from P1, applied at 5.3)
- Report: `.workflow/specs/done/00024-fewer-stakeholder-asks/report.md` (head `5aa7671`)
- Tasks: 5 done (T1 to T5), 0 split out (`tasks.md`)
- History: Phase 0 ran on 2026-11-29 together with the five other specs of initiative 001, and one combined "yes to all" reply answered the questioning round. On 2026-11-30 came the Phase 1 harness, one wave of five parallel tasks, one review pass with rework 1 (T1: F1, F2; T2: F3; T3 and T4: F4), F5 patched directly (`c0ad447`) and F6 sent to proposal P2. P3 was added before the 5.5 ask for the same wording in `.workflow/rules.md:114`. The 5.5 ask approved the work, the PR description, P1 to P3 and every retrospective lesson as drafted, with no concerns, and gave two rulings (design-log.md, 2026-11-30 Sign-off entry). P1 to P3 were then applied at 5.3: the CAP-022 row in `.workflow/capabilities.md`, the two Size budget lines in `.workflow/GLOSSARY.md` and `.workflow/rules.md:114`. The harness was rerun after the `rules.md` edit (`artifacts/sign-off-5.3/`). 5.9 wrote backlog B1 for the lineage wording and started 00023 B1 as `.workflow/specs/done/00028-done-task-exclusion`.
- Evidence available: spec.md, verification-plan.md, report.md, tasks.md, design-log.md (Origin, Deeper prompt, seven Assumed entries, Questioning round 1, Impact classification, Exit gate, Breakdown quiz, Triage review pass 1, Sign-off: stakeholder approval (5.5)), proposals.md (P1, P2, P3, all `approved`), `.workflow/capabilities.md` (CAP-022 row), `.workflow/GLOSSARY.md` § Size budget and `.workflow/rules.md` § Size budget (as edited at 5.3), work backlog `.workflow/specs/work-backlog/00024-fewer-stakeholder-asks.md` (B1), `.workflow/specs/work-backlog/00023-test-purpose-and-surface.md` (B1 marked `promoted`), `.workflow/specs/done/00028-done-task-exclusion/` (spec.md at `status: draft`, design-log.md), data-model.md, codebase-map.md, artifacts/ (phase-1-test-harness, phase-1-known-bad, baseline, T1 to T5 with result files and the `-r1` wave-1 rounds, gate-3.9-w1, gate-3.9-r1, wording-p1, review/pass-1, sign-off-5.4 with pr-quality.md, sign-off-5.3), git `fce72b6..e6e5388` (36 commits; first spec commit `f13285d`, last `e6e5388`; against `main` at `2db8edf`, the merge base, 25 files, +359 / -102 outside the spec folder; budget-check counts 16), `.workflow/review-lessons.md`, `.workflow/decisions/pitfalls.md`, `.workflow/model-map.yaml`, the previous retrospective 00023, and the orchestrator session log (`aa4157d5-283c-456b-bf86-bb8a201052d6.jsonl`, read for agent outcomes and stall notices).
- Evidence missing: no `.workflow/deferred/` file has this spec as `origin_spec`; no browser evidence (no journey has a browser surface). The 5.3, 5.9 and 5.7 edits are not committed yet at 5.7.

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | first log entry 2026-11-29 (Phase 0, in one session with the five other initiative 001 specs: not recorded separately); first spec commit `f13285d` 2026-11-30T17:12:20-05:00, last `e6e5388` 2026-11-30T19:09:04-05:00; span 1 h 56 min |
| Waits | 10 answers recorded plus 0 deep dive exchanges: 4 in Questioning round 1 (one combined "yes to all" reply covering six specs), 1 at the Breakdown quiz, and 5 at the 5.5 ask (approval, PR description, proposals, retrospective lessons, concerns). Minutes: not recorded |
| Agent launches | implementation 10 result files (Phase 1 build, T1 to T5, T1 to T4 rework); mini-review 9 (T1 to T5, T1 to T4 rework); integration 0; review lenses 3. Session log: 4 stall-watchdog stops (T2 rework 23:26:25Z and 23:37:33Z, T1 rework 23:29:47Z and 23:40:25Z), after which the orchestrator ran both toolchains; pr-quality checks at 5.4 (23:57Z to 23:58Z). Discovery: not recorded in files |
| Tasks | 5 (T1 to T5), one wave; rework 1 of 5 |
| Files changed | 16 of 30 (budget-check.sh at 5.4) |
| Review | 1 cycle, 1 pass |
| Change requests | 0 |
| Tests | 5,141 passed, 0 failed, 94 suites (`artifacts/sign-off-5.4/toolchain.txt`, reused from gate-3.9-r1 on the same tree); rerun after P3: 5,141 passed, 0 failed, 94 suites (`artifacts/sign-off-5.3/toolchain.txt`) |
| Harness runs | 9 recorded runs before 5.3 (7 pass: T1 to T4, gate-3.9-w1, gate-3.9-r1, wording-p1; 1 fail: `baseline`, red by design on the five Phase 1 suites; 1 interrupted: T5), 1 reused (sign-off-5.4), plus the 5.3 rerun after P3 (`artifacts/sign-off-5.3/`); the Phase 1 build skipped `test`. Each evidence dir keeps only its newest run, so this is a floor: the killed T1 and T2 rework stop-audit runs were overwritten by the orchestrator's runs |
| Findings by class | triage: 0 high, 4 medium, 2 low, 0 false, 0 unproven. Routes: 5 patch (F1 to F4 by rework 1; F5 applied directly in `c0ad447`), 0 decision needed, 0 discovered work, 1 proposal (F6, P2), 0 none. Mini-review fails: 3 (all R4). pr-quality at 5.4: 1 finding, kept at 5.5 as backlog B1 |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-022 success line: conventions, the questioning loop, task breakdown, verification setup, sign-off and discovered-work hold no "Keep these assumptions?" and no breakdown quiz; assumptions shown with reasons and listed at 5.4; one goal in one question; test assignment the agent's call; lints pin each rule; load lint green | yes | report.md § Capabilities and § Journeys; review-end-state checked list (`artifacts/review/pass-1/review-end-state.yaml`); `rg -i 'keep these assumptions\|veto\|breakdown quiz' .agents/` prints nothing at `5aa7671` |
| Constraint: new-feature start path at most 45,000 bytes | yes | 41,371 bytes at review, 41,366 at 5.4 (`artifacts/review/pass-1/review-targets.yaml`; report.md [E12]) |
| Constraint: an over-budget split and a hitl task are still asked | yes | task-breakdown 2.1 "Ask only two things" (review-end-state checked list) |
| Constraint: every assumption stays logged in design-log.md with its reason | yes | conventions "Assume and log the rest" unchanged; the Assumed shape keeps "Why safe to assume" (review-end-state checked list) |
| Success signal: the stakeholder is asked only about what they will see | partly | the rules and lints are in place (JRN-001 to JRN-006), but no spec has yet run under them: this spec's own Phase 0 and breakdown ran under the old rule (design-log.md Questioning round 1, Breakdown quiz) |
| End state 1: shown-and-stand in conventions; no "Keep these assumptions?" in any step file or asset | yes | JRN-001 (lint/assumptions-rule-docs, 16 passed); repo-wide by hand only (review-end-state not_checked) |
| End state 2: the blocking rule names observable behaviour, acceptance criteria, scope, publication and hard-to-reverse actions | yes | JRN-002 |
| End state 3: breakdown shown with reasons, only split and hitl asked; "breakdown quiz" no longer names an ask | yes | JRN-003; after rework 1 (F1, F3, F5) nothing under `.agents/` names the quiz, and after P2 and P3 were applied at 5.3, neither do `.workflow/GLOSSARY.md` § Size budget nor `.workflow/rules.md:114` (`grep -i 'breakdown quiz'` on both prints nothing) |
| End state 4: one-goal merge when the first round has no decision question | yes | JRN-004 (lint/one-goal-docs 7, lint/deeper-prompt-goal-docs 5); rule kept in 0.3.19 only after F4 |
| End state 5: test-to-task assignment, placement and shared test files are the agent's call | yes | JRN-005 (lint/breakdown-shown-docs, 13 passed) |
| End state 6: no veto at 5.5 and 00.25; report.md lists the assumptions | yes | JRN-006 (lint/signoff-assumptions-docs, 8 passed); this spec's report.md § Assumptions lists all seven Assumed entries, and its own 5.5 entry records "Offered for veto: none" |
| End state 7: `lint/workflow-load-size` passes | yes | JRN-007; 14 passed at 5.4 |
| JRN-001 to JRN-007 | yes | report.md § Journeys; 32 checks red on assertions before the build (`artifacts/phase-1-known-bad/record.md`) |
| Target: script lint clean | yes | exit 0, no findings (`artifacts/review/pass-1/review-targets.yaml`) |
| Target: test lint clean | yes | exit 0, no findings (same file); test lint exit 0 again in the 5.3 rerun (`artifacts/sign-off-5.3/toolchain.txt`) |
| Target: doc lints clean | yes | 129 passed, 0 failed (same file) |
| Target: load budget kept | yes | 41,371 / 45,000 and 54,947 / 55,000 bytes at review (same file); 41,366 and 54,933 at 5.4 |

Built but not asked for: a Shown entry shape in the design-log template (F2's fix, so the log stays append-only); the shared `has_line` helper in `tests/lib/common.sh` used by the five new suites (pr-quality § Orphaned Code). The spec, tasks and work-backlog templates, implementation-waves 3.16, project-setup's `docs/rules.md` and two script headers were reworded (F3, F5): outside the predicted files, but the change itself made them stale.

## Behavior verification

Everything this spec changed is step text, templates and agent instructions, pinned by doc lints. The five new suites failed 32 checks on assertions before the build and pass now; their preserved checks guarded the Size line, 1.2's drafting, the reopened frontier and the 00.25 question (`artifacts/phase-1-known-bad/record.md`). The whole harness passed: 5,141 tests in 94 suites (`artifacts/sign-off-5.4/toolchain.txt`). The harness was rerun after P3 changed `.workflow/rules.md`: 5,141 passed, 0 failed, 94 suites (`artifacts/sign-off-5.3/toolchain.txt`).

Not exercised in a live run:

- An orchestrator following the shown-and-stand rule: no Shown entry has been written yet, and this spec's Phase 0 and breakdown still used the veto ask and the quiz (design-log.md).
- The one-goal single question: initiative 001's specs settled their Phase 0 together before this change.
- The 5.4 Assumptions section was used for the first time in this spec's own report.md, and its 5.5 ask was the first with no veto question ("Offered for veto: none").

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| F1 (medium): the design-log template kept only the Breakdown quiz shape, whose lines record an approval that no longer happens | review-end-state RE-1 (high, set medium at triage), review-standards RS-3 | accept: patched in T1's rework (`4ba5251`, merged `ce01e2a`) | - |
| F2 (medium): a Shown line added to an earlier Assumed entry breaks the append-only rule | review-standards RS-2 | accept: patched in T1's rework (a Shown entry instead) | - |
| F3 (medium): text naming the removed quiz and approved `parallel_with` left in files no task predicted; repeats 00023 L4 and RL-003 | review-end-state RE-2, review-standards RS-4 | accept: patched in T2's rework (`952bf69`, merged `692bc27`) | - |
| F4 (medium): the one-goal merge rule restated in the loop's Entry and the deeper-prompt skill, and the lints required the copies; repeats RL-008 | review-standards RS-1 (high, set medium at triage) | accept: patched in T3's and T4's reworks (`8a5e9d8`, `4ade7cd`) | - |
| F5 (low): `task-waves.sh` and `budget-check.sh` headers described the quiz | review-end-state RE-2 | accept: patched directly (`c0ad447`) | - |
| F6 (low): `.workflow/GLOSSARY.md:210,218` said a split is offered in the breakdown quiz | review-end-state RE-2 | accept: fixed by P2, approved at 5.5 and applied at 5.3 (`.workflow/GLOSSARY.md` § Size budget) | `proposals.md` P2 |
| `.workflow/rules.md:114` said the same as F6 | review-standards RS-4 (location list); not routed at triage, found again at 5.4 | accept: fixed by P3, added before the 5.5 ask, approved at 5.5 and applied at 5.3; harness rerun after the edit (`artifacts/sign-off-5.3/`) | `proposals.md` P3 |
| `upstream-lineage.json` (lines 1316, 1318, 2673, 2686, 2688) and `PROVENANCE.md:161` still describe the quiz tables and an approved `parallel_with` | `artifacts/sign-off-5.4/pr-quality.md` § Payload bookkeeping | kept: ruled keep for later at 5.5 (scaffold-only bookkeeping, not installed) | `.workflow/specs/work-backlog/00024-fewer-stakeholder-asks.md` B1 |
| No test pins "no veto wording anywhere under `.agents/`"; each suite checks only its task's files | review-end-state not_checked | accept: confirmed by hand at review and at 5.4; L5 (approved) asks for a repo-wide negative lint in a removal spec's Phase 1 | - |
| The preserved 2.1 check also passed on the old text | review-end-state not_checked | accept: the changed check carries the proof | - |
| `VETO_ASK` defined four times with different regexes across the new suites | review-standards not_checked | accept: under the duplication threshold; no harm shown | - |
| typecheck, format and boundary have no command in any profile | review-standards (tool output) | accept: a bash and markdown repo | - |
| The done-task exclusion gap hit T3, T1 and T2 in wave 1 | `artifacts/T2/implementation-r1.yaml`; commits `fbd4ae1`, `e361721`, `3d27a64`; `run-toolchain.sh:283` | kept: work backlog 00023 B1, ruled at 5.5 to start as the next feature, before S4; started at 5.9 as `.workflow/specs/done/00028-done-task-exclusion` (B1 marked `promoted`) | `.workflow/specs/work-backlog/00023-test-purpose-and-surface.md` B1 |
| Stalled rework agents' stop audits were killed and recorded `interrupted`; T5's record is an interrupted run whose worktree was gone | `artifacts/T2/toolchain-digest.txt`; `artifacts/T5/toolchain.json`, `audit.json`; session log 23:26Z to 23:40Z | fix now: L2 action item | - |
| T2's rework renamed the design-log shape triage gave to T1 | `artifacts/T2/implementation.yaml` summary; merge `692bc27` message | accept: the merge kept T1's version; L3 | - |

## Previous-retrospective follow-through

From `.workflow/decisions/retrospectives/00023-test-purpose-and-surface.md` § Action items:

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| Delete the unused `SETUP_TEXT` in `tests/lint/test-purpose-rules-docs.sh` on `chore/trim-tests-2` | yes | `grep SETUP_TEXT tests/lint/test-purpose-rules-docs.sh` finds nothing; `6c044bc` (use md_section in the test-purpose lint suites), merged into `main` by `2db8edf` |
| L1: `run-toolchain.sh` keeps a done task's Phase 1 tests excluded on a branch that lacks that task's merge (work backlog 00023 B1) | no | `run-toolchain.sh:283` still selects `.status != "done"` from the spec checkout's `tasks.md`; the gap recurred three times in this spec's wave 1 (T3, T1, T2). Started at this spec's 5.9 as `.workflow/specs/done/00028-done-task-exclusion` (`status: draft`) |
| L2: limit how many task toolchain runs go at once | no evidence found | `modules/implementation-waves.md` has no such limit; the pitfall was recorded (`pitfalls.md:17`). In rework 1, T1 and T2 stalled twice each while their toolchains ran in the background; the machine load was not recorded |
| L4: 2.5 puts each codebase-map row that states removed behaviour into a task's `predicted_files` (with 00022 L1) | no evidence found | `modules/task-breakdown.md` has no such line. It recurred as F3: codebase-map.md § Module audit lists `task-waves.sh:5,36,43`, `assets/tasks.md` and `assets/spec.md:12,36` as naming the quiz, and no task predicted `task-waves.sh` or `assets/spec.md` |
| L5: sign-off 5.4 merges the current main branch into the spec branch before its harness run and pr-quality | no evidence found | `modules/sign-off.md` § 5.4 has no such step. Not triggered here: `main` is at `2db8edf`, the spec branch's merge base (budget-check `merge_base`) |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| L1: the done-task exclusion gap (work backlog 00023 B1) hit three of five tasks in this spec's single wave: T3, T1 and T2 each ran the suites of tasks merged before them without those tasks' changes and failed, and each needed the spec branch merged into its task branch and a rerun (`fbd4ae1`, `e361721`, `3d27a64`; `artifacts/T2/implementation-r1.yaml`). In 00023 it hit two of four. Every parallel wave pays for it, so B1 should be fixed before the next spec of initiative 001 runs a wave, rather than wait on the backlog. | tool rule (mechanical) | Action items, L1; 00023 B1 ruled at 5.5 to start next, before S4, and started at 5.9 as `.workflow/specs/done/00028-done-task-exclusion` |
| L2: when the stall watchdog stops an implementation agent, its stop-audit toolchain run is killed and recorded `interrupted` (`artifacts/T2/toolchain-digest.txt`: "stopped by SIGTERM while test ran"), replacing the record of the same task. T5's record on disk is an interrupted run that left no report because its worktree was gone when it ended (`artifacts/T5/toolchain.json`; `audit.json` at 22:38:25Z: no worktree), while its result file reports a passing run (37 suites). The orchestrator reran T1 and T2, but T5 went through mini-review and merge on the interrupted record, covered only by gate-3.9-w1. An interrupted run should not replace a pass or fail record on the same tree, and the gate should refuse to merge a task whose newest record is `interrupted` until it is rerun. | tool rule (mechanical) | Action items, L2 |
| L3: two parallel reworks edited the same file. Triage gave the design-log Breakdown shape to T1 (F1), but T2's rework was told to clear every match of `breakdown quiz` under `.agents/`, and `assets/design-log.md` matched, so T2 renamed the same shape (`artifacts/T2/implementation.yaml` summary). T1's rework saw it coming and said so; the merge of T2 kept T1's version (`692bc27`). When triage routes a search-and-clean to one rework, the rework's done check must leave out the files triage gave to another rework, and name them. | pitfall; skill change (review triage rework briefs) | `.workflow/decisions/pitfalls.md` "Leave files triage gave another rework out of a rework's done check"; Action items, L3 |
| L4: a change that removes a step, ask or rule leaves prose naming it in files no task predicted. Here: the spec, tasks and work-backlog templates, discovered-work, implementation-waves, project-setup's `docs/rules.md`, two script headers, the glossary and this repo's rules (F3, F5, F6, `rules.md:114`). The standards lens noted that RL-003 covers only prose left stale after a script's behaviour changes, so this case had no recorded lesson; 00019, 00022, 00023 and now 00024 each paid for it. | review lesson | `.workflow/review-lessons.md` RL-010 |
| L5: 00023 L4 (and 00022 L1 before it) did not land, and the same miss followed: codebase-map listed the stale files at Phase 0, and 2.5 predicted none of them. Two cheap guards would stop it: at 2.5, each codebase-map row that states removed behaviour goes into a task's `predicted_files`; and at Phase 1, a removal spec adds one repo-wide negative lint for the removed wording, instead of per-task file checks (the end-state lens's JRN-001 not_checked item). | skill change (feature-workflow 2.5 and verification setup 1.2) | Action items, L5, together with 00023 L4 and 00022 L1 |
| L6: mini-review failed R4 three times on comments that point at a file or path: T1 (`references/conventions.md` in the Assumed comment, fixed in `e44fde5`), T5 (`design-log.md` and step 5.5 in the report's Assumptions comment, `e4654cc`), and T2's rework (`.workflow/rules.md` in the spec template's budget comments, `8037872`). Each implementer's `self_review` passed R4, and `check-comments.sh` skips Markdown, so only the mini-review catches HTML comments in installed assets. The pitfall "Name no `.workflow/` path in an installed asset" already says asset guidance comments are not covered (`.workflow/deferred/archive/comment-id-lint.md`). Extend `check-comments.sh` to HTML comments in `.agents/skills/*/assets/*.md`, and settle in `readable-code.md` R4 whether step numbers count, which two mini-reviews left open (`artifacts/T1/mini-review.yaml`, `mini-review-r1.yaml`). | tool rule (mechanical) | Action items, L6 |

All six were approved as drafted at 5.5 ("Record as drafted (Recommended)"); no concerns were raised.

## Pitfalls

| Failure observed | Where | Prevented by | pitfalls.md entry |
| --- | --- | --- | --- |
| L3: two parallel reworks renamed the same design-log shape, because one rework's done check (no `breakdown quiz` match under `.agents/`) covered a file triage gave to the other | Phase 4 rework 1, T1 and T2 on `assets/design-log.md` | none yet | added: "Leave files triage gave another rework out of a rework's done check" |
| The T1 and T2 rework agents ran their toolchains in the background, said they would wait ("The toolchain is running in the background", "Waiting for the background runs to report"), and were stopped by the 600 s watchdog twice each | Phase 4 rework 1; session log 23:26Z to 23:40Z | the 00018 pitfall, not followed | already present ("Run an implementation task's own tests in the foreground, and commit before waiting") |
| Pointer to a workflow file in an installed asset's comment (L6) | `assets/design-log.md`, `assets/report.md`, `assets/spec.md` | mini-review R4 | already present ("Name no `.workflow/` path in an installed asset") |

## Feature notes

None. The implementation-resume load point is at 54,933 of 55,000 bytes, as 00023's notes already record; see Open questions.

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| L7: implementation | claude opus | 10 launches (Phase 1 build, T1 to T5, T1 to T4 rework), all finished, with no `profile-wrong` or `blocked` return. T2 (wave 1) returned `done` with its scoped run failing only on T4's and T5's suites and named the exclusion gap as the cause. T1 and T2 recorded in `considered_not_built` the stale quiz wording they left for other owners, which became F1 and F3. T2's rework went past its patch list and renamed T1's design-log shape, saying so (L3). The T1 and T2 rework agents backgrounded their toolchains and stalled twice each (L2). Three `self_review` R4 passes were mini-review R4 fails (L6). | none; recorded in `.workflow/model-map.yaml` implementation.observations |
| L8: profile-mini-review | claude haiku | 9 reviews, 3 fails, all R4, each with exact replacement text that the orchestrator applied without a fix round (`e44fde5`, `e4654cc`, `8037872`). T2's rework review also spotted the stale `task-waves.sh` and `budget-check.sh` headers outside its diff and why the implementer's check missed them (F5). Four reviews ran before the task's `toolchain.json` existed and read `toolchain.txt` instead, saying so in `not_checked`. | none; recorded in `.workflow/model-map.yaml` profile-mini-review.observations |
| L9: review-standards | claude opus | 4 findings, all routed: RS-1 (F4, naming RL-008), RS-2 (F2), RS-3 (F1) and RS-4 (F3, naming 00023 L4). It listed `.workflow/rules.md:114` and the glossary lines; triage turned only the glossary into a proposal, and the `rules.md` line became P3 before the 5.5 ask. It noted that RL-003 does not cover a removed step, which is L4. | none; recorded in `.workflow/model-map.yaml` review-standards.observations |
| L10: review-end-state | claude opus | 2 findings: RE-1 (F1, graded high, set medium at triage) and RE-2, whose search listed every stale line (F3, F5, F6). It checked the no-veto end state by hand across `.agents/` and said that no test pins it, and that one preserved check is weak. | none; recorded in `.workflow/model-map.yaml` review-end-state.observations |
| L11: review-targets | claude haiku | Clean: four targets passed. It reran the load-budget suite with `-v` to read the byte figures, and said in its `not_checked` items that it exported the isolation values inline because the sandbox refused sourcing `isolation.env` (`artifacts/review/pass-1/review-targets.yaml`). | none; recorded in `.workflow/model-map.yaml` review-targets.observations |

## Action items

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| L1: fix work backlog 00023 B1 (keep a done task's Phase 1 tests excluded on a branch that lacks its merge) before the next initiative 001 spec runs a wave; started at 5.9 as `.workflow/specs/done/00028-done-task-exclusion` | scaffold maintainer (spec 00028) | yes |
| L2: `run-toolchain.sh` keeps a pass or fail record when a later run of the same tree is interrupted, and 3.16 refuses to merge a task whose newest record is `interrupted` | scaffold maintainer | yes |
| L3: review triage rework briefs leave files given to another rework out of the done check, and name them | scaffold maintainer | yes |
| L5: 2.5 predicts codebase-map rows that state removed behaviour; a removal spec's Phase 1 adds one repo-wide negative lint (with 00023 L4 and 00022 L1) | scaffold maintainer | yes |
| L6: `check-comments.sh` covers HTML comments in installed assets; `readable-code.md` R4 says whether step numbers count | scaffold maintainer | yes |

## Acceptance verdict

`accepted-with-open-items`. The machine verdict and the stakeholder's decision agree: the stakeholder approved the work at the 5.5 ask (design-log.md, 2026-11-30 Sign-off entry: "Approval: yes").

- All five tasks are `done` (`tasks.md`).
- The capability's success line, the three constraints, end states 1 to 7, JRN-001 to JRN-007 and all four targets are met (report.md). The success signal is partly met: no spec has yet run under the new asking rule.
- No blocking finding is open: F1 to F5 are patched, F6 and the `rules.md:114` line are fixed by P2 and P3, applied at 5.3.

Open items remain, named and tracked:

- The lineage and provenance wording (`upstream-lineage.json`, `PROVENANCE.md:161`), kept at 5.5 as work backlog 00024 B1.
- The done-task exclusion gap (00023 B1, L1), started as `.workflow/specs/done/00028-done-task-exclusion`.
- The interrupted-record gap (L2).

## Open questions

- With 67 bytes left at the implementation-resume load point (54,933 of 55,000), should the limit be revisited, or the implementation step files trimmed, before the next spec needs room? (00023 asked the same with 23 bytes left; in rework 1, T2 trimmed implementation-waves.md by 9 bytes and T1 trimmed conventions.md by 5.)
- The first spec run under the new rule will show whether orchestrators write Shown entries and stop asking. Who checks that transcript? (review-end-state not_verifiable)
