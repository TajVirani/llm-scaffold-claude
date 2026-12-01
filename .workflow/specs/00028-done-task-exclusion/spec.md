---
status: draft
baseline_revision: ""
spec_branch: ""
impl_base_revision: ""
light_path: false
followup_review_recommended: false
deferred: []
tracker_issue: ""
origin: 00023-test-purpose-and-surface.md#B1
---

# Done-task exclusion

## Why

Origin: 00023-test-purpose-and-surface.md#B1, done tasks' tests run on branches without their change. `run-toolchain.sh` builds a gate's excluded tests from the spec checkout's `tasks.md`: the Phase 1 tests of every other task that is not `done`. When one task of a parallel wave is merged and marked done, the gates of its sibling tasks start running its tests, but the sibling branches were cut before that merge and do not hold its change, so they fail on tests whose fix they lack. It hit T3 and T4 in spec 00023 and T1, T2 and T3 in spec 00024, each worked around by merging the spec branch into the task branch and rerunning the toolchain by hand. The goal: a task branch's gate keeps a done task's tests excluded until that task's merge is part of the branch.

## Capabilities

- **CAP-NEW-done-task-exclusion** <short name>
  - **intent:** <settled at 0.3.19>
  - **success:** <settled at 0.3.19>

## Constraints

- <settled at 0.3.19>

## Non-goals

- <settled at 0.3.19>

## Success signal

<settled at 0.3.19>

## Assumptions

- <none yet>

## Open Questions

- <none yet>

## Links

- Codebase map: [codebase-map.md](codebase-map.md)
- Design log: [design-log.md](design-log.md)
- Data model: [data-model.md](data-model.md)
- Verification plan: [verification-plan.md](verification-plan.md)
