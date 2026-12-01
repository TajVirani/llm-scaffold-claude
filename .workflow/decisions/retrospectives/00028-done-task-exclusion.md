---
spec: .workflow/specs/done/00028-done-task-exclusion
date: 2026-12-01
verdict: accepted-with-open-items
---

# Retrospective: Done-task exclusion

## Summary

- Spec: `.workflow/specs/done/00028-done-task-exclusion/spec.md` (capability CAP-018, changed; light path, one task)
- Report: `.workflow/specs/done/00028-done-task-exclusion/report.md` (head `9ba3591`)
- Tasks: 1 done (T1), 0 split out (`tasks.md`)
- History: started at 00024's 5.9 from work backlog 00023 B1. Phase 0 settled in one questioning round (deeper prompt agreed, D2 head-commit ancestry, design confirmed), with two Assumed entries shown in that ask. One wave of one task: mini-review round 1 failed two items, one fix round (`6e05bb4`), round 2 passed; merged `60a5cc9`. One combined review pass: F1 and F2 patched directly (`3e0c52c`), outcome clean. The 5.5 ask approved the work, the PR description, P1 and every lesson as drafted, with no concerns; P1 (the CAP-018 row) was applied at 5.3.
- Evidence available: spec.md, tasks.md, tasks/T01-done-task-exclusion.md, design-log.md (Origin, Capability reframe, Deeper prompt, two Assumed entries, Shown, Questioning round 1, Triage review pass 1, Sign-off), proposals.md (P1 `approved`), codebase-map.md, report.md, pr-body.md, artifacts/ (baseline, T1 with implementation.yaml, mini-review-r1.yaml and mini-review.yaml, gate-3.9-w1, wording-p1, review/pass-1/review-combined.yaml, sign-off-5.4 with pr-quality.md), git `ab69497..9ba3591` (9 commits; 6 files, +171 / -20 under `.agents/` and `tests/`; budget-check counts 4 changed files), `.workflow/review-lessons.md`, `.workflow/decisions/pitfalls.md`, `.workflow/model-map.yaml`, the previous retrospective 00024.
- Evidence missing: verification-plan.md not produced (light path); no work backlog file for this spec and no `.workflow/deferred/` file with this spec as `origin_spec`; no browser evidence (no journeys); session logs not read.

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | first log entry 2026-11-30; first commit `6019382` 2026-11-30T21:19:27-05:00, last `9ba3591` 2026-11-30T21:57:21-05:00; span 38 min |
| Waits | 6 answers recorded (Questioning round 1: Q1 with three deeper-prompt questions answered "None", Q2, last round) and 3 at the 5.5 ask; minutes: not recorded |
| Agent launches | implementation 1 result file (one launch plus one fix round, which rewrote it); mini-review 2; integration 0; review lenses 1 (review-combined); discovery: 1 retrieval |
| Harness runs | 4 run (4 pass: baseline 94 suites, T1 scoped to 46 suites, gate-3.9-w1, wording-p1), 1 reused (sign-off-5.4 from wording-p1); each evidence dir keeps only its newest run, so this is a floor |
| Findings by class | triage: 0 high, 0 medium, 2 low, 0 false, 0 unproven; routes: 2 patch, 0 decision needed, 0 discovered work, 0 proposal, 0 none. Mini-review fails: 1 (round 1, items 3 and 9). pr-quality at 5.4: 1 finding, already work backlog 00022 B2 |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-018 success: a done task's tests stay excluded (`expected`) while its head commit is not an ancestor of HEAD or is unknown, run once it is; spec-branch gates unchanged; the harness proves each case | yes | `tests/scripts/run-toolchain.sh` `done_task_merge` (9 tests added, `artifacts/T1/implementation.yaml`); review-combined checked list; report.md Tests: 5,150 passed, 0 failed, 94 suites |
| Constraint: bash 3.2, git, jq and yq only | yes | review-combined ran the suite with /bin/bash 3.2.57 first on PATH: 186 passed |
| Constraint: no new task-record field (D2) | yes | head commit read from the existing result file; `tasks.md` schema unchanged (review-combined checked list) |
| Constraint: toolchain.json backward-readable, no new outcome | yes | the exclusion shows in `selection.excluded`; outcomes unchanged (review-combined checked list) |
| Success signal: a sibling whose sibling merged passes its gate without merging the spec branch first | partly | proven by fixture only; no live parallel wave ran (review-combined not_verifiable) |
| Assumptions: report as expected; spec-branch gates unchanged | yes | both hold in the diff (review-combined checked list) |

Built but not asked for: exit 2 on a done task's unreadable result file (the mini-review round 1 fix); result files added to done-task fixtures in `tests/scripts/task-breakdown.sh`, outside the predicted files.

## Behavior verification

The change is script logic plus wording, proven by the harness: the `done_task_merge` fixture builds a spec with a done task merged on another branch and runs the real `run-toolchain.sh` from a sibling worktree before and after the merge, and from the spec checkout. Not exercised in a live parallel wave: this spec has one task.

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| F1 (low): `project-setup/modules/profiles.md:24,27` still said only unfinished tasks' tests are excluded and reported `expected`; repeats RL-003 | review-combined RC-1 (high, set low at triage) | accept: patched directly (`3e0c52c`) | - |
| F2 (low): jq def `owned_by_unfinished_task` misnamed its job | review-combined not_checked | accept: renamed `owned_by_excluded_task` (`3e0c52c`) | - |
| A yq failure on a done task's result file was swallowed into exclusion; a new function had no usage line | `artifacts/T1/mini-review-r1.yaml` items 3 and 9 | accept: fixed in the fix round (`6e05bb4`), round 2 passed | - |
| Success signal not seen in a live parallel wave | review-combined not_verifiable | accept: the fixture stands in; see Open questions | - |
| `run-toolchain.sh:49` and `implementation-waves.md:169` still say "not yet done" | review-combined not_checked (below the floor) | accept: accurate on the spec branch except for a done task with no usable head commit | - |
| A non-string or unknown `head_commit` excludes the done task's tests, even in the spec checkout | `artifacts/T1/mini-review.yaml` not_checked; review-combined checked list | accept: intended (spec.md CAP-018 "or is unknown") | - |
| `run-toolchain.sh` at 533 code lines against 300 | `artifacts/sign-off-5.4/pr-quality.md` § Complexity | kept: already work backlog 00022 B2 | `.workflow/specs/work-backlog/00022-honest-test-results.md` B2 |

