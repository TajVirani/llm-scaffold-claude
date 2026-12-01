# Data model: Runnable targets at verification setup

Spec: [spec.md](spec.md) · Placement: feature-workflow

## Summary

| Part | Kind | Classification | Owning module |
| --- | --- | --- | --- |
| Targets row (verification-plan.md) | entity | extend | feature-workflow |
| Preflight result (`artifacts/targets-preflight/review-targets.yaml`) | entity | create | agents / feature-workflow checker |
| review-targets launch `mode` | field | create | feature-workflow (resolve-launch), agents |

## Entities

### Targets row (extend)

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| Baseline | str | no | value read at 1.1, or `n/a (<why>)` (CAP-NEW-target-preflight) | create |
| Depends on | str | no | what the feature supplies that the command needs (a command, script, file or service), never a task id, or `none`; first check at 3.16 after the supplying task merges | create |

### Preflight result (create)

Same shape as a review-targets pass file's `measurements`, with `result` one of `runnable`, `baseline`, `depends`, `not_runnable` and a `reason` for the last two.

## Migrations

None.
