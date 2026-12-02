## Link to issue

No tracker issue yet: the workflow does not create one when a spec starts.

## What changed

- Verification setup (1.1) now runs a target preflight. Each Targets row is written with what it depends on (or `none`); then review-targets, launched with `mode: preflight`, runs each command once in the spec worktree, reads a baseline value or marks the row as waiting on feature work (keeping its command), and writes `artifacts/targets-preflight/review-targets.yaml`. A failing row is fixed and rerun once, then given its reason; a preflight never blocks the spec.
- The Targets table in the verification plan has two new columns, Baseline and Depends on, and the sign-off report shows each Baseline beside the measured value.
- The preflight reruns for rows whose dependency has just been built: after the Phase 1 harness merges (1.2) and after a wave merges (3.16); 2.5 tells the supplying task to run that row's command.
- The project-setup docs and the README say the preflight runs `serve` and `services_up` too.
- `resolve-launch.sh` accepts the `mode: preflight` header for review-targets only (and a `--mode` flag for the Codex build); `check-review-findings.sh` validates the preflight file.
- The review-targets agent starts the services it needs through `services_up` itself, in both modes; the claim that the 3.9 gate had already started them is gone.

## Why the change

- Target commands written into the verification plan were first run at the final review. In two Athena specs four of nine target commands failed on their inputs there, and one targets review ran four times, three of them blocked (audit item 5).
- Running each command once while the plan is written finds an unusable measurement before any build, and gives the final review a baseline to measure against.

## Why this approach

- The review-targets agent already knows how to start the build, measure and stop, so the preflight is a mode of that agent rather than new main-session logic (design log D2).
- Everything stays in feature-workflow and the agents module; no new module or boundary (Assumed: placement).
- The preflight result reuses the review-targets measurements shape and the existing checker, recognised by its `targets-preflight/` path, so 4.3 pass files are unchanged.
- Depends on names what the feature supplies rather than a task id, because tasks exist only from 2.5 and tasks.md takes no new keys.

## Special things to note

- Report: [report.md](report.md). No task PRs: `gh` is not installed, so tasks merged locally (design log, Merge route).
- Built twice: the first sign-off found that Depends on was never filled before the preflight read it; the stakeholder folded that and related doc fixes in (T5-T8).
- One rework (F1: a preflight rerun renamed the file it copies rows from) and two direct wording patches (F2, F4).
- Built three times: a second fold-in (T9) gave a preflight's `services_up` failure one route.
- A third fold-in (T10) made a blocked rerun keep the rows it only copied. Nothing is open at sign-off; the services_up start logic in three places is kept for later on the backlog.
- Whether a live review-targets agent follows the Preflight section is proven only by doc lints; the first real preflight on a later spec settles it.

## How to test

1. `tests/run-all.sh --suite lint/target-preflight-docs --suite lint/review-targets-preflight-docs --suite lint/preflight-depends-docs --suite lint/review-targets-preflight-steps-docs --suite lint/preflight-mentions-docs --suite lint/setup-preflight-docs --suite lint/preflight-services-route-docs --suite lint/preflight-blocked-rerun-docs` passes: the 1.1 and 3.16 steps, Depends on, the template columns, the report's Baseline column and the agent's preflight steps are in place.
2. `tests/run-all.sh --suite scripts/resolve-launch --suite scripts/check-review-findings` passes: the preflight header is accepted only for review-targets, and the preflight file is validated.
3. `tests/run-all.sh -v --suite lint/workflow-load-size` passes with the implementation resume at most 55,000 bytes (54,904 at sign-off).
4. `tests/run-all.sh` passes in full (5251 passed, 0 failed at sign-off).

## Blast radius

- The verification setup, task breakdown and wave merge steps of feature-workflow (`modules/verification-setup.md`, `modules/task-breakdown.md`, `modules/implementation-waves.md`) and the verification-plan template: every new spec's 1.1 now launches one more agent.
- `.agents/agents/review-targets.md`: the 4.3 lens now starts services itself; its measurement is otherwise unchanged.
- `scripts/resolve-launch.sh`, called by the pre-launch hooks for every launch; `scripts/check-review-findings.sh`, called at Phase 4; `scripts/rules-setting.sh` and `scripts/run-toolchain.sh` (comments only); `references/launching.md`.
- Sign-off 5.4 and the report template (a Baseline column); the project-setup profile and settings docs and the README (wording).
- Untouched: the other review lenses, the toolchain's behaviour, the installer and every other module.

## Risk and reversibility

Risk: Low - every part is covered by the harness and passes; the agent text is proven by doc lints, and the first live preflight on a later spec will exercise it.
Reversibility: Easy - revert the merge commit; no data, settings or installed copies change.

## Areas, concepts and seams changed

- Launch header shape for `review-targets`: a second shape `{spec_dir, mode: preflight}` beside the Phase 4 `{spec_dir}` (resolve-launch.sh requirements).
- review-targets result file: a preflight file at `artifacts/targets-preflight/review-targets.yaml`, with results runnable, baseline, depends and not_runnable (check-review-findings.sh).
- Targets table row: Baseline and Depends on columns (assets/verification-plan.md).
- Concepts: target preflight (proposed glossary term), the `services_up` workflow setting (a new direct caller).

## How to undo this PR

Revert the merge commit of `spec/00025-runnable-targets-at-setup` into `main`. Specs started after the merge keep any Baseline and Depends on columns they wrote; they are extra table columns and nothing reads them once reverted.
