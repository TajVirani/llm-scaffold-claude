## Link to issue

No tracker issue yet: the workflow does not create one when a spec starts.

## What changed

- The asking rule in `references/conventions.md` now lists what blocks: an answer that changes observable behaviour, acceptance criteria, scope or publication, or gates a hard-to-reverse action. Every other choice is logged as an Assumed entry with its reason, shown in the next stakeholder update, and stands unless the stakeholder objects. The "Keep these assumptions?" question is gone everywhere under `.agents/`.
- The design-log template records a showing as a new Shown entry that names the assumptions and where they were shown, so the log stays append-only. The Breakdown quiz shape is replaced by a Breakdown shape: where it was shown, the slices and waves with their reasons, any hitl answer, and the Size line that 2.5 and 2.6 read.
- Task breakdown 2.1-2.6 and verification setup 1.1-1.2 show the breakdown with a reason for each choice instead of quizzing the stakeholder. Only an over-budget split and a hitl task are still asked. The agent decides `parallel_with` from predicted-file overlap, and 2.5 states that test-to-task assignment, test file placement and shared test files are the agent's call.
- When the questioning loop's first round holds no decision question, the deeper-prompt agreement and the settled-design summary are asked as one question. The rule lives only in 0.3.19 (One goal); the loop's Entry and the deeper-prompt skill point to it.
- Sign-off 5.5 and discovered work 00.22 and 00.25 no longer offer assumptions for veto. The 5.4 report gains an Assumptions section built from every design-log Assumed entry with its reason.
- The spec, tasks and work-backlog templates, discovered-work, implementation-waves, project-setup's shipped `docs/rules.md`, and the `task-waves.sh` and `budget-check.sh` headers no longer describe a breakdown quiz or a stakeholder-approved `parallel_with`.
- Five new doc lint suites pin each rule (`tests/lint/assumptions-rule-docs.sh`, `breakdown-shown-docs.sh`, `one-goal-docs.sh`, `deeper-prompt-goal-docs.sh`, `signoff-assumptions-docs.sh`), and `tests/lint/size-budget-docs.sh` follows the new wording.

## Why the change

- The stakeholder spent real time ratifying choices the agent could own. Across the Athena project, 175 question dialogs held 348 questions, with a median answer time of 3 minutes 26 seconds, and one asked the stakeholder to assign shared test files to tasks (initiative 001 audit item 1).
- The workflow already told agents to assume reversible choices, then made the stakeholder answer "Keep these assumptions?" at the next checkpoint. It also asked deeper-prompt agreement and goal confirmation separately, even when discovery found one clear goal.
- CAP-NEW-standing-assumptions: the stakeholder answers only questions that change what they will see. Routine assumptions are shown with their reasons and stand.

## Why this approach

- Placement: feature-workflow owns the asking rule, the step files and the templates, and the deeper-prompt skill carries a pointer to the loop's rule. No new module, boundary or placement ADR (design-log Assumed: placement).
- Show and go on, rather than ask and wait: discovery-impact already had this pattern for its own notes, and the Assumed entry's "Why safe to assume" line already held the reason to show (codebase-map Module audit).
- A showing is a new Shown entry, not a line added to the old Assumed entry, because the design log is append-only (review F2). The Breakdown shape replaces the quiz shape, so an agent logging a shown breakdown never records an approval that did not happen (review F1).
- The one-goal merge rule lives only in 0.3.19, and the two lints check the pointers in Entry and the skill instead of a copy of the rule (review F4, RL-008).
- The breakdown quiz was dropped as a whole (D2), not trimmed. An over-budget split and a hitl task are still asked, because each changes scope or needs a human (spec constraint).
- Impact: the asking rule, the breakdown entry, 2.1 and 1.2, sign-off 5.5 and discovered-work 00.25 were refactored; the Assumed entry, the questioning loop's first round and 0.3.19, and the deeper-prompt skill were extended (design-log Impact classification).

## Special things to note

