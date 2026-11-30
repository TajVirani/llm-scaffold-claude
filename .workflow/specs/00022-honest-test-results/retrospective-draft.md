---
spec: .workflow/specs/00022-honest-test-results
date: 2026-11-29
verdict: accepted-with-open-items
---
<!--
File: Template for .workflow/decisions/retrospectives/NNN-slug.md, one per shipped feature. Drafted by the `retrospective` skill as .workflow/specs/NNN-slug/retrospective-draft.md before the sign-off ask (5.5) and moved here at 5.7; a standalone run writes it here directly. No `status` field lives here. In a draft, each candidate lesson carries `proposed L<n>` where its destination goes.

How to fill it in:
  - Frontmatter: `spec` is the spec folder (.workflow/specs/NNN-slug). `verdict` is one of `accepted`, `accepted-with-open-items`, `rejected`, and matches the "Acceptance verdict" section. A gate that acts on the verdict reads this frontmatter, so keep both in sync. Add no other machine-read fields.
  - Replace each placeholder. If a section has nothing to record, write "None." so a reader knows it was considered.
  - Record observed facts, with a source reference (file:line, test output, report.md section). Leave time estimates out.
  - Every lesson names where it was recorded (Recorded in). Tier A writes (pitfalls.md, rules, profiles) go through the approved 5.7 step; write them with the stakeholder's agreement.
  - Delete this comment in the finished file.
-->

# Retrospective: Honest test results

## Summary

