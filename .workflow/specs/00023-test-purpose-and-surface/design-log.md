# Design log: Test purpose and surface

Spec: [spec.md](spec.md)

## 2026-11-29 Origin: initiative 001-workflow-audit-fixes, slice S2

- Initiative: .workflow/initiatives/001-workflow-audit-fixes
- Slice: S2 Test purpose and surface
- Binding decisions:
  - IQ1: Yes, these 6 (Recommended). (Question: "Split the audit into six slices, one spec each, built in order in one session: S1 honest test results (items 2, 3, 9), S2 test purpose and surface (items 4, 10), S3 fewer stakeholder asks (item 1), S4 runnable targets at verification setup (item 5), S5 evidence tied to its run (items 6, 7), S6 resumable close through publication (item 8)?")
  - IQ2: Shelve it (Recommended). (Audit item 12 is shelved as .workflow/deferred/agent-behaviour-evals.md.)

## 2026-11-29 Deeper prompt

**Ask:** Judge each new test by what it claims to prove, and prove each journey at the cheapest test surface that crosses the boundary that matters.

**Goals:**
- Every new test and journey declares a purpose: changed behaviour, preserved behaviour or fault handling.
- A changed-behaviour test must fail on the known-bad build; a preserved-behaviour test must pass before and after; a fault-handling test starts from a green control, perturbs the named dependency and checks the declared outcome.
- The blanket rule that every journey must fail when all API calls return 500 is gone.
- Each journey names its test surface (harness, CLI, API, browser) or links an existing check; the full path no longer assumes a browser suite.

**Downstream:** none known (initiative 001, D2)

**Tools and technologies:** no preference beyond the shell-scripts profile (initiative 001, D2)

**Gotchas:** none known beyond audit.md (initiative 001, D2)

**Not asked for:** A browser suite for this repo (shelved in .workflow/deferred/browser-suite.md).

**Original request:** "Use this as the basis for a journey, write out all the specs and run our implementation."

Revisions: first restatement.

Agreement: pending, asked in the first questioning ask

## 2026-11-29 Assumed: placement

- Step: 0.3.4
- Question: Which module owns the change?
- Answer taken: feature-workflow (verification-setup, task-breakdown, implementation-waves, assets) with matching agent text in .agents/agents; no placement ADR.
- Why safe to assume: No new module or boundary.

## 2026-11-29 Assumed: purpose values

- Step: 0.3.8
- Question: What purposes can a test declare?
- Answer taken: changed (new behaviour or a fix), preserved (behaviour a refactor must keep), fault (handling of a failing dependency).
- Why safe to assume: The audit names these three; a later purpose is additive.

## 2026-11-29 Assumed: where purpose and surface are declared

- Step: 0.3.8
- Question: Where are a test's purpose and surface written?
- Answer taken: A Purpose and a Surface column in the verification plan's Journeys table, a purpose field on each tests_added entry in the implementation result, and the task file's acceptance criteria.
- Why safe to assume: Text the agents already read; no script parses it today.

## 2026-11-29 Assumed: surface choice

- Step: 0.3.8
- Question: How is a journey's surface chosen?
- Answer taken: The cheapest surface that crosses the boundary the journey is about: harness (unit/integration), CLI, API or browser; an existing check that already proves it is linked instead of a new test; a browser suite is built only for browser journeys.
- Why safe to assume: The audit's own rule; it narrows Phase 1 work and never removes a journey.

## 2026-11-29 Questioning round 1

Asked in one combined chat round with the five other specs of initiative 001. Stakeholder's whole answer: "yes to all".

**Q0. Keep these assumptions?**

- Options: Keep them all · name a veto
- Recommended: Keep them all
- Answer: "yes to all"
- Offered for veto: placement; purpose values; where purpose and surface are declared; surface choice; vetoed: none

**Q1. Pass this deeper prompt on as written?**

- Options: Yes · Change it
- Recommended: Yes
- Answer: "yes to all"
- Decision: D1. The 2026-11-29 Deeper prompt is agreed.

**Q2. When are fault-handling tests checked?**

- Options: A: at 3.11 on the green build: control run green, perturbed run shows the declared outcome; 1.4 drops the blanket 500 run · B: keep in 1.4
- Recommended: A, because a fault check needs a green control, which exists only after the build
- Answer: "yes to all"
- Decision: D2. A.

**Last round. If you take every recommendation, this is the settled design. Right?**

- Answer: "yes to all"
- Decision: D3. Settled design confirmed as one feature; written to spec.md at 0.3.19.

## 2026-11-29 Impact classification

| Part | Classification | Note |
| --- | --- | --- |
| Journeys table (verification-plan asset) | extend | adds Purpose and Surface columns |
| implementation result tests_added | extend | adds purpose field |
| 1.4 known-bad rules | refactor | per-purpose rules; blanket 500 fault run removed |
| 3.11 fault check | create | control run then perturbed run on the green build |
| 1.3 / 3.13 suite assumption | refactor | browser suite only for browser journeys |
| task file acceptance criteria | extend | names each journey purpose and surface |
| check-task-result.sh | extend | validates purpose on tests_added |
| doc lints | create | pin the purpose rules |

## 2026-11-29 Assumed: relative 1.4 record paths and the blocked wording

- Step: 0.4.6
- Question: 1.4 record paths at :146 and :164 are relative (shelf item known-bad-evidence-path.md) and assets/spec.md restates the blanket must-fail rule; fix them while rewriting 1.4?
- Answer taken: Yes: both lines become absolute spec-checkout paths and the spec.md blocked description is reworded for purposes; a Later requests line is added to the shelf item.
- Why safe to assume: Defects in lines this spec rewrites; fixing them in the task avoids a follow-up.

## 2026-11-29 Exit gate (0.6)

- 0.4.7: no conflict with the goal or the placement; the module audit's blocking notes are settled as Assumed entries above.
- Scope, system impact, data changes and testable objectives are clear: spec.md Non-goals and Open Questions, codebase-map.md Module audit, data-model.md, verification-plan.md End state and Journeys.

## 2026-11-30 Assumed: interfaces under test

- Step: 2.3 (picked before the breakdown quiz, during 1.2)
- Question: Which seam does each slice's tests drive?
- Answer taken: T1 the `check-task-result.sh` CLI on result-file fixtures (catches a missing or wrong purpose; misses whether agents write a sensible one). T2, T3 and T4 the shipped Markdown, driven by one doc lint suite each (catches a missing or reworded rule; misses whether agents follow it, which review-end-state judges).
- Why safe to assume: existing seams only; the same doc-lint pattern S1 and earlier specs used.

## 2026-11-30 Breakdown quiz

- Draft: T1 checker validates purpose (feature-workflow, shell-scripts, JRN-005); T2 plan carries purpose and surface (feature-workflow, agent-docs, JRN-001); T3 purpose rules in the build steps (feature-workflow, agent-docs, JRN-002 to JRN-004; implementation-waves edit byte-neutral, implementation resume at 54,985 of 55,000); T4 agents know the rules (agents, agent-docs, JRN-006). All wave 1, no overlaps.
- Offered for veto: Assumed: interfaces under test; vetoed: none ("Keep them (Recommended)")
- Answer: "Approve (Recommended)"
- 2.2: every slice specifiable from spec.md, design-log.md and verification-plan.md.
- Size: 4 of 10 tasks, about 11 of 30 non-test files predicted; within.
