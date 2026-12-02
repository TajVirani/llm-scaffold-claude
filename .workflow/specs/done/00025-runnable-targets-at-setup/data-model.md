# Data model: Runnable targets at verification setup

Spec: [spec.md](spec.md) · Placement: feature-workflow

## Summary

| Part | Kind | Classification | Owning module |
| --- | --- | --- | --- |
| Targets row (verification-plan.md) | entity | extend | feature-workflow |
| Preflight result (`artifacts/targets-preflight/review-targets.yaml`) | entity | create | agents / feature-workflow checker |
| Report "Targets vs measured" row (report.md) | entity | extend | feature-workflow |
| review-targets launch `mode` | field | create | feature-workflow (resolve-launch), agents |

## Entities

### Targets row (extend)

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| Baseline | str | no | value the preflight read at 1.1, or `n/a (<why>)`; copied into report.md "Targets vs measured" at 5.4 (CAP-NEW-target-preflight, D5) | create |
| Depends on | str | no | what the feature supplies that the command needs (a command, script, file or service), never a task id, or `none`; written with the row at 1.1, before the preflight (D4); first check at 3.16 after the supplying task merges | create |

### Preflight result (create)

Same shape as a review-targets pass file's `measurements`, with `result` one of `runnable`, `baseline`, `depends`, `not_runnable` and a `reason` for the last two.

## Migrations

None.
