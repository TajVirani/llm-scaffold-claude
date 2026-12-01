# Design log: Fewer stakeholder asks

Spec: [spec.md](spec.md)

## 2026-11-29 Origin: initiative 001-workflow-audit-fixes, slice S3

- Initiative: .workflow/initiatives/001-workflow-audit-fixes
- Slice: S3 Fewer stakeholder asks
- Binding decisions:
  - IQ1: Yes, these 6 (Recommended). (Question: "Split the audit into six slices, one spec each, built in order in one session: S1 honest test results (items 2, 3, 9), S2 test purpose and surface (items 4, 10), S3 fewer stakeholder asks (item 1), S4 runnable targets at verification setup (item 5), S5 evidence tied to its run (items 6, 7), S6 resumable close through publication (item 8)?")
  - IQ2: Shelve it (Recommended). (Audit item 12 is shelved as .workflow/deferred/agent-behaviour-evals.md.)

## 2026-11-29 Deeper prompt

**Ask:** Spend the stakeholder's time only on decisions that change what they will see: routine assumptions are shown with reasons and stand unless they object, and one clear goal is confirmed once.

**Goals:**
- No "Keep these assumptions?" question: new assumptions are listed with reasons in the next update and stand unless the stakeholder objects.
- Test-to-task assignment, test file placement and shared test files are always the agent's call.
- When discovery yields one unambiguous goal, deeper-prompt agreement and goal confirmation are one decision.
- Questions remain whenever an answer changes observable behaviour, acceptance criteria, scope or publication.
- The new-feature start path stays within the 45,000-byte load budget (ADR-0004).

**Downstream:** none known (initiative 001, D2)

**Tools and technologies:** no preference beyond the shell-scripts profile (initiative 001, D2)

**Gotchas:** none known beyond audit.md (initiative 001, D2)

**Not asked for:** Agent behaviour evals (shelved in .workflow/deferred/agent-behaviour-evals.md).

**Original request:** "Use this as the basis for a journey, write out all the specs and run our implementation."

Revisions: first restatement.

Agreement: pending, asked in the first questioning ask

## 2026-11-29 Assumed: placement

- Step: 0.3.4
- Question: Which module owns the change?
- Answer taken: feature-workflow (conventions and step files) with the deeper-prompt skill's riding rule; no placement ADR.
- Why safe to assume: No new module or boundary.

## 2026-11-29 Assumed: blocking test wording

- Step: 0.3.8
- Question: What still blocks?
- Answer taken: An answer that changes observable behaviour, acceptance criteria, scope or publication, or gates a hard-to-reverse action.
- Why safe to assume: The audit's list; it only adds named cases to the existing rule.

## 2026-11-29 Assumed: one-goal merge

- Step: 0.3.8
- Question: When are the deeper-prompt agreement and goal confirmation merged?
- Answer taken: When the first round's frontier holds no decision question (every answer assumable), the deeper prompt and the settled-design summary are one question.
- Why safe to assume: Saves one ask; any decision question keeps today's separate summary.

## 2026-11-29 Assumed: test ownership rule

- Step: 0.3.8
- Question: Is test-to-task assignment ever asked?
- Answer taken: Never: test-to-task assignment, test file placement and shared test files are the agent's call, written as such in task-breakdown.
- Why safe to assume: Already the practice at 2.5; this makes it explicit.

## 2026-11-29 Questioning round 1

Asked in one combined chat round with the five other specs of initiative 001. Stakeholder's whole answer: "yes to all".

**Q0. Keep these assumptions?**

- Options: Keep them all · name a veto
- Recommended: Keep them all
- Answer: "yes to all"
- Offered for veto: placement; blocking test wording; one-goal merge; test ownership rule; vetoed: none

**Q1. Pass this deeper prompt on as written?**

- Options: Yes · Change it
- Recommended: Yes
- Answer: "yes to all"
- Decision: D1. The 2026-11-29 Deeper prompt is agreed.

