# Design log: Done-task exclusion

Spec: [spec.md](spec.md)

## 2026-11-30 Origin: 00023-test-purpose-and-surface.md#B1

- Work item: 00023-test-purpose-and-surface.md#B1, started as the next feature at 00024's sign-off (5.5 ruling "Keep (1); start B1 next (Recommended)", carried out at 5.9)
- Origin spec and step: .workflow/specs/done/00023-test-purpose-and-surface, step 3.5
- Problem: `run-toolchain.sh` stops excluding a task's Phase 1 tests once that task is done, even on a sibling task branch cut before its merge, so the sibling's gate fails on tests whose fix it does not have (T3 and T4 failed on T2's suite in 00023; T1, T2 and T3 failed on T4's and T5's suites in 00024; each was worked around by merging the spec branch into the task branch and rerunning the toolchain).
- Evidence: report.md (the T3 and T4 gate failures) in .workflow/specs/done/00023-test-purpose-and-surface; `.agents/skills/feature-workflow/scripts/run-toolchain.sh:284`; report.md and retrospective-draft.md L1 in .workflow/specs/done/00024-fewer-stakeholder-asks.

## 2026-11-30 Capability reframe (0.3.2)

- The goal changes CAP-018 (Honest toolchain results: a gate's test result describes exactly what ran), so this spec keeps `CAP-018` instead of a new capability.
- Placement (0.3.3): every path falls under feature-workflow (`run-toolchain.sh`, the gate step files) with its tests in the tests module; no placement ADR.

## 2026-11-30 Deeper prompt

**What this changes:** a task's gate stops running another task's Phase 1 tests when that task is marked done but its merge is not in the branch being tested.

**Why:** in a parallel wave, the first task to merge makes every sibling's gate fail on tests whose fix the sibling branch does not hold, and each sibling then needs a manual merge and rerun (00023: T3, T4; 00024: T1, T2, T3).

**Ask:** make a gate's excluded tests follow what the tested branch actually contains, not only the status in `tasks.md`.

**Goals:**
- A sibling task's gate passes when its only failures are a done task's Phase 1 tests whose merge is not in the sibling branch, and records them as `expected`.
- Once the sibling branch does hold that merge, the done task's tests run and count.
- The 3.9 gate on the spec branch, where every done task's merge is present, runs every done task's tests as today.
- The harness proves each case.

**Downstream:** asked in the first questioning ask

**Tools and technologies:** asked in the first questioning ask

**Gotchas:** asked in the first questioning ask

**Not asked for:** limiting how many toolchain runs go at once (shelf item per-task-scoped-runs); keeping an earlier pass when a run is interrupted (retrospective 00024 L2).

**Original request:** "Start 00028" (the fix the stakeholder chose at 00024's sign-off: "Keep (1); start B1 next (Recommended)")

Agreement: pending, asked in the first questioning ask

## 2026-11-30 Assumed: report as expected

- Step: 0.3.8
- Question: How is a done task's skipped test reported on a branch that lacks its merge?
- Answer taken: as `expected`, the outcome an unfinished task's Phase 1 tests already get; no new outcome.
- Why safe to assume: reuses the existing TestOutcome; nothing new for readers of toolchain.json.

## 2026-11-30 Assumed: spec-branch gates unchanged

- Step: 0.3.8
- Question: Do the 3.9 and 5.4 gates on the spec branch change?
- Answer taken: no; every done task's head commit is in the spec branch's history after its merge, so its tests run as today.
- Why safe to assume: follows from the rule; the spec branch holds every merge.

## 2026-11-30 Shown: assumptions in Questioning round 1

- Shown in: the first questioning ask (report as expected; spec-branch gates unchanged), each with its reason; no objection.

## 2026-11-30 Questioning round 1

**Q1. Pass this deeper prompt on as written?**

- Answer: "Yes (Recommended)"
- Decision: D1. The 2026-11-30 Deeper prompt is agreed; Downstream "None", Tools and technologies "None", Gotchas "None".

**Q2. How should a gate tell whether a done task's change is already in the branch it tests?**

- Options: A: head commit ancestry (the done task's result-file `head_commit` must be in the tested branch's history, else its tests stay excluded; unknown head means excluded) · B: record the merge commit in the task record at 3.16 and check its ancestry · C: in a task branch, never run another task's Phase 1 tests
- Recommended: A, because it needs no new field and keeps a sibling's tests running once its merge is present
- Answer: "Head commit ancestry (Recommended)"
- Decision: D2. A.

**Last round. If you take every recommendation, this is the settled design. Right?**

- Answer: "Yes (Recommended)"
- Decision: D3. Settled design confirmed as one feature; written to spec.md at 0.3.19.

## 2026-11-30 Triage, review pass 1

| Finding | Source lens | Claim | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- |
| F1 | RC-1 | `project-setup/modules/profiles.md:24,27` say only unfinished tasks' tests are scoped out and reported `expected`; run-toolchain.sh now does the same for a done task whose head commit is not in the tested branch; repeats RL-003. | low | Quoted lines vs `cwd_holds_task_head` in run-toolchain.sh. Graded low: wording only; the script decides the outcome either way. | patch (wording, applied directly) |
| F2 | RC not_checked | The jq def `owned_by_unfinished_task` (run-toolchain.sh:676) now also matches a done-but-unmerged task's tests, so the name misstates its job (readable-code R1). | low | Quoted def and its three uses. | patch (rename, applied directly) |

Failed lenses: none
Gaps: the success signal in a live parallel wave (this spec has one task; the done_task_merge fixture stands in; the next multi-task wave confirms it, combined lens); run-toolchain.sh:49 and implementation-waves.md:169 still say "not yet done", accurate on the spec branch except for a done task with no usable head commit (combined lens, below the floor).
Outcome: clean, to sign-off
Patched directly: F1, F2 (3e0c52c)

## 2026-12-01 Sign-off: stakeholder approval (5.5)

- Offered for veto: none
- Approval: yes ("Approve both (Recommended)"); publication route shown: local merge into main, no push (gh not installed)
- PR description: approved as shown
- Proposals: all approved ("Approve all (Recommended)")
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none

## 2026-12-01 Retrospective notes

- A test fixture that marks a task `done` must now also write that task's result file with a `head_commit` in the checkout's history, or the task's tests are excluded and their failures read `expected`; `tests/scripts/run-toolchain.sh` and `tests/scripts/task-breakdown.sh` show the two-line form, see .workflow/decisions/retrospectives/00028-done-task-exclusion.md