- Spec: `.workflow/specs/00022-honest-test-results/spec.md` (capabilities: CAP-018; a number is assigned when P1 is applied)
- Report: `.workflow/specs/00022-honest-test-results/report.md`
- Tasks: 4 done (T1 to T4), 0 split out (`tasks.md`)
- Evidence available: spec.md (with the uncommitted 5.4 Assumptions edit), verification-plan.md, report.md, tasks.md, design-log.md (triage passes 1 and 2), proposals.md (P1 to P3, all `proposed`), artifacts/ (phase-1-test-harness, phase-1-known-bad, T1 to T4 with result files, gate-3.9-w1 to w3 and r1, wording-p2, wording-p2-docs, review/pass-1 and pass-2, sign-off-5.4 with pr-quality.md), git `c7b004e..0fd991c` (32 commits; 20 files outside `.workflow/` changed, +1081 / -268), `.workflow/review-lessons.md`, `.workflow/decisions/pitfalls.md`, `.workflow/model-map.yaml`, previous retrospective 00019, and the orchestrator session log (`aa4157d5-283c-456b-bf86-bb8a201052d6.jsonl`, read for agent launches and result-file checker rejections).
- Evidence missing: no work-backlog list for this spec yet (`.workflow/specs/work-backlog/00022-honest-test-results.md` is written after 5.5); no `.workflow/deferred/` file has this spec as `origin_spec` (it only added a Later requests line to `browser-suite.md`, line 49); no browser evidence (no browser suite in this repo); no live 3.1 baseline capture (`artifacts/baseline/` does not exist, because this spec's 3.1 ran before T3 built it). Git range ends at `0fd991c`; the 5.4 files (report.md, proposals.md, pr-body.md, sign-off-5.4/) are not committed yet.

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | first log entry 2026-11-29; first commit 2026-11-29T13:33:51-05:00, last 2026-11-29T15:55:33-05:00; span 2 h 22 min (Phase 0 ran before the first commit, in one session with the five other specs of initiative 001: not recorded) |
| Waits | 6 answers recorded plus 0 deep dive exchanges at 5.5 draft time (all six came in one combined "yes to all" reply covering six specs, design-log.md Questioning round 1); minutes: not recorded |
| Agent launches | implementation 7 (Phase 1 build, T1 to T4, T1 and T3 rework 1), mini-review 6, integration 0, review lenses 6 (two passes of three); discovery: not recorded in files (the session log shows one retrieval and one module-audit launch for this spec, and three PR-quality launches at 5.4); result-file resumes: 2 (session log) |
| Harness runs | 10 run (9 pass, 1 fail), 1 reused (sign-off-5.4 from wording-p2-docs); Phase 1 skipped `test` |
| Findings by class | triage: 2 high, 2 medium, 2 low, 0 false, 0 unproven; routes: 6 patch (F1 to F3 by rework 1, F4 to F6 applied directly in d5a1f07), 0 decision needed, 0 discovered work, 0 proposal, 0 none; mini-review fails 2 (T1 round 1 and rework round, both one readable-code fix applied by the orchestrator) |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-018 success line: refuse reuse when selection or settings differ, cross-tree reuse only for `reuse_inert`, six JUnit outcomes, any nonzero exit fails with no report, harness proves each case | yes | report.md § Capabilities and § Journeys; `artifacts/wording-p2-docs/toolchain.txt` (5,015 passed, 0 failed, 83 suites); review-end-state pass 2 raised only F4 |
| Constraint: bash 3.2, jq and yq v4 only; yq reads the JUnit XML | yes | `artifacts/T2/implementation.yaml` evidence.green (suites run under /bin/bash 3.2.57); script and test lint targets pass (`artifacts/review/cycle-1/pass-2/review-targets.yaml`) |
| Constraint: `.agents/` never depends on `tests/` | yes | `run-toolchain.sh` names no `tests/` path (grep); review-standards raised nothing on it in either pass |
| Constraint: toolchain.json stays backward-readable, additive fields, top-level `status` keeps pass and fail | yes | data-model.md lines 25 and 28; `artifacts/sign-off-5.4/toolchain.json` carries `selection`, `reused_tree`, `reused_at` beside the old keys, `status: pass` |
| Constraint: known baseline failures never fail a task gate and surface as known gaps at 5.4 and 5.5 | yes | JRN-004 and JRN-006 (baseline exits 0, digest names it); JRN-009 (sign-off 5.4 text); report.md § Known gaps, baseline line |
| Success signal: a gate passes only when the tests it needs ran on this tree with this selection | partly | proven against fixture repositories (JRN-001 to JRN-006); this repo's own gates still have no `test_report`, so none of them can yet produce `expected` or `baseline` (report.md § Known gaps, P2) |
| End state 1: reuse refused when selectors, scoped, e2e or services_up differ; reused record names reused_from, reused_tree, reused_at | yes | JRN-001, JRN-002 |
| End state 2: cross-tree reuse only when every changed path matches `reuse_inert` | yes | JRN-003 |
| End state 3: with `test_report`, six outcomes, only empty, interrupted and fail fail the run | yes | JRN-004 |
| End state 4: no `test_report` means any nonzero exit is `fail`; `unscoped` never written | yes | JRN-005; `lint/honest-results-docs` finds no `unscoped` in feature-workflow, project-setup or project-standards. `.workflow/profiles/TEMPLATE.md` and `.workflow/deferred/per-task-scoped-runs.md` still describe it until P3 |
| End state 5: 3.1 records base failures in `artifacts/baseline/test-failures.txt`; 5.4 lists baseline outcomes | partly | script and step text do it (JRN-006, JRN-009); no live 3.1 capture has run (report.md § Behaviour verification) |
| End state 6: `tests/run-all.sh --junit` writes one testcase per suite, and the three profiles name it as `test_report` | partly | `--junit` built (JRN-007); the profiles name it only once P2 is applied (proposals.md P2 `proposed`; spec.md Assumptions line amended at 5.4) |
| End state 7: evidence-capture fixture writes only inside itself and exits non-zero on setup failure | yes | JRN-008 (`tests/hooks/evidence-capture-fixture.sh`, 6 passed) |
| JRN-001 to JRN-009 | yes | report.md § Journeys; red at the Phase 1 merge except JRN-008, which passed there by design because the fixture fix is Phase 1 test code (`artifacts/phase-1-known-bad/record.md`) |
| Target: script lint clean | yes | exit 0, 0 findings (`artifacts/review/cycle-1/pass-2/review-targets.yaml`) |
| Target: test lint clean | yes | exit 0 (same file) |
| Target: doc lints clean | yes | 129 passed, 0 failed (same file) |
| Target: report classification adds little time | no number | not measurable by design (verification-plan.md § Targets; design-log Assumed: no performance target) |

Built but not asked for: `run-toolchain.sh` refuses a `test_report` or `reuse_inert` still holding a `TODO:` placeholder, with exit 2 (`artifacts/T1/implementation-r1.yaml` tests_added). The rule that a failing test any task's `tests` selector names is never `baseline` came from review (F1). It is now in spec.md § Assumptions.

## Behavior verification

The journeys run `run-toolchain.sh` and `run-all.sh` against fixture repositories, using stub test commands that write real JUnit files and exit with chosen codes. The whole harness passed on the final tree: 5,015 tests in 83 suites (`artifacts/wording-p2-docs/toolchain.txt`). The 5.4 run reused that result under the new selection-aware reuse rule (`artifacts/sign-off-5.4/toolchain.json`: same tree, empty selection, `reused_from: wording-p2-docs`).

Not exercised in a live run:

- The 3.1 baseline capture. This spec's 3.1 ran before T3 wrote it.
- Outcome classification in this repo's own gates. No profile here declares `test_report` until P2.
- Agents following the new 3.1, 3.5, 3.9 and 5.4 wording (end-state lens, not_verifiable).

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| F1 (high): the 3.1 baseline is captured at impl_base_revision, which already holds the red Phase 1 tests, so a task's own red tests could pass its gates as `baseline` | review-end-state pass 1 RE-1 (scratch-worktree reproduction); design-log triage pass 1 | accept: patched in rework 1 (1f788fa run-toolchain.sh and tests, 4c8ae61 the 3.1 text); spec.md Assumptions now states the rule | - |
| F2 (high): implementation-gates.md:31, review-triage.md:152 and the post-implementation-audit.sh header still said `--reuse` skips `test` for comment and doc changes | review-standards pass 1 RS-1; repeats RL-003 | accept: patched in rework 1 (4c8ae61, 1f788fa); T3 added a negative lint for the old phrase | - |
| F3 (low): run-toolchain.sh:335 comment restated its line | review-standards pass 1 RS-2 | accept: deleted in rework 1 | - |
| F4 (medium): a `test_report` path that is not git-ignored changes the tree hash every run, so reuse never hits; the template and module did not say so | review-end-state pass 2 RE-1 | accept: wording patched in d5a1f07 | - |
| F5 (medium): implementation-waves.md:169 (3.9) said reuse needs only the same tree and commands | review-standards pass 2 RS-1 (lens graded high, triage medium); repeats RL-003; T3 had named this gap in its `considered_not_built` | accept: patched in d5a1f07 | - |
| F6 (low): `test_scoped_ran` was set while planning, before anything ran | review-standards pass 2 RS-2 | accept: renamed `test_scoped_planned` in d5a1f07 | - |
| This repo's profiles name no `test_report` or `reuse_inert`; `.workflow/profiles/TEMPLATE.md` and `.workflow/deferred/per-task-scoped-runs.md` still describe `unscoped` | triage pass 2 gaps; report.md § Known gaps | kept (proposed): settled by P2 and P3, ruled at 5.5 | proposals.md P2, P3 |
| The new step wording has not been followed in a live run | review-end-state not_verifiable, both passes | accept: the next spec's 3.1 baseline capture is the first live check | - |
| `--reuse-check` across differing services_up values cannot occur in this repo (both empty) | triage pass 1 gaps | accept: only a project that declares services_up can show it | - |
| Load-sensitive suites: hooks/codex-adapters died once in the Phase 1 parallel full run; scripts/next-spec-number failed two checks ("the branch's initiative.md is a loose object") in the wording-p2 run; both passed on the same tree straight after | `artifacts/phase-1-known-bad/record.md:6`; `artifacts/wording-p2/toolchain.txt:35-36,122`; design-log triage pass 2 note | kept (proposed, ruled at 5.5): next-spec-number is tracked nowhere; codex-adapters is named only as related work in `.workflow/deferred/concurrency-check-timing.md:40` | - (backlog line to be written at 5.5) |
| `run-toolchain.sh` is 511 code lines, over the 300-line complexity threshold | `artifacts/sign-off-5.4/pr-quality.md` § Complexity Issues | kept (proposed, ruled at 5.5): split into sourced helpers as pr-quality.md suggests | - (backlog line to be written at 5.5) |
| `tests/lib/common.sh:42` `xfail()` has no caller | `artifacts/sign-off-5.4/pr-quality.md` § Orphaned Code | accept: older than this spec, and this change did not touch it | - |
| `artifacts/T1/mini-review-r2.yaml` fails `check-task-result.sh` (`items[12].location: missing or not a string`, the `tool-covered` R4 item), yet T1 was merged | `check-task-result.sh` run at draft time, exit 1; session log 2026-11-29T20:27:15Z (checker piped into `head -3`, output not acted on) | fix now: add a `location` to that item | - |
| Browser gate skipped (3.10, 3.14) | spec.md § Known gaps | kept | [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md) |

## Previous-retrospective follow-through

From `.workflow/decisions/retrospectives/00019-deep-dive-discussion.md` § Action items:

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| L1: have `commit-workflow-data.sh` (and so `spec-worktree.sh create`) leave out, or warn about, uncommitted glossary hunks another in-flight spec's design log names | no evidence found | `commit-workflow-data.sh` has no glossary or in-flight check (grep); no commit has touched it since 2026-11-22 (`git log --since=2026-11-22`) |
| L2: in `questioning-loop.md` 0.3.19 "Last round", do not add the summary question while a module audit launched beside the round is still out | no evidence found | the Last round bullet (questioning-loop.md:83) has no such line; no commit has touched the file since 2026-11-22. In this spec, the module audit's notes became four Assumed entries at 0.4.6 after the settled design was confirmed (design-log.md, D5, then the 0.4.6 entries). One of them, "baseline capture", is where F1 came from. |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| L1: RL-003 (prose left stale after a script's behaviour changes) came back twice in this spec. F2 was graded high and touched files no task predicted (review-triage.md and the hook header). F5 was graded medium. Both cost review time: F2 needed a rework round, and F5 was patched directly after pass 2. The review lesson and the pitfall "Grep the modules for the old behaviour when a loop-back decision changes a script" are both already recorded, but they only act at Phase 4. Proposed: at 2.5, when a task changes what a script accepts, prints, reuses or exits with, the brief of the task that owns the prose includes a grep of `.agents/` (modules, SKILL.md, hook headers) for the old behaviour. It also adds a negative doc lint for the old wording, the way T3's rework did (`tests/lint/honest-results-docs.sh`). | skill change (feature-workflow 2.5 task briefs) | proposed L1: action item. RL-003 already present; pitfall already present |
| L2: T3 knowingly left the 3.9 reuse wording stale. Its reason was that the implementation-resume load point had 4 bytes left under its 55,000-byte limit (`artifacts/T3/implementation-r1.yaml` considered_not_built). That gap became F5. The fix fit under the limit by trimming two phrases in the same paragraph (d5a1f07; `lint/workflow-load-size` passes). A size limit is a reason to trim or to return discovered work, never a reason to leave a behaviour description wrong. | checklist line (judgement): agent-docs profile Mini-review checklist | proposed L2: action item (a 5.3 proposal in a later feature) |
| L3: a result file that fails `check-task-result.sh` was merged. At 3.7 the T1 rework mini-review's check was piped into `head -3`, followed by `;`. It printed `items[12].location: missing or not a string`, and T1 was merged at 3.16 anyway (session log 2026-11-29T20:27:15Z to 20:30:29Z). This is the same failure as the pitfall "Never pipe a gate checker into head inside a && chain" (003), which says "Prevented by: none yet". Proposed tool rule: the 3.16 merge gate (`check-merge-artifacts.sh` or a sibling check) runs `check-task-result.sh` on the task's newest implementation and mini-review files, and refuses the merge when either one fails. | tool rule (mechanical) | proposed L3: action item; pitfall already present |
| L4: mismatched result-file vocabulary caused three checker rejections and two resumes (session log). (a) The T2 implementation wrote `tool-covered` in `self_review`, which the checker allows only in mini-review items. The T1 and Phase 1 files work around this by writing `pass` with a note that says "tool-covered", because `readable-code.md:58` says to mark R4 `tool-covered`. (b) The T2 mini-review put `fixes` on items that did not fail. (c) The T1 rework mini-review left out `location` on a `tool-covered` item; `profile-mini-review.md:87` describes `location` only for pass and fail. Proposed: say in `profile-mini-review.md` that every item needs a `location` (for `tool-covered`, the covering command) and that `fixes` goes only on a failing R item. Say in `readable-code.md` that `tool-covered` is a mini-review verdict, and that `self_review` uses `pass`. | skill change (agent definitions and references) | proposed L4: action item |
| L5: `task_review: pr` in `.workflow/rules.md:127` has never produced a task PR on this machine. `gh` is not installed, and "gh not installed" is in the design logs of 001, 003, 005, 008, 00014, 00016, 00017, 00019 and this spec (design-log.md, Merge route). The 00015 retrospective raised it as an open question. Proposed: set `task_review: local`, or install `gh`, so the setting matches what happens. | rule | proposed L5: action item (a 5.3 proposal in a later feature, or applied by a human) |

