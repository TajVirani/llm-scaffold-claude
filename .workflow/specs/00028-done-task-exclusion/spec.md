---
status: in-progress
baseline_revision: ab694973ff2c45852c3c09738cb3d48d6feb146e
spec_branch: spec/00028-done-task-exclusion
impl_base_revision: ab694973ff2c45852c3c09738cb3d48d6feb146e
light_path: true
followup_review_recommended: false
deferred: []
tracker_issue: ""
budget: {max_tasks: 10, max_changed_files: 30}
origin: 00023-test-purpose-and-surface.md#B1
---

# Done-task exclusion

## Why

Origin: 00023-test-purpose-and-surface.md#B1, done tasks' tests run on branches without their change. `run-toolchain.sh` builds a gate's excluded tests from the spec checkout's `tasks.md`: the Phase 1 tests of every other task that is not `done`. In a parallel wave, the first task to merge is marked done, and every sibling's gate then runs its tests although the sibling branch, cut before that merge, does not hold its change; each sibling fails and needs a manual merge and rerun (00023: T3, T4; 00024: T1, T2, T3). The goal: a gate's excluded tests follow what the tested branch actually contains, not only the status in `tasks.md`.

## Capabilities

- **CAP-018** Honest toolchain results (changed)
  - **intent:** A gate's test result describes exactly what ran: a reused result carries the selection and settings that produced it, an unexplained failure is never recorded as expected, and a done task's Phase 1 tests count only on a branch that holds that task's change.
  - **success:** run-toolchain.sh keeps a done task's Phase 1 tests in the excluded set, reported as `expected` when they fail, whenever that task's recorded head commit (`artifacts/T<n>/implementation.yaml` `head_commit`) is not an ancestor of the tested branch's HEAD or is unknown, and runs them once it is; the spec-branch gates run every done task's tests as before; the harness proves each case.

## Constraints

- bash 3.2, git, jq and mikefarah yq v4 only (shell-scripts profile).
- No new task-record field (D2).
- toolchain.json stays backward-readable: no new outcome; the exclusion shows in the existing selection record.

## Non-goals

- Limiting how many toolchain runs go at once (`.workflow/deferred/per-task-scoped-runs.md`).
- Keeping an earlier pass when a later run is interrupted (retrospective 00024 L2).

## Success signal

In a parallel wave, a task whose sibling has already merged passes its gate without merging the spec branch first; once it does hold the sibling's merge, the sibling's tests run and count.

## Assumptions

- A done task's skipped test is reported as `expected`, the outcome an unfinished task's Phase 1 tests already get (Assumed: report as expected).
- The 3.9 and 5.4 gates on the spec branch are unchanged: every done task's head commit is in the spec branch's history (Assumed: spec-branch gates unchanged).

## Open Questions

## Links

- Codebase map: [codebase-map.md](codebase-map.md)
- Design log: [design-log.md](design-log.md)
- Tasks: [tasks.md](tasks.md)