**Q2. Drop the breakdown quiz?**

- Options: A: show the breakdown with its choices in the update and let it stand; ask only an over-budget split or a hitl task · B: keep the quiz
- Recommended: A
- Answer: "yes to all"
- Decision: D2. A.

**Last round. If you take every recommendation, this is the settled design. Right?**

- Answer: "yes to all"
- Decision: D3. Settled design confirmed as one feature; written to spec.md at 0.3.19.

## 2026-11-29 Impact classification

| Part | Classification | Note |
| --- | --- | --- |
| asking rule (conventions.md) | refactor | shown-and-stand replaces the veto ask; blocking list extended |
| Assumed entry shape | extend | Shown line replaces Offered for veto |
| breakdown quiz (2.1, 1.2) | refactor | becomes a shown breakdown; asks only split or hitl |
| questioning loop first round / 0.3.19 | extend | one-goal merge |
| sign-off 5.5 and discovered-work 00.25 | refactor | drop the veto question; list assumptions in the report |
| deeper-prompt skill | extend | riding rule mentions the one-goal merge |
| doc lints (stakeholder-asks-docs, light-path-defaults) | refactor | pin the new rules |

## 2026-11-29 Assumed: parallel_with approval

- Step: 0.4.6
- Question: Module audit: parallel_with is listed only after the stakeholder approves it. With the quiz gone, who decides?
- Answer taken: The agent decides parallel_with from predicted-file overlap and shows it in the breakdown; a shared test file is not an overlap that needs approval when the tasks touch disjoint cases.
- Why safe to assume: Reversible scheduling choice; shown in the update so the stakeholder can object.

## 2026-11-29 Assumed: one store for assumptions at sign-off

- Step: 0.4.6
- Question: Assumptions live in spec.md (0.3.19) and design-log Assumed entries (later). What does 5.4 list?
- Answer taken: report.md gets an Assumptions section built from every design-log Assumed entry, each with its reason.
- Why safe to assume: The log is the complete store; additive report section.

## 2026-11-29 Exit gate (0.6)

- 0.4.7: no conflict with the goal or the placement; the module audit's blocking notes are settled as Assumed entries above.
- Scope, system impact, data changes and testable objectives are clear: spec.md Non-goals and Open Questions, codebase-map.md Module audit, data-model.md, verification-plan.md End state and Journeys.

## 2026-11-30 Assumed: interfaces under test

- Step: 2.3 (picked before the breakdown quiz, during 1.2)
- Question: Which seam does each slice's tests drive?
- Answer taken: the shipped Markdown each slice changes, driven by one doc lint suite per slice (T1 assumptions-rule-docs, T2 breakdown-shown-docs, T3 one-goal-docs, T4 deeper-prompt-goal-docs, T5 signoff-assumptions-docs); catches a missing or reworded rule, misses whether agents follow it (review-end-state judges that).
- Why safe to assume: existing seam; the doc-lint pattern of 00022 and 00023.

## 2026-11-30 Breakdown quiz

- Draft: T1 assumptions shown and standing (conventions.md, assets/design-log.md; JRN-001, JRN-002); T2 breakdown shown, not quizzed, and test ownership (task-breakdown.md, verification-setup.md, and tests/lint/size-budget-docs.sh, which pins the old quiz wording; JRN-003, JRN-005); T3 one goal, one question (questioning-loop.md; JRN-004); T4 deeper-prompt skill (JRN-004); T5 no veto at sign-off and discovered work, Assumptions list in the report (sign-off.md, discovered-work.md, assets/report.md; JRN-006). All wave 1, no overlaps.
- Offered for veto: Assumed: interfaces under test; vetoed: none ("Keep them (Recommended)")
- Answer: "Approve (Recommended)"
- 2.2: every slice specifiable from spec.md, design-log.md and verification-plan.md.
- Size: 5 of 10 tasks, about 10 of 30 non-test files predicted; within.

## 2026-11-30 Triage, review pass 1