## Pitfalls

| Failure observed | Where | Prevented by | pitfalls.md entry |
| --- | --- | --- | --- |
| L6: two suites failed full parallel harness runs under load and passed on the same tree straight after. hooks/codex-adapters died with no RESULT line (Phase 1 known-bad run); it has done this before, in 001 and 004. scripts/next-spec-number failed two fixture checks ("the branch's initiative.md is a loose object") in the wording-p2 run; this is new. After this spec, a nonzero test exit is never downgraded, so a flaky suite fails the gate and someone has to rerun it by hand. Proposed title: "Track a suite that fails only under load the first time it fails a full run". | `tests/hooks/codex-adapters.sh`, `tests/scripts/next-spec-number.sh`; 3.9 gates and 5.4 | none yet (codex-adapters is named only as related work in `.workflow/deferred/concurrency-check-timing.md:40`; next-spec-number is tracked nowhere) | proposed L6: new entry |
| A gate checker's failure was piped into `head` and not acted on, so a failing result file was merged (L3) | 3.7/3.16, `artifacts/T1/mini-review-r2.yaml` | none yet | already present ("Never pipe a gate checker into head inside a && chain") |
| Prose left stale after a script's behaviour changed (F2, F5; L1) | feature-workflow modules, hook header | none yet | already present ("Grep the modules for the old behaviour when a loop-back decision changes a script") |

