## Link to issue

No tracker issue yet: the workflow does not create one when a spec starts.

## What changed

- The verification-plan template's Journeys table has two new columns. Purpose is `changed`, `preserved` or `fault`, and Surface is `harness`, `cli`, `api`, `browser` or `existing`. Discovery 0.5.2 picks the cheapest surface that crosses the journey's boundary, or links an existing check instead of a new test. Task breakdown 2.5 and the task template carry each journey's purpose and surface into the acceptance criteria.
- 1.4 judges each new test by its purpose. A changed test must fail on the known-bad build on an assertion, and still reopens its task when it passes on the old code. A preserved test must pass before and after, and is never weakened to make it fail. Fault tests are not judged at 1.4. The blanket rule that every journey must fail under `E2E_INJECT_FAULT=1` is gone, and the 1.4 record paths are now absolute.
- 3.11 checks each fault journey on the green build in two runs: first a control run that must pass, then a perturbed run that must show the declared outcome. A fault test that sets up its own perturbation is a harness test, checked at its task's gates.
- 1.3 builds a browser suite only for browser-surface journeys, and 3.13-3.14 read the surfaces: a full-path spec whose journeys need no browser has no suite gap.
- The implementation agent writes `purpose` on every `tests_added` entry. `check-task-result.sh` rejects a missing or unknown purpose when the spec's `verification-plan.md` has a Purpose column, accepts a missing one for older plans, and exits 2 when the plan cannot be read.
- The review end-state lens judges each new test by its declared purpose and surface.
- The shipped e2e-browser example profile, the evidence-capture hook header and the Claude settings template no longer describe the removed 1.4 fault run.
- Three new doc lint suites (`tests/lint/test-purpose-plan-docs.sh`, `test-purpose-rules-docs.sh`, `test-purpose-agents-docs.sh`) and four JRN-005 cases in `tests/scripts/check-task-result.sh` pin each rule.

## Why the change

- Verification setup reopened a task whenever a new test passed on the old code. That is right for a test of new behaviour or a fix, but wrong for a compatibility test of a refactor (initiative 001 audit item 4).
- 1.4 required every new browser journey to fail when all API requests return 500. That proves little, and it can fail a correct offline or error-recovery journey (audit item 4).
- The full path assumed both a harness and a browser suite, while a CLI exit contract or a serialization rule often has a faster, more diagnostic test at its own interface (audit item 10).
- CAP-NEW-test-purpose: every new test and journey declares what it proves and where it proves it, and is judged by its purpose's rule. No agent is pushed to break a correct compatibility or recovery test.

## Why this approach

- Placement: feature-workflow owns the step files, assets and `check-task-result.sh`, with matching text in the implementation and review-end-state agents. No new module, boundary or placement ADR (design-log Assumed: placement).
- Fault handling is checked at 3.11 rather than 1.4 (D2), because a fault check needs a green control, and that exists only after the build. Keeping it in 1.4 was the rejected option.
- The purpose rules stay agent instructions. The only script change is a shape check that each `tests_added` entry names one of the three purposes, so no script tries to judge whether a test's purpose is right. The review end-state lens judges that (spec.md Non-goals, review F6).
- Impact: the Journeys table, the `tests_added` entry and the task acceptance criteria were extended; the 1.4 rules and the 1.3/3.13 suite assumption were refactored; the 3.11 fault check and the doc lints were created (design-log Impact classification).
- Older specs keep working: the checker requires a purpose only when the plan has a Purpose column (data-model M1).

## Special things to note

- Report: [report.md](.workflow/specs/00023-test-purpose-and-surface/report.md). Task PRs: none (`gh` is not installed; tasks were merged locally into the spec branch). This PR is a local merge into `main`, with no push.
- The spec branch merged `main` before 5.4 (`fa7fac9`) to pick up the first test trim and spec 00018. Conflicts in verification-setup 1.4 and implementation-finish 3.10 were resolved keeping both sides, and `main`'s copy of the removed fault step was dropped.
- pr-quality: `tests/lint/test-purpose-rules-docs.sh:71` sets `SETUP_TEXT` and never reads it. `check-task-result.sh` is at 299 code lines (threshold 300), with a fourth nesting level in its jq `tests_added` check.
- The new lint suites copy the `has_paragraph`, `lowercase` and `section` helpers (the same family as work backlog 00022 B4).
- Target projects that already copied the old e2e-browser example keep its blanket fault line until they update their profile.
- Workflow gap found while building: `run-toolchain.sh` stops excluding a task's Phase 1 tests once that task is done, even on sibling branches cut before its merge, so T3 and T4 failed their gates until the spec branch was merged into them.
- Load-sensitive suites failed several full runs and passed alone (work backlog 00022 B1), and a 600 s stall watchdog stopped three implementation agents under heavy load; each was resumed.
- The implementation-resume load point is at 54,977 of 55,000 bytes.

## How to test

1. `tests/run-all.sh --suite lint/test-purpose-plan-docs --suite lint/test-purpose-rules-docs --suite lint/test-purpose-agents-docs --suite scripts/check-task-result`: all four pass (11, 26, 6 and 157 checks).
2. `tests/run-all.sh --suite lint/workflow-load-size`: passes (implementation resume at most 55,000 bytes).
3. `grep -n 'every journey test fails' .agents/skills/feature-workflow/modules/verification-setup.md`: prints nothing.
4. `tests/run-all.sh --junit test-results/harness.xml`: 5,055 passed, 0 failed, 89 suites.

## Blast radius

- Every later spec on the full path: discovery 0.5.2, task breakdown 2.5, verification setup 1.3-1.4, implementation 3.10-3.14 and sign-off 5.4 read the changed step text.
- Every implementation result file goes through the changed `check-task-result.sh` at 3.4 and 3.7. It now reads the spec's `verification-plan.md` two folders above the result file, and an unreadable plan gives exit 2.
- Agent behaviour: the implementation agent and the review end-state lens.
- Target projects that adopt the e2e-browser example profile get the new fault-switch and checklist lines.
- Documentation only: `.agents/hooks/evidence-capture.sh` (header comment) and `.agents/hooks/claude-settings.template.md`.
- Untouched: `run-toolchain.sh`, install.sh, the other hooks and the light-path review lens.

## Risk and reversibility

Risk: Low - mostly step and agent text pinned by doc lints; the one script change is additive and accepts older plans, and the whole harness passes (5,055 tests, 89 suites).
Reversibility: Easy - revert the merge commit; no data or settings migrate, and result files with a `purpose` field stay readable.

## Areas, concepts and seams changed

- `check-task-result.sh` CLI on implementation result files (shape extended: `purpose` on each `tests_added` entry; new exit-2 case for an unreadable plan).
- Verification-plan Journeys table (Purpose and Surface columns) and the task template's acceptance criteria.
- Step files: discovery-impact 0.5.2, task-breakdown 2.5, verification-setup 1.3-1.4 and Tests in tasks, implementation-finish 3.10-3.11, implementation-waves 3.13, sign-off 5.4; the spec asset's blocked wording.
- Agent definitions: implementation, review-end-state.
- project-setup example profile e2e-browser; the evidence-capture hook header; the Claude settings template.
- Glossary: no term added or changed. The new values (the three purposes, the five surfaces) are defined in the verification-plan template.

## How to undo this PR

Revert the merge commit of `spec/00023-test-purpose-and-surface` into `main`. Nothing outside the repository changes, and no data or settings need restoring.
