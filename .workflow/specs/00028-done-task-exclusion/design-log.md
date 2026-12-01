# Design log: Done-task exclusion

Spec: [spec.md](spec.md)

## 2026-11-30 Origin: 00023-test-purpose-and-surface.md#B1

- Work item: 00023-test-purpose-and-surface.md#B1, started as the next feature at 00024's sign-off (5.5 ruling "Keep (1); start B1 next (Recommended)", carried out at 5.9)
- Origin spec and step: .workflow/specs/done/00023-test-purpose-and-surface, step 3.5
- Problem: `run-toolchain.sh` stops excluding a task's Phase 1 tests once that task is done, even on a sibling task branch cut before its merge, so the sibling's gate fails on tests whose fix it does not have (T3 and T4 failed on T2's suite in 00023; T1, T2 and T3 failed on T4's and T5's suites in 00024; each was worked around by merging the spec branch into the task branch and rerunning the toolchain).
- Evidence: report.md (the T3 and T4 gate failures) in .workflow/specs/done/00023-test-purpose-and-surface; `.agents/skills/feature-workflow/scripts/run-toolchain.sh:284`; report.md and retrospective-draft.md L1 in .workflow/specs/done/00024-fewer-stakeholder-asks.
