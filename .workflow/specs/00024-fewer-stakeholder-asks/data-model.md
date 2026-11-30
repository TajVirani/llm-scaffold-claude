# Data model: Fewer stakeholder asks

Spec: [spec.md](spec.md) · Placement: feature-workflow

## Summary

| Part | Kind | Classification | Owning module |
| --- | --- | --- | --- |
| Assumed entry (design-log.md) | entity | extend | feature-workflow |
| Breakdown entry (design-log.md) | entity | refactor | feature-workflow |
| Asking rule | interface | refactor | feature-workflow |

## Entities

### Assumed entry (extend)

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| Shown | line `- Shown: <update or ask>; objected: <none or what>` | yes once shown | written when the assumption first appears in a stakeholder update (CAP-NEW-standing-assumptions) | create |
| Offered for veto | line | no | no longer written; older logs keep it | refactor |

### Breakdown entry (refactor)

Replaces the Breakdown quiz entry: the breakdown shown, the choices with reasons, any split or hitl question asked and its answer.

## Migrations

None: design logs are append-only text; old entries stay valid.
