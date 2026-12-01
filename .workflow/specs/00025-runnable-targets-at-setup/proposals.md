# Proposals: Runnable targets at verification setup

Spec: [spec.md](spec.md) · Report: [report.md](report.md)

Status values: `proposed` · `approved` · `modified` · `rejected`

## Capabilities

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P1 | `.workflow/capabilities.md` | CAP-023 \| Target preflight at verification setup: 1.1 launches review-targets with `mode: preflight`, which runs each Targets command once in the spec worktree (starting services through services_up), records a Baseline value (shown beside the measured value in the sign-off report) or marks a row `depends` when its Depends on cell, written with the row, names what the feature has not built yet, and writes `artifacts/targets-preflight/review-targets.yaml`; a failing row is fixed and rerun once, then given its reason, and a preflight never blocks the spec; 3.16 reruns it for rows whose dependency a merged task supplied; the 4.3 measurement stays independent \| [.workflow/specs/00025-runnable-targets-at-setup](specs/00025-runnable-targets-at-setup/spec.md) | Without it, 0.3.1 would not see that target commands are already exercised at setup and could plan a duplicate. | spec.md § Capabilities (CAP-NEW-target-preflight) | proposed | |

## Decisions

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P2 | `.workflow/GLOSSARY.md`, beside **Artifacts gate** | **Target preflight**: The review-targets agent launched with `mode: preflight` at verification setup (1.1), and again at the wave merge (3.16) for rows whose dependency a merged task supplied. It runs each Targets row's command once to prove it can run, reads a baseline value when it can, and writes `artifacts/targets-preflight/review-targets.yaml`; it never fails the spec and is not the 4.3 measurement. _Avoid_: target dry run, targets check, pre-review | Without it, agents name the 1.1 run three ways (preflight, dry run, targets check) and confuse it with the 4.3 review-targets pass. | design-log 2026-12-01 Breakdown written (proposal for 5.3) | proposed | |

## Pitfalls

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P3 | `.workflow/decisions/pitfalls.md` | New entry "Predict tests/README.md for a task that adds or changes a suite": What happened: T3 and T4 each updated their suite's row in `tests/README.md`, which neither task predicted, so 2.1 saw no overlap, both ran in one wave, and T4's 3.16 merge conflicted and needed a merge round and a second mini-review. Where: task breakdown 2.1 predicted files. Spec: .workflow/specs/00025-runnable-targets-at-setup. Prevented by: none yet. | Without it, breakdowns keep leaving the shared suite table out of predicted files, so parallel test tasks collide at merge. | 3.16 merge conflict, T4 (design-log) | proposed | |
