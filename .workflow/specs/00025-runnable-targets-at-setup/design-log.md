# Design log: Runnable targets at verification setup

Spec: [spec.md](spec.md)

## 2026-11-29 Origin: initiative 001-workflow-audit-fixes, slice S4

- Initiative: .workflow/initiatives/001-workflow-audit-fixes
- Slice: S4 Runnable targets at verification setup
- Binding decisions:
  - IQ1: Yes, these 6 (Recommended). (Question: "Split the audit into six slices, one spec each, built in order in one session: S1 honest test results (items 2, 3, 9), S2 test purpose and surface (items 4, 10), S3 fewer stakeholder asks (item 1), S4 runnable targets at verification setup (item 5), S5 evidence tied to its run (items 6, 7), S6 resumable close through publication (item 8)?")
  - IQ2: Shelve it (Recommended). (Audit item 12 is shelved as .workflow/deferred/agent-behaviour-evals.md.)

## 2026-11-29 Deeper prompt

**Ask:** Find unusable target measurements while the verification plan is written, not at final review.

**Goals:**
- At 1.1 every Targets command is exercised cheaply in the spec worktree: prerequisites, inputs, service readiness and output format.
- A baseline value is captured when possible and recorded with the target.
- A target that needs something the feature supplies records that dependency and gets its first check as soon as it exists.
- The independent final measurement at 4.3 stays.

**Downstream:** none known (initiative 001, D2)

**Tools and technologies:** no preference beyond the shell-scripts profile (initiative 001, D2)

**Gotchas:** none known beyond audit.md (initiative 001, D2)

**Not asked for:** Changing which targets a spec must have, or the harness-run lint target rule (.workflow/deferred/harness-run-lint-target.md).

**Original request:** "Use this as the basis for a journey, write out all the specs and run our implementation."

Revisions: first restatement.

Agreement: pending, asked in the first questioning ask

## 2026-11-29 Assumed: placement

- Step: 0.3.4
- Question: Which module owns the change?
- Answer taken: feature-workflow (verification-setup 1.1, verification-plan asset, implementation-waves) with the review-targets agent definition; no placement ADR.
- Why safe to assume: No new module or boundary.

## 2026-11-29 Assumed: failing preflight

- Step: 0.3.8
- Question: What happens when a target command fails its preflight?
- Answer taken: Fix the command at 1.1 and run it again; a target that still cannot run gets its reason in place of the command now, so the gap is visible before any build.
- Why safe to assume: Moves an existing outcome earlier; nothing new blocks.

## 2026-11-29 Assumed: baseline column

- Step: 0.3.8
- Question: Where does the baseline value go?
- Answer taken: A Baseline column in the Targets table, with the preflight output under artifacts/targets-preflight/.
- Why safe to assume: Additive column; the lens ignores it.

## 2026-11-29 Assumed: services claim

- Step: 0.3.8
- Question: review-targets.md says services are up from 3.9, but a reused 3.9 run starts none. Fix?
- Answer taken: The lens and the preflight start services through services_up themselves before serving.
- Why safe to assume: Fixes a doc-vs-code mismatch the map found; no behaviour removed.

## 2026-11-29 Questioning round 1

Asked in one combined chat round with the five other specs of initiative 001. Stakeholder's whole answer: "yes to all".

**Q0. Keep these assumptions?**

- Options: Keep them all · name a veto
- Recommended: Keep them all
- Answer: "yes to all"
- Offered for veto: placement; failing preflight; baseline column; services claim; vetoed: none

**Q1. Pass this deeper prompt on as written?**

- Options: Yes · Change it
- Recommended: Yes
- Answer: "yes to all"
- Decision: D1. The 2026-11-29 Deeper prompt is agreed.

**Q2. Who runs the target preflight at 1.1?**

- Options: A: review-targets agent in a preflight mode writing artifacts/targets-preflight/; a feature-dependent target gets its first check right after the providing task merges · B: the main session
- Recommended: A, because the lens already knows serve, measure and stop (codebase-map.md, review-targets start procedure)
- Answer: "yes to all"
- Decision: D2. A.

**Last round. If you take every recommendation, this is the settled design. Right?**

- Answer: "yes to all"
- Decision: D3. Settled design confirmed as one feature; written to spec.md at 0.3.19.

## 2026-11-29 Impact classification

| Part | Classification | Note |
| --- | --- | --- |
| Targets table | extend | Baseline and Depends on columns |
| review-targets agent | extend | preflight mode, starts services itself |
| launch header / resolve-launch | extend | mode: preflight for review-targets |
| 1.1 step | extend | preflight launch and fix loop |
| 3.16 wave merge | extend | first check of dependent targets |
| check-review-findings.sh | extend | accepts preflight result file |

## 2026-11-29 Assumed: linking a target to the work it waits for

- Step: 0.4.6
- Question: Module audit: a 1.1 Depends on cell cannot name a task id (tasks exist from 2.5, tasks.md forbids new keys). How is the dependency tracked?
- Answer taken: Depends on names what the feature supplies (a command, script or service), not a task id; 2.5 writes 'run the preflight for target <row>' into the acceptance criteria of the task that supplies it; 3.16 reruns the preflight for every row whose Depends on now exists.
- Why safe to assume: Keeps the decided behaviour (first check as soon as it exists) without a schema change; reversible text.

## 2026-11-29 Assumed: preflight file shape

- Step: 0.4.6
- Question: The checker needs a pass dir or field and accepts only pass, fail, not_measurable. How is the preflight file validated?
- Answer taken: check-review-findings.sh recognises the targets-preflight/ path as preflight, needs no pass number there, and accepts runnable, baseline, depends, not_runnable; a Codex task name s<NNN>_review_targets_preflight.
- Why safe to assume: Contained in the checker and launching table; 4.3 files are unchanged.

## 2026-11-29 Exit gate (0.6)

- 0.4.7: no conflict with the goal or the placement; the module audit's blocking notes are settled as Assumed entries above.
- Scope, system impact, data changes and testable objectives are clear: spec.md Non-goals and Open Questions, codebase-map.md Module audit, data-model.md, verification-plan.md End state and Journeys.
