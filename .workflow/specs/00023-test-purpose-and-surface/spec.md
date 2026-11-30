---
status: in-review
baseline_revision: 0fb8032c7b45c602076274e22c61faaacbc9f9ca
spec_branch: spec/00023-test-purpose-and-surface
impl_base_revision: ae28e60bfb924319afecf313d617651fb85ef15c
light_path: false
followup_review_recommended: false
deferred: []
tracker_issue: ""
budget: {max_tasks: 10, max_changed_files: 30}
initiative: 001-workflow-audit-fixes
---
# Test purpose and surface

## Why

Origin: initiative 001-workflow-audit-fixes, slice S2 (Test purpose and surface). The rules for what a new test must prove push agents the wrong way. Verification setup reopens a task when any new test passes on the old code, which is right for a test of new behaviour or a fix but wrong for a compatibility test of a refactor, and it requires every new browser journey to fail again when all API requests return 500, which proves little and can fail a correct offline or error-recovery journey (audit item 4). The full path also assumes both a harness and a browser suite, while a CLI exit contract or serialization rule often has a faster, more diagnostic test at its own interface (audit item 10). The goal: each new test declares a purpose (changed behaviour, preserved behaviour, fault handling) and is judged by that purpose's rule, fault handling starting from a green control; and each journey is proven at the cheapest test surface that crosses the boundary that matters, linking an existing check when one already proves it.

## Capabilities

- **CAP-NEW-test-purpose** Tests judged by their purpose and surface
  - **intent:** Every new test and journey declares what it proves (changed behaviour, preserved behaviour, fault handling) and the surface it proves it at, and each is judged by its purpose's rule.
  - **success:** verification-setup, task-breakdown, implementation-waves and the implementation and review-end-state agents state the three purpose rules, 1.4 no longer requires every journey to fail under a blanket 500 fault, fault tests are checked at 3.11 from a green control, the Journeys table carries Purpose and Surface, and the full path builds a browser suite only for browser journeys; doc lints pin each rule.

## Constraints

- A changed-behaviour test still reopens its task when it passes on the old code.
- No journey is dropped: a journey proven by an existing check links it.
- The new-feature start path stays within the ADR-0004 byte budget.

## Non-goals

- A browser suite for this repo (`.workflow/deferred/browser-suite.md`).
- Scripts that apply the purpose rules; the rules stay agent instructions (`check-task-result.sh` only checks that each `tests_added` entry names one of the three purposes, review F6).

## Success signal

Every new test says whether it proves new behaviour, kept behaviour or fault handling, and is held to that rule, so no agent is pushed to break a correct compatibility or recovery test; journeys run at the cheapest surface that proves them. Objectives and journeys are in verification-plan.md.

## Assumptions

- Purposes are changed, preserved and fault (Assumed: purpose values).
- Purpose and Surface live in the Journeys table, `tests_added` and the task file (Assumed: where purpose and surface are declared).
- Surface is the cheapest that crosses the journey's boundary (Assumed: surface choice).
- A fault test that sets up its own perturbation is checked at its task's gates; the 3.11 control and perturbed runs are for fault journeys (review F3).
- `check-task-result.sh` finds the plan two folders above the result file and requires a purpose only when that plan's Journeys table has a Purpose column (data-model M1; T1).

## Links

- Codebase map: [codebase-map.md](codebase-map.md)
- Design log: [design-log.md](design-log.md)
- Data model: [data-model.md](data-model.md)
- Verification plan: [verification-plan.md](verification-plan.md)
- Initiative: [001-workflow-audit-fixes](../../initiatives/001-workflow-audit-fixes/initiative.md)
