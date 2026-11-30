---
status: in-progress
baseline_revision: fce72b6741a21209308fec5ad969992aa3215fa0
spec_branch: spec/00024-fewer-stakeholder-asks
impl_base_revision: 3af337612cd928681c45c423bc2f6c75fc1c1b23
light_path: false
followup_review_recommended: false
deferred: []
tracker_issue: ""
budget: {max_tasks: 10, max_changed_files: 30}
initiative: 001-workflow-audit-fixes
---
# Fewer stakeholder asks

## Why

Origin: initiative 001-workflow-audit-fixes, slice S3 (Fewer stakeholder asks). The stakeholder spends real time ratifying choices the agent could own: across Athena, 175 question dialogs held 348 questions, with a median answer time of 3 minutes 26 seconds, and one question asked the stakeholder to assign shared test files to tasks (audit item 1). The workflow already tells agents to assume reversible choices, then makes the stakeholder answer "Keep these assumptions?" at the next checkpoint, and it asks deeper-prompt agreement and goal confirmation separately even when discovery produced one unambiguous goal. The goal: routine assumptions are shown with their reasons in the next update and stand unless the stakeholder objects; the agent owns test-file assignment; one unambiguous goal is confirmed in a single decision; explicit questions remain whenever an answer changes observable behaviour, acceptance criteria, scope or publication.

## Capabilities

- **CAP-NEW-standing-assumptions** Routine choices stand unless the stakeholder objects
  - **intent:** The stakeholder answers only questions that change observable behaviour, acceptance criteria, scope or publication; routine assumptions are shown with reasons and stand.
  - **success:** conventions, the questioning loop, task breakdown, verification setup, sign-off and discovered-work contain no "Keep these assumptions?" question and no breakdown quiz; assumptions appear with reasons in the next update and a 5.5 report list; one unambiguous goal is confirmed in one question; test-to-task assignment is stated as the agent's call; doc lints pin each rule and `lint/workflow-load-size` stays green.

## Constraints

- New-feature start path at most 45,000 bytes (ADR-0004).
- An over-budget split and a hitl task are still asked.
- Every assumption stays logged in design-log.md with its reason.

## Non-goals

- Agent behaviour evals (`.workflow/deferred/agent-behaviour-evals.md`).
- Changing what counts as hard to reverse.

## Success signal

The stakeholder is asked only about what they will see: routine assumptions appear with reasons and stand, the breakdown is shown rather than quizzed, and one clear goal is confirmed once. Objectives and journeys are in verification-plan.md.

## Assumptions

- Blocking adds observable behaviour and acceptance criteria to scope and publication (Assumed: blocking test wording).
- The one-goal merge applies when the first round has no decision question (Assumed: one-goal merge).

## Links

- Codebase map: [codebase-map.md](codebase-map.md)
- Design log: [design-log.md](design-log.md)
- Data model: [data-model.md](data-model.md)
- Verification plan: [verification-plan.md](verification-plan.md)
- Initiative: [001-workflow-audit-fixes](../../initiatives/001-workflow-audit-fixes/initiative.md)