## Feature notes

- L7: the run-toolchain suite went from 132 checks taking 96 to 156 s (full runs in specs 00015 to 00019) to 177 checks taking 216 to 397 s in this spec's full runs. It is now the second slowest suite, after scripts/install-upgrade (`artifacts/gate-3.9-*/toolchain.txt`, `artifacts/phase-1-known-bad/harness.txt`). `run-toolchain.sh` itself is 511 code lines (pr-quality.md). Speeding up suites was a non-goal of this spec (audit item 11, `chore/trim-tests`), so that work should count this suite. (design-log.md, proposed L7: a 2026-11-29 Retrospective notes section)

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| L8: implementation | claude opus | 7 launches. The Phase 1 build and T1 to T4 each finished in one launch, and the T1 and T3 reworks each converged in one launch (T3 needed one fix round after the stop audit, to put back a clause that `lint/review-escalation-docs` pins). T1 correctly returned `blocks-this-task` discovered work for four pre-spec assertions that pinned folder-name reuse order, instead of changing them silently. T2 wrote `tool-covered` in `self_review` and needed one resume. T3 left a known wording gap in `considered_not_built` that became F5. | none (proposed L8) |
| L9: profile-mini-review | claude haiku | 6 reviews. T1 round 1 caught an opaque name (`chg`), and the rework round caught a copied SC2016 reason that named the wrong jq variable; the orchestrator applied both fixes without a fix round. Two result files failed their shape check: T2 put `fixes` on items that did not fail (one resume), and the T1 rework review left out a `location` (still failing at draft time). This is the third spec in a row with mini-review shape failures (009, 00015). | none; the shape fix is L4 (proposed L9) |
| L10: review-end-state | claude opus | Pass 1 found F1, the high finding that would have let a task's red Phase 1 tests pass its gates, and proved it in a scratch worktree. Pass 2 found F4 (the report path must be git-ignored). | none (proposed L10) |
| L11: review-standards | claude opus | Pass 1 found F2 (high) and named RL-003. Pass 2 found F5, which triage downgraded from high to medium because it was wording only, and the script refuses the reuse either way. Both passes found one readable-code low (F3, F6). | none (proposed L11) |

