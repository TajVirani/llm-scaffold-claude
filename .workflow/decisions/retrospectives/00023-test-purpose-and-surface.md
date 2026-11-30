---
spec: .workflow/specs/done/00023-test-purpose-and-surface
date: 2026-11-30
verdict: accepted-with-open-items
---

# Retrospective: Test purpose and surface

## Summary

- Spec: `.workflow/specs/done/00023-test-purpose-and-surface/spec.md` (capability CAP-021: P1 was first applied at 5.3 as CAP-020, which `main` had just given to spec 00020, so it was renumbered before the merge; see Findings)
- Report: `.workflow/specs/done/00023-test-purpose-and-surface/report.md` (head `fa7fac9`)
- Tasks: 4 done (T1 to T4), 0 split out (`tasks.md`)
- History: Phase 0 ran on 2026-11-29 together with the five other specs of initiative 001, and one combined "yes to all" reply answered the questioning round. On 2026-11-30 came the Phase 1 harness, one wave of four parallel tasks, one review pass with rework 1 (T3: F1 to F4) and F5 patched directly. Before 5.4 the spec branch merged `main`, because another session had merged spec 00018 and the first test trim into it (`fa7fac9`). The 5.5 ask approved the work, the PR description, P1 and every retrospective lesson as drafted, with no concerns, and ruled on the four open items (design-log.md, 2026-11-30 Sign-off entry). P1 was applied at 5.3 (as CAP-020, renumbered to CAP-021 once `main` had given CAP-020 to 00020), and 5.9 wrote backlog B1 and B2 and a Later requests line on the shelf item `per-task-scoped-runs.md`.
- Evidence available: spec.md, verification-plan.md, report.md, tasks.md, design-log.md (Origin, Deeper prompt, Assumed entries, Questioning round 1, Impact classification, Exit gate, Breakdown quiz, Triage review pass 1, Sign-off: stakeholder approval (5.5)), proposals.md (P1 `approved`), work backlog `.workflow/specs/work-backlog/00023-test-purpose-and-surface.md` (B1, B2), `.workflow/capabilities.md` (CAP-021 row), `.workflow/deferred/per-task-scoped-runs.md` and `known-bad-evidence-path.md` (Later requests lines from this spec), data-model.md, codebase-map.md, artifacts/ (phase-1-test-harness, phase-1-known-bad, baseline, T1 to T4 with result files, gate-3.9-w1, gate-3.9-r1, wording-p1, review/pass-1, sign-off-5.4 with pr-quality.md), git `0fb8032..f22143c` (the spec's own commits from `0fb8032` at 10:20 to `f22143c` at 14:44; against `main` 20 files changed, +482 / -69; budget-check counts 15), `.workflow/review-lessons.md`, `.workflow/decisions/pitfalls.md`, `.workflow/model-map.yaml`, the previous retrospective 00022, `main` at `f9d4695`, and the orchestrator session log (`aa4157d5-283c-456b-bf86-bb8a201052d6.jsonl`, read for agent launches, stalls, resumes and the merge of `main`).
- Evidence missing: no `.workflow/deferred/` file has this spec as `origin_spec` (it added only Later requests lines to `known-bad-evidence-path.md` and `per-task-scoped-runs.md`); no browser evidence (no journey has a browser surface); no 5.3 harness run (P1 changes only `capabilities.md`). The 5.3, 5.9 and 5.7 edits are not committed yet at 5.7.

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | first log entry 2026-11-29 (Phase 0, in one session with the five other initiative 001 specs: not recorded separately); first spec commit `0fb8032` 2026-11-30T10:20:44-05:00, last `f22143c` 2026-11-30T14:44:35-05:00; span 4 h 23 min |
| Waits | 10 answers recorded plus 0 deep dive exchanges: 4 in Questioning round 1 (one combined "yes to all" reply covering six specs), 1 at the Breakdown quiz, and 5 at the 5.5 ask (approval, PR description, proposals, retrospective lessons, concerns). Minutes: not recorded |
| Agent launches | implementation 6 result files (Phase 1 build, T1 to T4, T3 rework 1); mini-review 5 (T1, T2, T3, T3 rework, T4); integration 0; review lenses 3. Session log: 5 stall-watchdog stops (T4 17:08Z and 17:31Z, T1 17:11Z, T3 17:18Z and 17:51Z) and 3 resumes (T4 17:09Z, T1 17:11Z, T3 17:18Z); 3 pr-quality launches at 5.4. Discovery: not recorded in files |
| Tasks | 4 (T1 to T4), one wave; rework 1 of 5 |
| Files changed | 15 of 30 (budget-check.sh at 5.4) |
| Review | 1 cycle, 1 pass |
| Change requests | 0 |
| Tests | 5,055 passed, 0 failed, 89 suites on `fa7fac9` (`artifacts/sign-off-5.4/toolchain.txt`); 5,068 passed, 0 failed, 86 suites at both 3.9 gates before the merge of `main` |
| Harness runs | 9 recorded runs (7 pass: T1 to T4, gate-3.9-w1, gate-3.9-r1, sign-off-5.4; 2 fail: `baseline`, red by design on the four Phase 1 suites, and `wording-p1`, four load-sensitive suites that passed alone); 0 reused on record; the Phase 1 build skipped `test`. Each evidence dir keeps only its newest run, so this is a floor: the stalled and killed T1, T3 and T4 runs were overwritten |
| Findings by class | triage: 0 high, 2 medium, 4 low, 1 false, 0 unproven. Routes: 5 patch (F1 to F4 by rework 1; F5 applied directly in `66f48e1`), 0 decision needed, 0 discovered work, 0 proposal, 2 none (F6 false, F7 noise). Mini-review fails: 0. pr-quality at 5.4: 2 findings, both ruled at 5.5 |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-021 success line: the step files and the two agents state the three purpose rules, 1.4 drops the blanket 500 fault, fault tests are checked at 3.11 from a green control, the Journeys table carries Purpose and Surface, the browser suite is built only for browser journeys, and doc lints pin each rule | yes | report.md § Capabilities and § Journeys; review-end-state checked list (`artifacts/review/pass-1/review-end-state.yaml`) |
| Constraint: a changed-behaviour test still reopens its task when it passes on the old code | yes | verification-setup 1.4 and Tests in tasks (review-end-state checked list); JRN-002 |
| Constraint: no journey is dropped; a journey proven by an existing check links it | yes | Surface `existing` in the verification-plan template, discovery 0.5.2, task-breakdown 2.5 step 3 (review-end-state checked list); JRN-001 |
| Constraint: the new-feature start path stays within the ADR-0004 byte budget | yes | new-feature start 41,392 of 45,000 bytes, implementation resume 54,977 of 55,000 (`artifacts/review/pass-1/review-targets.yaml`); lint/workflow-load-size passes at 5.4 |
| Success signal: every new test says what it proves and is held to that rule; journeys run at the cheapest surface | partly | the rules, the checker and the lints are in place (JRN-001 to JRN-006), but no live spec has used them yet: this spec's own plan has no Purpose column, so its result files were not checked for purpose (F7) |
| End state 1: template Purpose and Surface columns; 0.5.2 cheapest surface or existing-check link | yes | JRN-001 (lint/test-purpose-plan-docs, 11 passed) |
| End state 2: 1.4 states changed, preserved and fault rules; blanket `E2E_INJECT_FAULT` rule gone | yes | JRN-002; the leftover in the e2e-browser example was F2, patched in rework 1 |
| End state 3: 3.11 control run then perturbed run per fault journey | yes | JRN-003; the fault tests that are not journey rows were F3, settled as a spec assumption (checked at their task's gates) |
| End state 4: 1.3 only for browser journeys; 3.13 no longer says both suites always exist | yes | JRN-004; this spec's own 3.13-3.14 recorded no gap under the new rule (session log 18:23Z) |
| End state 5: the implementation agent writes `purpose`; the checker rejects missing or unknown purpose under a plan with the column | yes | JRN-005 (scripts/check-task-result, 157 passed); end-state lens probe with the shipped template, exit 1 |
| End state 6: the end-state lens judges a test against its declared purpose | yes | JRN-006 (lint/test-purpose-agents-docs, 6 passed) |
| JRN-001 to JRN-006 | yes | report.md § Journeys; every new check red on an assertion before the build, and the two kept-behaviour JRN-005 cases green by design (`artifacts/phase-1-known-bad/record.md`) |
| Target: script lint clean | yes | exit 0, no findings (`artifacts/review/pass-1/review-targets.yaml`) |
| Target: test lint clean | yes | exit 0, no findings (same file) |
| Target: doc lints clean | yes | 129 passed, 0 failed (same file) |
| Target: load budget kept | yes | 41,392 / 45,000 and 54,977 / 55,000 bytes (same file) |

Built but not asked for: `check-task-result.sh` exits 2 when the spec's `verification-plan.md` cannot be read (T1; its routing was F1). The two remaining relative 1.4 record paths became absolute (design-log, Assumed at 0.4.6, from the shelf item `known-bad-evidence-path.md`). The e2e-browser example profile, the evidence-capture hook header and the Claude settings template were reworded (F2, F5): they are outside the predicted files, but the change itself made them stale.

## Behavior verification

The JRN-005 cases run `check-task-result.sh` against fixture result files and plans: with a purpose on each entry, with one missing under a plan that has the column (exit 1, naming the entry), and with one missing under an older plan. The end-state lens repeated the rejection with the shipped template in a scratch worktree. Everything else is step and agent text, pinned by doc lints. The whole harness passed on the merged tree: 5,055 tests in 89 suites (`artifacts/sign-off-5.4/toolchain.txt`).

Seen live in this spec, from the previous spec (00022):

- The 3.1 baseline capture ran for the first time in a live spec. It recorded 36 failures, all in this spec's four Phase 1 suites, and kept none of them as baseline (`artifacts/baseline/toolchain.txt`, `test-failures.txt` empty). That is 00022's end state 5, which its retrospective left "partly".
- The `interrupted` outcome was recorded for each toolchain run the stall watchdog or the orchestrator stopped (session log 17:09Z, 17:32Z).

Not exercised in a live run:

- An agent writing and being held to purposes. This spec's own plan has no Purpose column, so the checker did not require one (F7).
- The 3.11 control and perturbed runs: no journey here is a fault journey.

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| F1 (low): the exit-2 routing in implementation-waves.md and verification-setup.md did not list the checker's new unreadable-plan case; repeats RL-003 | review-standards RS-1 (lens high, triage low) | accept: patched in rework 1 (`b398199`, merged `353b481`) | - |
| F2 (medium): the e2e-browser example profile still carried the 1.4 fault switch, a browser test per journey and "every journey must fail" | review-standards RS-2, review-end-state RE-1; T3 discovered work | accept: patched in rework 1 | - |
| F3 (medium): 1.4 sent every fault test to 3.11, which runs only fault journeys | review-end-state RE-2 | accept: patched in rework 1; a fault test that sets up its own perturbation is checked at its task's gates (spec.md Assumptions) | - |
| F4 (low): sign-off.md 5.4 Tests line had no wording for a full-path spec with no browser journeys | lens not_checked items | accept: patched in rework 1 | - |
| F5 (low): `evidence-capture.sh:13` tied `E2E_INJECT_FAULT` to 1.4; the same stale line in `claude-settings.template.md:16` | T3 discovered work; T3 rework discovered work | accept: patched directly in `66f48e1` | - |
| F6 (false): the checker reading the plan breaches the non-goal | review-standards not_checked | accept: false; 5.1 reworded the non-goal | - |
| F7 (low, noise): a T1 test labelled `changed` passed at the task's start | review-end-state not_checked | accept: not enforced under this spec's plan; no reader misled | - |
| `tests/lint/test-purpose-rules-docs.sh:71` `SETUP_TEXT` is never read | `artifacts/sign-off-5.4/pr-quality.md` § Orphaned Code | accept: ruled at 5.5 to be fixed on the second trim branch `chore/trim-tests-2`, no loop back and no backlog line; the suite reaches `main` only with this spec, so the fix follows the merge (action item) | design-log.md, 2026-11-30 Sign-off entry, Ruling unused-setup-text |
| `check-task-result.sh` at 299 of 300 code lines, four-level nesting in the jq `tests_added` check | `artifacts/sign-off-5.4/pr-quality.md` § Complexity Issues | kept (ruled at 5.5) | `.workflow/specs/work-backlog/00023-test-purpose-and-surface.md` B2 |
| `has_paragraph`, `lowercase` and `section` copied across the three new lint suites | triage gaps (standards lens) | kept: the same family as work backlog 00022 B4 | `.workflow/specs/work-backlog/00022-honest-test-results.md` B4 |
| Target projects that copied the old e2e-browser example keep the blanket fault line | triage gaps (end-state lens, not_verifiable) | accept: outside this repo; see Open questions | - |
| typecheck, format and boundary have no command in any profile | triage gaps (standards lens) | accept: a bash and markdown repo; no such tool is chosen in the profiles | - |
| `run-toolchain.sh` stops excluding a done task's Phase 1 tests on sibling branches cut before that task's merge; T3 and T4 failed their gates and returned `blocked` | `artifacts/T3/implementation-r1.yaml`, `artifacts/T4/implementation.yaml` summaries; `run-toolchain.sh:284`; commits `b21406f`, `441d325`; the orchestrator set both result files to `done` by hand (session log 17:39Z, 17:58:54Z) | kept (ruled at 5.5, L1) | `.workflow/specs/work-backlog/00023-test-purpose-and-surface.md` B1 |
| Three implementation agents stopped by the 600 s stall watchdog under load averages of 12 to 17 | session log 17:08Z to 17:51Z | kept (ruled at 5.5: matched the shelf item, Later requests line added; L2) | `.workflow/deferred/per-task-scoped-runs.md` § Later requests |
| Load-sensitive suites failed the Phase 1, a T3 and the `wording-p1` runs, each green alone | `artifacts/phase-1-known-bad/record.md`, `rerun-load-suites.txt`; `artifacts/wording-p1/toolchain.txt`; session log 17:57Z, 19:16Z | kept: work backlog 00022 B1, being fixed on `chore/trim-tests-2` | `.workflow/specs/work-backlog/00022-honest-test-results.md` B1 |
| CAP-020 was taken on `main`: spec 00020 renumbered its capability to CAP-020 (`a7a5646`, 14:37:48) after this spec's merge of `main` at 5.4 (`fa7fac9`, 14:27:41), and this spec then applied P1 at 5.3 as CAP-020 on its own branch. A second move of `main` during this spec's sign-off, the case L5 describes | `git show main:.workflow/capabilities.md` (CAP-020 row, 00020-backlog-after-sign-off); `git log main` | fixed: renumbered to CAP-021 in `capabilities.md` and every spec file before `main` was merged again (`1be0596`); `tasks.md` records keep the token until the Done-folder move, since `set-task` rewrites only a provisional id (00020 did the same in `a7a5646`) | - |

## Previous-retrospective follow-through

From `.workflow/decisions/retrospectives/00022-honest-test-results.md` § Action items:

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| L1: 2.5 task briefs grep `.agents/` for prose about a script behaviour the spec changes, and add a negative doc lint for the old wording | no evidence found | `modules/task-breakdown.md` has no such line (grep); its only change since is this spec's T2 (`bfd2eb2`). This spec did add a negative lint (`tests/lint/test-purpose-rules-docs.sh:97`), and RL-003 recurred anyway (L4) |
| L2: agent-docs profile Mini-review checklist line: a size limit never excuses stale prose | no evidence found | `.workflow/profiles/agent-docs.md` has no such line; its last change is `0b45a46` (`reuse_inert`) |
| L3: the 3.16 merge gate runs `check-task-result.sh` on the newest result files | no evidence found | `check-merge-artifacts.sh` header and body do not call it. Not triggered here: all five mini-review files and all implementation files passed the checker |
| L4: align `profile-mini-review.md` and `readable-code.md` with the checker | partly | `profile-mini-review.md:87` now says every item carries a `location` (00018 P2, `6fe8b8f`), and `:89` keeps `fixes` to a failing R item; `readable-code.md:58` still does not say that `self_review` uses `pass`. This spec's five mini-review files passed the checker the first time |
| L5: set `task_review: local`, or install `gh` | no | `.workflow/rules.md:127` still reads `task_review: pr`; `gh` is still not installed, and this spec merged its tasks locally and chose a local merge at 5.5 |
| L12: put the review cycle in the lens output path | no evidence found | `review-triage.md:11` still restarts at pass 1 after a loop back. Not triggered here (one cycle) |
| L14: sign-off 5.4 dry-runs a proposed change to a profile's `test` or `lint` command | no evidence found | `modules/sign-off.md` has no such line. Not triggered here (P1 changes only `capabilities.md`) |
| L15: keep a scratch-worktree probe's toolchain evidence inside the scratch worktree | no evidence found | `run-toolchain.sh` is unchanged since 00022. Not repeated here: no `probe-*` folder under `artifacts/` |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| L1: `run-toolchain.sh` builds the excluded set from the spec checkout's `tasks.md`: the Phase 1 tests of every other task whose status is not `done` (`run-toolchain.sh:284`). T2 was merged and marked done mid-wave (`fb826cb`, 12:02), so the stop audits of T3 and T4 then ran `lint/test-purpose-plan-docs` without T2's change: their branches were cut before T2's merge. Both failed and returned `blocked` (`artifacts/T3/implementation-r1.yaml`, `artifacts/T4/implementation.yaml`). The orchestrator merged the spec branch into each (`b21406f`, `441d325`), reran the toolchain and set the result files to `done` by hand. On a task branch, a done task's tests should stay excluded until that task's merge commit is an ancestor of the branch. | tool rule (mechanical) | Action items, L1; `.workflow/specs/work-backlog/00023-test-purpose-and-surface.md` B1 (kept at 5.5) |
| L2: four parallel wave-1 tasks each ran a scoped toolchain in their stop audits (26 to 32 suites for the three doc tasks, because `--covering-file` pulls in every lint suite that reads a changed step file: `artifacts/T2/`, `T3/`, `T4/toolchain.json`). Other sessions' harness runs and the trim pass ran at the same time, at load averages of 12 to 17. A 600 s stall watchdog stopped T1, T3 and T4 five times; each stop left uncommitted edits and an `interrupted` run, and needed a resume (3) or an orchestrator rerun (session log 17:08Z to 17:51Z). Telling agents to background and poll (17:11Z) did not stop it, and it reverses the advice in the 00018 pitfall. The shelf item `.workflow/deferred/per-task-scoped-runs.md` is related, but its premise is stale: every profile now carries a `test_scoped` line (`.workflow/profiles/agent-docs.md:34`, `shell-scripts.md:40`, `test-harness.md:29`). | pitfall; skill change (orchestrator limits concurrent toolchain runs) | `.workflow/decisions/pitfalls.md` "Limit how many task toolchain runs go at once on a loaded machine"; Action items, L2; `.workflow/deferred/per-task-scoped-runs.md` § Later requests (5.5 matched it to the shelf item instead of a backlog line) |
| L4: RL-003 again. Prose about the removed blanket fault rule was left stale in files no task predicted: the e2e-browser example (F2, medium, cost part of rework 1), `evidence-capture.sh:13` (F5), `claude-settings.template.md:16`, and the checker's exit-2 routing (F1). This is the third recent spec with this pattern, after 00019 (F1, lineage entry) and 00022 (F2, F5, F7). Here the stale files were known at Phase 0: codebase-map.md § Relevant code lists the example profile (`e2e-browser.md:64-72`) and the evidence hook (`evidence-capture.sh:84`, `:306`) as stating the old behaviour, yet 2.5 put neither in any task's `predicted_files`. T3 then reported them as can-wait discovered work. At 2.5, each Relevant code row that states behaviour the spec removes should go into a task's `predicted_files`, or the breakdown quiz should rule it out. | skill change (feature-workflow 2.5) | Action items, L4, together with 00022 L1 (not landed). `.workflow/review-lessons.md` RL-003 already present; pitfall "Grep the modules for the old behaviour when a loop-back decision changes a script" already present |
| L5: another session merged spec 00018 and the first test trim into `main` (`6fe8b8f`, `91ebfc5`) while this spec was at 5.1-5.4. Both touched verification-setup 1.4 and implementation-finish 3.10. The first 5.4 run reused the 3.9 pass on the old tree (session log 19:25:50Z), and only the pr-quality payload check noticed that `main` had moved (19:26:21Z). The spec branch then merged `main` (`fa7fac9`) and resolved two conflicts. It also fixed a cross-spec break: `main`'s new paragraph used a relative `artifacts/phase-1-known-bad/` path, which this spec's rule forbids (19:27:24Z). The 5.4 harness then reran. 5.4 should check that the spec branch contains the current main branch, and merge it first, before the harness run and pr-quality, so both judge the tree that will merge. Today only 5.8's `--reuse-check` catches a moved main, after the merge. | skill change (sign-off 5.4) | Action items, L5 |

## Pitfalls

| Failure observed | Where | Prevented by | pitfalls.md entry |
| --- | --- | --- | --- |
| L2: four parallel tasks' stop-audit toolchain runs (26 to 32 suites each for doc tasks) on a machine already at load 12 to 17 ran past the 600 s stall watchdog; T1, T3 and T4 were stopped five times with uncommitted edits, whether the run was in the foreground or polled in the background | Phase 3 wave 1 (3.3-3.5), stop audits; session log 17:08Z to 17:51Z | none yet; Later requests line in `.workflow/deferred/per-task-scoped-runs.md` | new: "Limit how many task toolchain runs go at once on a loaded machine" (00018's "Run an implementation task's own tests in the foreground, and commit before waiting" covers the stall but not this cause) |
| L3: the orchestrator saw two processes matching `task-id T4` (`pgrep -fl`), took the second for a duplicate stop-audit run and killed PID 56367. It was its own run (the other line was that run's zsh wrapper). The run was recorded `interrupted` and redone, about 7 minutes (session log 17:31:55Z to 17:39:28Z). It checked by parent process at the next suspected duplicate (17:51:19Z) | orchestrator, 3.5 reruns | none yet | new: "Check a process's parent before killing a duplicate toolchain run" |
| Prose left stale after the change removed a rule (F1, F2, F5; L4) | e2e-browser example, hook header, settings template, step files | none yet | already present ("Grep the modules for the old behaviour when a loop-back decision changes a script") |
| Load-sensitive suites failed full and scoped runs and passed alone | Phase 1 known-bad run, T3 run, `wording-p1` | work backlog 00022 B1 (`chore/trim-tests-2`, not merged) | already present ("Track a suite that fails only under load the first time it fails a full run") |

## Feature notes

- L6: the implementation-resume load point is at 54,977 of 55,000 bytes (`artifacts/review/pass-1/targets/load-budget-kept-verbose.txt`). T3 had to keep its implementation-waves 3.13 edit byte-neutral, and its rework made the file 9 bytes smaller (`artifacts/T3/implementation.yaml`). The next spec that adds text to an implementation step file must trim first. Recorded in `.workflow/specs/done/00023-test-purpose-and-surface/design-log.md`, "2026-11-30 Retrospective notes".

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| L7: implementation | claude opus | Phase 1 build, T1 to T4 and the T3 rework, each one launch. The stall watchdog stopped T1 once, and T3 and T4 twice each, under heavy load; 3 resumes, and all finished. T3 correctly reported the stale e2e-browser example and evidence-hook header as can-wait discovered work (they became F2 and F5), and its rework found the stale settings-template line. T3 and T4 returned `blocked` with an exact diagnosis of the exclusion gap (L1) instead of changing T2's suite. T1 labelled one test `changed` that was `preserved` (F7). | none; recorded in `.workflow/model-map.yaml` implementation.observations |
| L8: profile-mini-review | claude haiku | 5 reviews (T1, T2, T3, T3 rework, T4), all `pass`, and every file passed `check-task-result.sh` the first time. Earlier specs had shape faults (009, 00015, 00022, and 00018, where `location` was left off not-applicable items); this spec ran after 00018's P2 location rule landed (`6fe8b8f`) and had none. None of the review findings were in the reviewed diffs: F1 to F5 sat in files no task changed. | none; recorded in `.workflow/model-map.yaml` profile-mini-review.observations |
| L9: review-standards | claude opus | Found RS-1 (F1, naming RL-003; graded high, set low at triage, because it was wording only) and RS-2 (F2). Its not_checked items led to F4 and F6, F6 being false. | none; recorded in `.workflow/model-map.yaml` review-standards.observations |
| L10: review-end-state | claude opus | Found RE-1 (F2, on its own as well) and RE-2 (F3), a real gap in the D2 design: fault tests that are not journey rows were never checked. It proved end state 5 with a scratch-worktree probe of the shipped template, and its not_checked items led to F4, F5 and F7. | none; recorded in `.workflow/model-map.yaml` review-end-state.observations |
| L11: review-targets | claude haiku | Clean: four targets passed. It ran the load-budget suite a second time with `-v` to read the byte figures, and said so in the target's `reason` (`artifacts/review/pass-1/review-targets.yaml`). | none; recorded in `.workflow/model-map.yaml` review-targets.observations |

## Action items

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| Delete the unused `SETUP_TEXT` at `tests/lint/test-purpose-rules-docs.sh:71` on `chore/trim-tests-2` once this spec is on `main` (ruled at 5.5) | scaffold maintainer (second trim branch) | yes |
| L1: `run-toolchain.sh` keeps a done task's Phase 1 tests excluded on a task branch whose history lacks that task's merge (tracked as work backlog 00023 B1) | scaffold maintainer | yes |
| L2: limit how many task toolchain runs (stop audits included) go at once, and refresh or retire `.workflow/deferred/per-task-scoped-runs.md` (its Later requests line holds the case) | scaffold maintainer | yes |
| L4: 2.5 puts each codebase-map Relevant code row that states removed behaviour into a task's `predicted_files`, or rules it out at the breakdown quiz (with 00022 L1) | scaffold maintainer | yes |
| L5: sign-off 5.4 merges the current main branch into the spec branch before its harness run and pr-quality | scaffold maintainer | yes |

## Acceptance verdict

`accepted-with-open-items`. The machine verdict and the stakeholder's decision agree: the stakeholder approved the work at the 5.5 ask (design-log.md, 2026-11-30 Sign-off entry: "Approval: yes").

- All four tasks are `done` (`tasks.md`).
- The capability's success line, the three constraints, end states 1 to 6, JRN-001 to JRN-006 and all four targets are met (report.md). The success signal is partly met: no live spec has used the purpose rules yet.
- No blocking finding is open: F1 to F5 are patched, F6 is false and F7 is noise.

Open items remain, named and tracked:

- Work backlog 00023 B1 (the done-task exclusion gap, L1) and B2 (the size of `check-task-result.sh`), kept at 5.5.
- The concurrent stop-audit load (L2), on the shelf item `.workflow/deferred/per-task-scoped-runs.md` § Later requests.
- The unused `SETUP_TEXT`, to be fixed on `chore/trim-tests-2` after this spec merges.
- The copied lint helpers, in work backlog 00022 B4.

## Open questions

- Should target projects that already copied the old e2e-browser example get a migration note or a prompt to re-run project-standards, so their mini-review stops asking every journey to fail under `E2E_INJECT_FAULT=1`? (review-end-state not_verifiable)
- With 23 bytes left at the implementation-resume load point, should the 55,000-byte limit be revisited, or should the implementation step files be trimmed before the next spec needs room?
