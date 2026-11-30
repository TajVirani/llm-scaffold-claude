# Data model: Test purpose and surface

Spec: [spec.md](spec.md) · Placement: feature-workflow

## Summary

| Part | Kind | Classification | Owning module |
| --- | --- | --- | --- |
| Journey row (verification-plan.md) | entity | extend | feature-workflow |
| tests_added entry (implementation.yaml) | entity | extend | agents / feature-workflow checker |
| Purpose rules (1.4, 3.11) | interface | refactor | feature-workflow |

## Entities

### Journey (extend)

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| Purpose | enum changed, preserved, fault | yes | fault rows name the perturbed dependency and the expected outcome (CAP-NEW-test-purpose) | create |
| Surface | enum harness, cli, api, browser, existing | yes | `existing` names the check that proves it; browser only when crossing the browser boundary matters | create |

### tests_added entry (extend)

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| purpose | enum changed, preserved, fault | yes | checked by check-task-result.sh | create |

**Invalid states ruled out:** a fault journey with no named dependency (the plan rule requires it). Still representable: a purpose that is wrong for the test; the review end-state lens judges it.

## Migrations

| # | Migration | Classification | Reversible | Depends on | Data handling |
| --- | --- | --- | --- | --- | --- |
| M1 | check-task-result.sh accepts a missing purpose on result files written before this change only when the spec's verification plan has no Purpose column | extend | yes | - | none |