## Previous-retrospective follow-through

From `.workflow/decisions/retrospectives/00024-fewer-stakeholder-asks.md` § Action items:

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| L1: keep a done task's Phase 1 tests excluded on a branch that lacks its merge (00023 B1) | yes | this spec: `77940b8`, `6e05bb4`, merged `60a5cc9`; `cwd_holds_task_head` in `run-toolchain.sh` |
| L2: keep a pass or fail record when a later run of the same tree is interrupted; 3.16 refuses a task whose newest record is `interrupted` | no evidence found | `run-toolchain.sh` still writes an `interrupted` record in `stop_on_signal`; `implementation-waves.md` has no such refusal |
| L3: rework briefs leave files triage gave another rework out of the done check | no evidence found | no such line under `.agents/skills/feature-workflow/` |
| L5: 2.5 predicts codebase-map rows that state removed behaviour; a removal spec's Phase 1 adds a repo-wide negative lint | no evidence found | `modules/task-breakdown.md` has no such line; the same family recurred here as F1 (L1 below) |
| L6: `check-comments.sh` covers HTML comments in installed assets; R4 says whether step numbers count | no evidence found | `check-comments.sh` has no HTML-comment handling; `readable-code.md` does not mention step numbers |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| L1: RL-003 recurred (F1). The task brief named only the three wording spots codebase-map.md listed; the implementer saw the other stale lines (`profiles.md`, `implementation-waves.md`, `assets/tasks.md`) and left them in `considered_not_built` as "true on the spec branch"; the review then flagged `profiles.md`. Phase 0 should grep `.agents/` for the phrase that states the behaviour being changed (here "unfinished tasks", "not yet done") and list every hit in codebase-map.md, so 2.5 predicts them. Same family as pitfall "Grep the modules for the old behaviour when a loop-back decision changes a script", 00022 L1, 00023 L4 and 00024 L4/L5. | skill change (feature-workflow 0.4 codebase map and 2.5) | Action items, L1, together with 00024 L5 |

Approved as drafted at 5.5 ("Record as drafted (Recommended)"); no concerns were raised.

## Pitfalls

None. The swallowed yq failure was caught by the shell-scripts checklist item that exists for it.

## Feature notes

- L2: a test fixture that marks a task `done` must now also write that task's result file with a `head_commit` in the checkout's history, or the task's tests are excluded and their failures read `expected`; `tests/scripts/run-toolchain.sh` and `tests/scripts/task-breakdown.sh` show the two-line form. Recorded in `.workflow/specs/done/00028-done-task-exclusion/design-log.md`, "2026-12-01 Retrospective notes".

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| L3: implementation | claude opus | 1 launch plus 1 fix round; no `profile-wrong` or `blocked`. Round 1 swallowed a yq failure behind a fallback and missed a usage line (mini-review items 3 and 9); the fix round added a test for exit 2. It updated done-task fixtures outside the predicted files and said so, and named the stale wording it left in `considered_not_built`, which became F1. | none; recorded in `.workflow/model-map.yaml` implementation.observations |
| L4: profile-mini-review | claude haiku | 2 reviews. Round 1 failed items 3 and 9 with a scratch-worktree probe reproducing the swallowed failure and exact fix text; round 2 passed. Its not_checked line said `toolchain.json` predated the fix round, but T1's run is at 02:33:17Z, after `6e05bb4` (02:31:53Z), on tree `734d3811`, the tree gate-3.9-w1 ran on after the merge. | none; recorded in `.workflow/model-map.yaml` profile-mini-review.observations |
| L5: review-combined | claude opus | 1 finding, RC-1, matched to RL-003 and the retrospective pattern, graded high and set low at triage; its fix sweep named the jq def that became F2. It proved the bash 3.2 constraint with a /bin/bash 3.2.57 run. | none; recorded in `.workflow/model-map.yaml` review-combined.observations |

## Action items

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| L1: Phase 0 greps `.agents/` for the phrase stating the behaviour a script change alters and lists every hit in codebase-map.md, so 2.5 predicts it (with 00024 L5) | scaffold maintainer | yes |

## Acceptance verdict

`accepted-with-open-items`. The machine verdict and the stakeholder's decision agree: the stakeholder approved the work at the 5.5 ask (design-log.md, 2026-12-01 Sign-off entry: "Approval: yes"). T1 is `done`; the CAP-018 success line, the three constraints and both assumptions are met (report.md; review-combined checked list). No blocking finding is open: F1 and F2 are patched. Open: the success signal is proven only by fixture until a live parallel wave runs; `run-toolchain.sh` size stays on work backlog 00022 B2.

## Open questions

- Who confirms the success signal on the next multi-task wave: that a sibling's stop audit passes without merging the spec branch first, and that the done task's tests count once it does? (review-combined not_verifiable)