## Action items

Lessons stay proposed until the 5.5 ask; each becomes an action item only if approved there.

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| Fix now: add a `location` to `items[12]` (R4, `tool-covered`) of `artifacts/T1/mini-review-r2.yaml` so it passes `check-task-result.sh` | orchestrator (5.7) | no |
| L1 (proposed): 2.5 task briefs grep `.agents/` for prose that describes a script behaviour the spec changes, and add a negative doc lint for the old wording | scaffold maintainer | yes |
| L2 (proposed): agent-docs profile Mini-review checklist line: a size limit never excuses leaving a behaviour description stale; trim or return discovered work | scaffold maintainer (5.3 proposal in a later feature) | yes |
| L3 (proposed): the 3.16 merge gate runs `check-task-result.sh` on the task's newest result files and refuses the merge on failure | scaffold maintainer | yes |
| L4 (proposed): align `profile-mini-review.md` (location on every item; `fixes` only on a failing R item) and `readable-code.md` (`tool-covered` is mini-review only) with `check-task-result.sh` | scaffold maintainer | yes |
| L5 (proposed): set `task_review: local` in `.workflow/rules.md`, or install `gh` | stakeholder | yes |

## Acceptance verdict

`accepted-with-open-items` (machine verdict, draft).

- All four tasks are `done` (`tasks.md`).
- All six triage findings are patched, with none left open (design-log.md, triage passes 1 and 2).
- The capability's success line, the four constraints, JRN-001 to JRN-009 and the three measurable targets are met.

Three items are only partly met:

- The success signal and end state 6 wait on P2: this repo's own profiles adopt `test_report` and `reuse_inert` only through P2. spec.md's amended Assumptions line already ties the profile part to that proposal.
- End state 5 waits on a live run: the 3.1 baseline capture has not run in a live spec.

These are named and tracked: P2 and P3 in proposals.md, and the live run in report.md § Known gaps. So the verdict is accepted with open items, not rejected.

## Open questions

- If P2 is rejected at 5.5, end state 6 ("the three profiles name it as `test_report`") becomes "no". It would then need amending in verification-plan.md, or a stakeholder decision, before this verdict holds.
- Should the load-sensitive suites (L6) get one backlog line or a deferred item? Neither suite is fixed by this spec, and after this spec a flaky suite fails a gate instead of being downgraded.
