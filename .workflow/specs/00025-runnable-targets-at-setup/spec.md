---
status: ready-for-dev
baseline_revision: cacc148675df1e6d49412876a68ce5009f1dc1d8
spec_branch: spec/00025-runnable-targets-at-setup
impl_base_revision: 91589a4473f3063503d7a14d4245ee046e632f7a
light_path: false
followup_review_recommended: false
deferred: []
budget: {max_tasks: 10, max_changed_files: 30}
tracker_issue: ""
initiative: 001-workflow-audit-fixes
---
# Runnable targets at verification setup

## Why

Origin: initiative 001-workflow-audit-fixes, slice S4 (Runnable targets at verification setup). Target commands written into the verification plan are first executed at review: in Athena 00657 four of nine target commands failed on their inputs there, and in 00648 the targets reviewer ran four times, three of them blocked (audit item 5). Verification setup asks for an exact command or a reason, but a plausible command survives untested until the final phase. The goal: while writing the verification plan, each target command's prerequisites, inputs, service readiness and output format are exercised cheaply in the spec worktree and a baseline value is captured when possible; a target that needs something the feature supplies records that dependency and gets its first check as soon as it exists; the independent final measurement stays.

## Capabilities

- **CAP-NEW-target-preflight** Target commands proven at verification setup
  - **intent:** Every Targets command is exercised in the spec worktree while the verification plan is written, so an unusable measurement is found before any build.
  - **success:** 1.1 launches review-targets in preflight mode, which checks each row's prerequisites, inputs, services and output format, records a baseline value, or marks the row `depends` when its Depends on cell (written with the row at 1.1, or `none`) names something the feature has not built yet, keeping its command, and writes artifacts/targets-preflight/review-targets.yaml; the sign-off report shows each Baseline beside the measured value; 2.5 gives the task that supplies a row's dependency the criterion to run the preflight for it, and 3.16 reruns the preflight for exactly those rows once it merges; the lens and preflight start services themselves through services_up; doc lints and the launch and checker tests prove it.

## Constraints

- The 4.3 final measurement stays independent of the preflight.
- A preflight never blocks the spec: a row that cannot run gets its reason at 1.1.

## Non-goals

- Changing which targets a spec needs, or the harness-run lint target rule.

## Success signal

Every target command has run once in the spec worktree before any feature code is written, with a baseline or a named dependency, so the final targets lens measures instead of debugging. Objectives and journeys are in verification-plan.md.

## Assumptions

- Confirmed as built: a failing preflight row is fixed and rerun once at 1.1, then gets its reason in place of the command; a preflight never blocks the spec (Assumed: failing preflight).
- Confirmed as built: the Targets table has Baseline and Depends on columns (Assumed: baseline column).

## Links

- Codebase map: [codebase-map.md](codebase-map.md)
- Design log: [design-log.md](design-log.md)
- Data model: [data-model.md](data-model.md)
- Verification plan: [verification-plan.md](verification-plan.md)
- Initiative: [001-workflow-audit-fixes](../../initiatives/001-workflow-audit-fixes/initiative.md)