| Finding | Source lens | Claim | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- |
| F1 | RE-1, RS-3 | 2.1 and 1.2 now log a Breakdown entry, but `assets/design-log.md` still has only the "Breakdown quiz" shape, whose lines (Asked at, Slices approved, Decision as approved) record an approval that no longer happens. | medium | `assets/design-log.md:178` vs task-breakdown 2.1 and verification-setup 1.2 after T2; data-model promised the Breakdown entry. Agents logging a breakdown follow a shape for a quiz. | patch (rework, T1) |
| F2 | RS-2 | The `Shown:` line is added to an Assumed entry written earlier, against the template's "Append only. Never edit or delete an earlier entry."; following the template instead leaves no assumption marked shown. | medium | `assets/design-log.md` header rule vs the Assumed comment (line 88). Smallest fix in the spec's intent: the update that shows assumptions appends one Shown entry naming them, and the Assumed shape points to that entry instead of gaining a line later. | patch (rework, T1) |
| F3 | RE-2, RS-4 | Text naming the removed breakdown quiz and stakeholder-approved parallel_with remains in files no task predicted: `assets/spec.md:12,36`, `assets/work-backlog.md:5,11`, `assets/tasks.md:17,91`, `modules/discovered-work.md:19,128,155`, `modules/implementation-waves.md:99`, `project-setup/assets/docs/rules.md:54`, and the headers and labels of `scripts/task-waves.sh` and `scripts/budget-check.sh`; repeats retrospective 00023 L4 and RL-003. | medium | The end-state lens's search at HEAD lists each line; verification-plan End state: "breakdown quiz" no longer names an ask. | patch (rework, T2, for the Markdown; the two script headers applied directly, F5) |
| F4 | RS-1 | The one-goal merge rule is restated in questioning-loop Entry and in deeper-prompt SKILL.md besides 0.3.19, and the new lints require the copies; repeats RL-008. | medium | Quoted lines; RL-008 (one home per rule). Graded medium: today the copies agree; a later edit to one would drift. Fix: Entry and the skill point to 0.3.19 by name, and the two lints check the pointer instead of the copy. | patch (rework, T3 for the loop and one-goal-docs; T4 for the skill and deeper-prompt-goal-docs) |
| F5 | RE-2 | The headers of `scripts/task-waves.sh` and `scripts/budget-check.sh` describe the breakdown quiz and approved parallel_with. | low | Quoted header lines. Comment and label wording only. | patch (comment, applied directly) |
| F6 | RE-2 | GLOSSARY.md:210 and :218 (Size budget) say a split is offered "in the breakdown quiz". | low | Quoted lines; the split is still asked (spec constraint), only the quiz is gone. The glossary is Tier A. | proposal P2 |

Failed lenses: none
Gaps: the lenses' not_checked and not_verifiable lines (whether agents follow the new asking rule in a live run, end-state lens; the review-lesson sweep beyond the changed files, standards lens).
Outcome: rework 1 of 5
Patched directly: F5 (c0ad447)

## 2026-11-30 Sign-off: stakeholder approval (5.5)

- Offered for veto: none (the breakdown quiz offered the 2.3 seams; no assumption since)
- Approval: yes ("Approve both (Recommended)"); publication route shown: local merge into main, no push (gh not installed)
- PR description: approved as shown
- Proposals: all approved ("Approve all (Recommended)")
- Ruling: lineage-quiz-wording (`upstream-lineage.json:1316,1318,2673,2686,2688` and `PROVENANCE.md:161` still describe the quiz tables and an approved parallel_with, pr-quality 5.4): kept for later (B1) ("Keep (1); start B1 next (Recommended)")
- Ruling: done-task-exclusion (work backlog 00023 B1, hit T1, T2 and T3 here): start it as the next feature, before S4 ("Keep (1); start B1 next (Recommended)")
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none
Backlog item B1 of 00023-test-purpose-and-surface started as .workflow/specs/done/00028-done-task-exclusion (5.9)