- Report: [report.md](.workflow/specs/00024-fewer-stakeholder-asks/report.md). Task PRs: none (`gh` is not installed; tasks were merged locally into the spec branch). This PR is a local merge into `main`, with no push.
- pr-quality: `upstream-lineage.json` and `PROVENANCE.md:161` still describe the breakdown quiz tables and a stakeholder-approved `parallel_with`. Both files are scaffold-only and not installed.
- This repo's `.workflow/rules.md:114` still says an over-budget breakdown is offered a split "in the breakdown quiz"; the glossary says the same until proposal P2 is applied at 5.3.
- No live run has yet shown agents following the new asking rule. The doc lints pin the wording only, and agent behaviour evals are a non-goal (`.workflow/deferred/agent-behaviour-evals.md`).
- Workflow gap seen while building (work backlog 00023 B1, still open): `run-toolchain.sh` stops excluding a done task's Phase 1 tests on sibling branches cut before that task's merge, so T3, T1 and T2 failed their gates until the spec branch was merged into them.
- The 600 s stall watchdog stopped the T1 and T2 rework agents twice each and killed their stop-audit runs; the orchestrator ran both toolchains, and both passed.
- The implementation-resume load point is at 54,933 of 55,000 bytes.

## How to test

1. `tests/run-all.sh --suite lint/assumptions-rule-docs --suite lint/breakdown-shown-docs --suite lint/one-goal-docs --suite lint/deeper-prompt-goal-docs --suite lint/signoff-assumptions-docs`: all five pass (16, 13, 7, 5 and 8 checks).
2. `tests/run-all.sh -v --suite lint/workflow-load-size`: passes; new-feature start prints at most 45,000 bytes and implementation resume at most 55,000.
3. `rg -n -i 'keep these assumptions|veto|breakdown quiz' .agents/`: prints nothing.
4. `tests/run-all.sh --junit test-results/harness.xml`: 5,141 passed, 0 failed, 94 suites.

## Blast radius

- Every later spec: the questioning loop (Entry, 0.3.11, 0.3.19), task breakdown 2.1-2.6, verification setup 1.1-1.2, discovered work 00.22-00.26, implementation waves 3.16 and sign-off 5.4-5.5 read the changed text, and every step file loads the changed `references/conventions.md`.
- Design logs written from now on: the Assumed, Shown, Breakdown and Sign-off shapes in `assets/design-log.md`. Older logs keep their Offered for veto lines and Breakdown quiz entries; nothing reads them by those names.
- The 5.4 report template gains an Assumptions section.
- Target projects get the reworded spec, tasks and work-backlog templates and project-setup's `docs/rules.md` on their next install.
- The deeper-prompt skill: one bullet in step 3; standalone use is unchanged.
- Comments only: `scripts/task-waves.sh` and `scripts/budget-check.sh` headers. No script behaviour changes.
- Untouched: hooks, install.sh, every other script and agent definition.

## Risk and reversibility

Risk: Low - step text, templates and two script header comments, pinned by doc lints; no script behaviour changes, and the whole harness passes (5,141 tests, 94 suites). The main risk is that agents keep asking out of habit, which the next spec's transcript will show.
Reversibility: Easy - revert the merge commit; design logs are append-only text, and entries written in either shape stay readable.

## Areas, concepts and seams changed

- Design-log entry shapes (shape changed): the Assumed entry now points to a new Shown entry; the Breakdown entry replaces the Breakdown quiz entry; the Sign-off entry drops its Offered for veto line.
- The asking rule in `references/conventions.md`: the blocking list, and shown-and-stand in place of the veto ask.
- The stakeholder ask at 0.3.11, 0.3.19, 2.1, 5.5 and 00.22-00.25: fewer questions, and one question for one clear goal.
- The 5.4 report template: new Assumptions section.
- Step files: questioning-loop, task-breakdown, verification-setup, discovered-work, implementation-waves, sign-off. Templates: design-log, report, spec, tasks, work-backlog. The deeper-prompt skill. project-setup's `docs/rules.md`.
- Glossary: no term added; "breakdown quiz" in Size budget is reworded through proposal P2.

## How to undo this PR

Revert the merge commit of `spec/00024-fewer-stakeholder-asks` into `main`. Nothing outside the repository changes, and no data or settings need restoring.
