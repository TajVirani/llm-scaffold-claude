# Report: Fewer stakeholder asks

Spec: [spec.md](spec.md) · Verification plan: [verification-plan.md](verification-plan.md) · Baseline: `fce72b6741a21209308fec5ad969992aa3215fa0` · Head: `5aa7671`

## Summary

The workflow no longer asks "Keep these assumptions?". A question now blocks only when its answer changes observable behaviour, acceptance criteria, scope or publication, or gates a hard-to-reverse action. Every other choice is logged with its reason, shown in the next update, and stands unless the stakeholder objects. The task breakdown is shown with its reasons instead of quizzed: only an over-budget split and a hitl task are still asked. Test-to-task assignment is stated as the agent's call. One unambiguous goal is confirmed in one question, and this report lists the spec's assumptions. The whole harness passes: 5,141 tests in 94 suites, none failed [E1]. The most important gap is that no live run has yet shown agents following the new asking rule. The doc lints pin the wording only, and agent behaviour evals are a non-goal [E5].

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-022 Routine choices stand unless the stakeholder objects | PASS | [E1], [E3], [E5] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (5.4) | `tests/run-all.sh --junit test-results/harness.xml` | 5,141 passed / 0 failed / 5,141 total, 94 suites; exit 0. The test key was read from the JUnit report: 94 ran, 0 failed, 0 expected, 0 baseline. The 5.4 record reuses gate-3.9-r1 on the same tree (`reused_from: gate-3.9-r1`, tree `33f0aaa`); the commits since change only the spec folder | [E1] |
| Unit and integration (3.9) | same command | gate-3.9-w1 (after wave 1): 5,136 passed / 0 failed, 94 suites. gate-3.9-r1 (after rework 1): 5,141 passed / 0 failed, 94 suites. Both exit 0 | [E2] |
| 3.1 baseline at `impl_base_revision` | same command | 5,104 passed / 32 failed, 94 suites. The only failing suites were this spec's five Phase 1 suites, which never count as baseline, so `artifacts/baseline/test-failures.txt` is empty | [E7] |
| After P3 (5.3) | `tests/run-all.sh --junit test-results/harness.xml` | 5,141 passed / 0 failed, 94 suites; exit 0 | artifacts/sign-off-5.3/toolchain.txt |
| CI | none | no CI in this repo (ADR-0001) | - |

Tool audit (3.5) per task:

