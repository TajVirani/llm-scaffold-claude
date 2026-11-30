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

## 2026-11-30 Triage, review pass 1

| Finding | Source lens | Claim | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- |
| F1 | RS-1 | check-task-result.sh now exits 2 when verification-plan.md cannot be read, but the exit-2 routing in implementation-waves.md:41-42 and verification-setup.md:81 lists only the old cases; repeats RL-003. | low | Quoted lines vs the script's `# Exit:` header. Graded low: an unreadable plan is rare and the orchestrator still stops on exit 2; wording only. | patch (rework, T3) |
| F2 | RS-2, RE-1 | The shipped example profile `project-setup/assets/profiles/examples/e2e-browser.md` (lines 64, 71-72, 116, 120) still has the 1.4 `E2E_INJECT_FAULT` fault switch, a test for every journey row and "every journey must fail". | medium | Quoted lines vs verification-setup 1.3-1.4 after T3. A project that adopts e2e-browser copies the example, so its mini-review would push agents back to the removed rule. Caused by this change. | patch (rework, T3) |
| F3 | RE-2 | 1.4 sends every fault test to 3.11, but 3.11 runs only Journeys rows whose Purpose is fault, so a fault test that is not a journey row is never checked. | medium | Quoted 1.4 lines ("leave them for 3.11", "a fault test waits for 3.11") vs implementation-finish 3.10-3.11. Smallest fix in the D2 reading: a fault test that sets up its own perturbation is a harness test checked at its task's gates (it must pass on the built code); the control and perturbed runs at 3.11 are for fault journeys, which need the running build. No new surface. | patch (rework, T3) |
| F4 | RS not_checked, RE not_checked | sign-off.md:66 still offers only "the 3.13-3.14 suite gap, or both suites ran", which does not cover a full-path spec whose journeys need no browser suite (no gap under the new 3.14). | low | Quoted line vs implementation-finish 3.14 after T3. Wording only. | patch (rework, T3) |
| F5 | T3 discovered work, RE not_checked | `.agents/hooks/evidence-capture.sh:13` header comment still ties `E2E_INJECT_FAULT` to 1.4, which no longer runs that fault. | low | Quoted comment vs verification-setup 1.4. A stale comment (readable-code). The flagging at :84 and :306 does no harm: no step sets the variable. | patch (comment, applied directly) |
| F6 | RS not_checked | check-task-result.sh parsing verification-plan.md breaches the non-goal "Scripts that parse test purposes". | false | The check only requires the field and its three values (data-model tests_added entry, design-log Impact classification); no script applies the purpose rules, which stay agent instructions. 5.1 makes the non-goal say so. | none |
| F7 | RE not_checked | T1 labels one of its new tests `changed` though it passed at the task's start, so it is `preserved`. | low | T1 red evidence. This spec's plan has no Purpose column, so the label is not enforced; no reader is misled. | none (noise) |

Failed lenses: none
Gaps: duplicated `has_paragraph`/`section` helpers across the new lint suites (standards lens; backlog 00022 B4, the second test-trim pass); target projects that already copied the old e2e-browser example keep its blanket fault line (end-state lens; outside this repo); typecheck, format and boundary have no command in any profile (standards lens).
Outcome: rework 1 of 5
Patched directly: F5 (66f48e1, with the same stale "fault-injected run at 1.4" line in `.agents/hooks/claude-settings.template.md:16` that the T3 rework reported)

## 2026-11-30 Sign-off: stakeholder approval (5.5)

- Offered for veto: none (the breakdown quiz offered the 2.3 seams; no assumption since)
- Approval: yes ("Approve both (Recommended)"); publication route shown: local merge into main, no push (gh not installed)
- PR description: approved as shown
- Proposals: all approved ("Approve all (Recommended)")
- Ruling: done-task-exclusion (run-toolchain stops excluding a done task's Phase 1 tests on sibling branches cut before its merge, found at 3.5): kept for later (B1) ("As recommended (Recommended)")
- Ruling: concurrent-stop-audits (parallel task toolchain runs overload a loaded machine; refresh the per-task-scoped-runs shelf item): matched the shelf item per-task-scoped-runs.md, Later requests line added (00.26) ("As recommended (Recommended)")
- Ruling: unused-setup-text (`tests/lint/test-purpose-rules-docs.sh:71` sets SETUP_TEXT and never reads it, pr-quality 5.4): fixed in the second trim branch, no loop back ("As recommended (Recommended)")
- Ruling: check-task-result-size (check-task-result.sh at 299 of 300 code lines, four-level jq nesting, pr-quality 5.4): kept for later (B2) ("As recommended (Recommended)")
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none

## 2026-11-30 Retrospective notes

- The implementation-resume load point is at 54,977 of 55,000 bytes (`artifacts/review/pass-1/targets/load-budget-kept-verbose.txt`); T3 kept its implementation-waves 3.13 edit byte-neutral and its rework made the file 9 bytes smaller (`artifacts/T3/implementation.yaml`), so the next spec that adds text to an implementation step file must trim first, see .workflow/decisions/retrospectives/00023-test-purpose-and-surface.md