| Task | Result | Output |
| --- | --- | --- |
| T1 | clean after rework 1 (F1, F2): agent-docs lint pass; scoped test 45 suites, 0 failed (the orchestrator's run, after the stall watchdog stopped the agent) | [artifacts/T1/](artifacts/T1/) |
| T2 | clean after rework 1 (F3): agent-docs lint pass; scoped test 73 suites, 0 failed (the orchestrator's run, after the stall watchdog stopped the agent) | [artifacts/T2/](artifacts/T2/) |
| T3 | clean after rework 1 (F4): scoped test 30 suites, 0 failed | [artifacts/T3/](artifacts/T3/) |
| T4 | clean after rework 1 (F4): scoped test 45 suites, 0 failed | [artifacts/T4/](artifacts/T4/) |
| T5 | lint pass. The record on disk has test `interrupted`: the run left no JUnit report because the task worktree was gone by the time it ended (`audit.json`: no worktree at `s00024_t5`). The agent's own run passed (37 suites, 0 failed, per `implementation.yaml`), and gate-3.9-w1 passed on the merged tree | [artifacts/T5/](artifacts/T5/), [E13] |

## Targets vs measured

| Target | Threshold | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- |
| Script lint clean | exit 0; 0 shellcheck and comment findings | exit 0; no findings | PASS | shell-scripts profile `lint` key | [E4] |
| Test lint clean | exit 0 | exit 0; no findings | PASS | test-harness profile `lint` key | [E4] |
| Doc lints clean | exit 0 | exit 0; 4 suites, 129 passed, 0 failed | PASS | `tests/run-all.sh --suite lint/frontmatter --suite lint/step-list --suite lint/symlinks --suite lint/upstream-lineage` | [E4] |
| Load budget kept | exit 0: new-feature start at most 45,000 bytes, implementation resume at most 55,000 | at review (head `707e71f`): new-feature start 41,371 bytes, implementation resume 54,947 bytes. At 5.4 (head `5aa7671`): 41,366 and 54,933 bytes; lint/workflow-load-size passes 14/14 | PASS | `tests/run-all.sh --suite lint/workflow-load-size` | [E4], [E12] |

## Journeys

| Journey | Result | Evidence (local path) |
| --- | --- | --- |
| JRN-001 Assumptions shown and standing | PASS (lint/assumptions-rule-docs, 16 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-002 Blocking list | PASS (lint/assumptions-rule-docs, 16 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-003 Breakdown shown, not quizzed | PASS (lint/breakdown-shown-docs, 13 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-004 One goal, one question | PASS (lint/one-goal-docs, 7 passed; lint/deeper-prompt-goal-docs, 5 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-005 Test ownership is the agent's | PASS (lint/breakdown-shown-docs, 13 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-006 No veto at sign-off or discovered work | PASS (lint/signoff-assumptions-docs, 8 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-007 Load budget holds | PASS (lint/workflow-load-size, 14 passed) | `artifacts/sign-off-5.4/toolchain.txt` |

Every journey is proven at the harness surface. No journey has a browser surface, so there is no browser suite and no `evidence-index.json`, and 3.13-3.14 record no gap.

Behaviour verification: this change is step text, templates and agent instructions, pinned by doc lints. Before the build, the five new suites failed 32 checks, each on an assertion. Their passing checks were shellcheck and guards for behaviour that must stay, such as the Size line in the breakdown shape and the 00.25 question with no veto [E3]. The end-state lens confirmed by hand that no veto wording is left under `.agents/` (`rg -i 'veto|keep these assumptions'` finds nothing) [E5]. Runtime behaviour was not exercised: no spec has yet run under the new asking rule. This spec's own Phase 0 and breakdown ran under the old rule, so its design log still holds a veto ask and a Breakdown quiz entry.

## Review outcome

- Review passes: 1 (rework 1 of 5) · Findings: 5 patched (F1 and F2 by T1's rework; F3 by T2's rework; F4 by T3's and T4's reworks; F5 applied directly in `c0ad447`), 1 sent to a proposal (F6, P2), 0 discovered work, 0 left open, 0 dismissed (design-log.md, 2026-11-30 Triage, review pass 1) [E5]
- Failed lenses: none · Follow-up review recommended: no (`followup_review_recommended: false`)
- Mini-review: three fails, each a readable-code R4 comment fix the orchestrator applied: T1 in wave 1 (`e44fde5`, a path pointer in the Assumed entry comment), T5 (`e4654cc`, a file name and step number in the report's Assumptions comment), and two in T2's rework (`8037872`, `.workflow/rules.md` named in the spec template's budget comments) [E11]
- PR quality (5.4): duplicate detection skipped; 0 orphaned exports; 0 complexity issues; seam conformance skipped; documentation conformance skipped; 1 finding in Payload bookkeeping (lineage and provenance wording out of date); commit hygiene skipped. The skipped checks were settled by the Phase 4 review · [pr-quality.md](artifacts/sign-off-5.4/pr-quality.md) [E6]
- Size budget: 5 of 10 tasks, 16 of 30 changed files (budget-check.sh at 5.4) · within [E9]

## Known gaps

- PR quality, payload bookkeeping (medium): `upstream-lineage.json:2673, 2686, 2688` (the two `task-waves.sh` entries) and `:1316, 1318` (`modules/task-breakdown.md`), and `PROVENANCE.md:161`, still describe the "quiz tables", a "stakeholder-approved parallel_with escape" and quizzing the user until the breakdown is approved. Both files are scaffold-only and not installed ([pr-quality.md § Payload bookkeeping](artifacts/sign-off-5.4/pr-quality.md#payload-bookkeeping)) [E6].
- This repo's `.workflow/rules.md:114` (Size budget) still says a breakdown over budget "is offered a split in the breakdown quiz". The standards lens named it (RS-4), but triage raised a proposal only for the glossary (P2, F6), and `rules.md` changes only at 5.3. Until P2 is applied, `.workflow/GLOSSARY.md:210` and `:218` say the same [E5].
- Triage gap (end-state lens, not_verifiable): whether agents follow the shown-and-stand rule and stop quizzing the breakdown in live sessions. The doc lints prove the wording only; agent behaviour evals are a non-goal.
- Triage gap (standards lens): the review-lesson sweep beyond the changed files.
- End-state lens, not_checked: JRN-001 expects no veto question anywhere under `.agents/`, but each suite checks only the files its task owns. The lens checked the rest by hand; no test pins it for later changes.
- End-state lens, not_checked: the preserved check "2.1 asks only an over-budget split and a hitl task" also passed on the old 2.1 text. The changed check "no longer asks about granularity, edges, merges or parallel_with" carries the proof.
- Standards lens, not_checked: the new One goal case asks the settled-design summary at the first ask, with no wait for the module audit (retrospective 00019 L2). The old "no round was needed" path did the same, so this is not new.
- Standards lens, not_checked: `VETO_ASK` is defined four times, with different regexes, across the new lint suites.
- Targets lens, not_checked: no profile has a serve or serve_ready key, so no build was started; no target needed one.
- typecheck, format and boundary have no command in any profile, so nothing covers them for this change.
- Workflow gap seen during wave 1 (work backlog 00023 B1, still open): `run-toolchain.sh` stops excluding a task's Phase 1 tests once that task is `done` in the spec checkout's `tasks.md` (`run-toolchain.sh:283`). T3, T1 and T2 each ran the suites of tasks merged before them without those tasks' changes, and failed. Each was fixed by merging the spec branch into the task branch (`fbd4ae1`, `e361721`, `3d27a64`) [E8].
- Process, during rework 1: the 600 s stall watchdog stopped the T1 and T2 rework agents twice each (23:26Z to 23:40Z). Their stop-audit toolchain runs were killed (`artifacts/T2/toolchain-digest.txt`: "stopped by SIGTERM while test ran") and recorded `interrupted`, so the orchestrator ran both toolchains itself; both passed [E10]. T5's record is also an interrupted run (Tool audit above) [E13].
- Process, during rework 1: T2's rework also renamed the design-log Breakdown shape in `assets/design-log.md`, which triage had given to T1. The merge of T2 (`692bc27`) kept T1's version and dropped T2's copy [E10].
- The implementation-resume load point is at 54,933 of 55,000 bytes at 5.4 [E12].
- Tests already failing at the implementation base (`baseline` status): none (5.4 record: `tests.baseline` empty; `artifacts/baseline/test-failures.txt` empty) [E1], [E7].

## Assumptions

- Which module owns the change: feature-workflow (conventions and step files) with the deeper-prompt skill's riding rule; no placement ADR. Why safe to assume: no new module or boundary.
- What still blocks: an answer that changes observable behaviour, acceptance criteria, scope or publication, or gates a hard-to-reverse action. Why safe to assume: the audit's list; it only adds named cases to the existing rule.
- When the deeper-prompt agreement and goal confirmation are merged: when the first round's frontier holds no decision question (every answer assumable), the deeper prompt and the settled-design summary are one question. Why safe to assume: it saves one ask; any decision question keeps today's separate summary.
- Whether test-to-task assignment is ever asked: never; test-to-task assignment, test file placement and shared test files are the agent's call, written as such in task-breakdown. Why safe to assume: already the practice at 2.5; this makes it explicit.
- Who decides parallel_with once the quiz is gone: the agent, from predicted-file overlap, shown in the breakdown; a shared test file is not an overlap that needs approval when the tasks touch disjoint cases. Why safe to assume: a reversible scheduling choice, shown in the update so the stakeholder can object.
- What 5.4 lists as the spec's assumptions: report.md gets an Assumptions section built from every design-log Assumed entry, each with its reason. Why safe to assume: the log is the complete store; the report section is additive.
- Which seam each slice's tests drive: the shipped Markdown each slice changes, driven by one doc lint suite per slice (T1 assumptions-rule-docs, T2 breakdown-shown-docs, T3 one-goal-docs, T4 deeper-prompt-goal-docs, T5 signoff-assumptions-docs). It catches a missing or reworded rule, but not whether agents follow it. Why safe to assume: an existing seam; the doc-lint pattern of 00022 and 00023.

## Deferred

None. (spec.md `deferred: []`.)

## Open items

None logged as discovered work in design-log.md. The pr-quality payload finding and the `.workflow/rules.md:114` wording are under Known gaps for the 5.5 ruling. pr-quality raised no expert-panel decision point.

## How to verify

1. `tests/run-all.sh --suite lint/assumptions-rule-docs --suite lint/breakdown-shown-docs --suite lint/one-goal-docs --suite lint/deeper-prompt-goal-docs --suite lint/signoff-assumptions-docs`: all five pass (16, 13, 7, 5 and 8 checks).
2. `tests/run-all.sh -v --suite lint/workflow-load-size`: passes; new-feature start prints at most 45,000 bytes and implementation resume at most 55,000.
3. `rg -n -i 'keep these assumptions|veto|breakdown quiz' .agents/`: prints nothing.
4. `tests/run-all.sh --junit test-results/harness.xml`: 5,141 passed, 0 failed, 94 suites.

## Evidence

- [E1] artifacts/sign-off-5.4/toolchain.txt and toolchain.json (whole harness, reused from gate-3.9-r1 on tree `33f0aaa`, classified from the JUnit report)
- [E2] artifacts/gate-3.9-w1/toolchain.txt and artifacts/gate-3.9-r1/toolchain.txt
- [E3] artifacts/phase-1-known-bad/record.md, harness.txt and harness.xml
- [E4] artifacts/review/pass-1/review-targets.yaml and targets/ (load-budget-kept-verbose.txt for the byte figures)
- [E5] artifacts/review/pass-1/review-standards.yaml and review-end-state.yaml; design-log.md, 2026-11-30 Triage, review pass 1
- [E6] artifacts/sign-off-5.4/pr-quality.md
- [E7] artifacts/baseline/toolchain.txt and test-failures.txt (empty)
- [E8] artifacts/T2/implementation-r1.yaml summary (T4's and T5's suites failing on T2's base); commits `fbd4ae1`, `e361721`, `3d27a64` (Merge spec branch into T3, T1, T2); `.agents/skills/feature-workflow/scripts/run-toolchain.sh:283`
- [E9] `.agents/skills/feature-workflow/scripts/budget-check.sh --spec-dir .workflow/specs/done/00024-fewer-stakeholder-asks` at 5.4: tasks 5 of 10, changed_files 16 of 30, over [], exit 0
- [E10] orchestrator session log `aa4157d5-283c-456b-bf86-bb8a201052d6.jsonl`: stall notices at 2026-11-30T23:26:25Z (T2 rework), 23:29:47Z (T1 rework), 23:37:33Z (T2 rework), 23:40:25Z (T1 rework); orchestrator toolchain runs finished 23:42:24Z (T2) and 23:46:21Z (T1); artifacts/T2/toolchain-digest.txt; artifacts/T1/implementation.yaml and T2/implementation.yaml (`evidence.suite`); merge commit `692bc27` message
- [E11] artifacts/T1/mini-review-r1.yaml, T2/mini-review.yaml and T5/mini-review.yaml (verdict fail, R4); commits `e44fde5`, `e4654cc`, `8037872`
- [E12] `tests/run-all.sh -v --suite lint/workflow-load-size` run for this report at `5aa7671`: "new-feature start: 41366 bytes (limit 45000)", "implementation resume: 54933 bytes (limit 55000)", passed=14
- [E13] artifacts/T5/toolchain.json and toolchain-digest.txt (test `interrupted`, no report at the worktree's `test-results/harness.xml`); artifacts/T5/audit.json (warning at 22:38:25Z: no worktree at `.workflow/.worktrees/s00024_t5`); artifacts/T5/implementation.yaml (`evidence.suite`)
