---
status: in-progress
baseline_revision: 7b39f4e7983c4807877bd1d2cad3884cc2d39974
spec_branch: spec/00018-ignore-e2e-output
impl_base_revision: 23a85b06a0058f72ad092481aa0d7f9cc9e706f3
light_path: false
followup_review_recommended: false
deferred: [.workflow/deferred/tracked-evidence-cleanup.md, .workflow/deferred/evidence-rerun-leftovers.md]
tracker_issue: ""
budget: {max_tasks: 10, max_changed_files: 30}
---

# Keep e2e test output out of git

## Why

Keep a target project's history to code and tests: nothing a browser-suite run produces is committed. Today the browser-suite run output (`test-results/`, `playwright-report/`) is never ignored. The e2e-browser example profile says it is, but neither `install.sh` nor `project-setup` writes the lines. The evidence-capture hook also files browser-suite evidence into `.workflow/specs/NNN-slug/artifacts/`: screenshots, traces, videos, console and network logs, the JSON report and an evidence index. The orchestrator then commits that folder with the rest of the workflow data. Traces and videos are large binary files that change on every run, so they clutter the history and the diffs reviewers read. The stakeholder wants only the tests committed. The evidence still stays on disk in the spec checkout, so the steps that read it while the spec is built, reviewed and signed off (3.11, 4.2, 5.4) still find it.

## Capabilities

- **CAP-NEW-untracked-e2e-output** Browser-suite output stays out of git
  - **intent:** A target project's commits never carry browser-suite run output or browser-suite evidence, while the evidence stays on disk in the spec checkout for the workflow steps that read it.
  - **success:** After a browser-suite run and a workflow-data commit in a fixture project, `git status` and the commit hold none of the hook's files (`e2e-results.json`, `evidence-index.json`, `JRN-*/`, `untagged/`), nor `test-results/` or `playwright-report/`. `toolchain.json` and `toolchain.txt` in the same folder are still tracked, and the evidence files are still on disk. Hook, install and doc suites prove each.

## Constraints

- The evidence-capture hook always exits 0 and never touches files it did not write. Its ignore file is written right after the folder is created, before any evidence lands (D4).
- The ignore file names only the hook's own outputs. Toolchain records, audit records and result files under `artifacts/` stay committed (D4).
- This repo's `.gitignore` block stays identical to `GI_ENTRIES` in `install.sh` (`.workflow/rules.md` § Cross-cutting policy).

## Non-goals

- Untracking evidence earlier specs already committed: [.workflow/deferred/tracked-evidence-cleanup.md](../../deferred/tracked-evidence-cleanup.md).
- Clearing an interrupted run's leftovers on re-run: [.workflow/deferred/evidence-rerun-leftovers.md](../../deferred/evidence-rerun-leftovers.md).
- Changing what the hook captures, or binding a report to its run (spec 00026-evidence-tied-to-its-run).
- Ignoring Playwright folders beyond `test-results/` and `playwright-report/`.

## Success signal

A spec that runs its browser suite ends with a sign-off PR whose diff holds the tests and the workflow's text records, but no screenshot, trace, video, log or report. The 5.4 report still states each journey's outcome. Objectives and journeys are in verification-plan.md.

## Assumptions

- The 1.4 known-bad run writes its e2e report as ignored; `harness.json` stays committed (Assumed: Phase 1 known-bad e2e results).
- `install.sh` ignores only `test-results/` and `playwright-report/` (Assumed: run-output lines in the install block).
- The 5.4 report and retrospective show each journey's outcome and local path as text, not as a link (Assumed: sign-off report and retrospective after the merge).
- Spec 00026 also edits `evidence-capture.sh`; whichever lands second adds the other's new hook output to the ignore list (Deeper prompt, Gotchas).

## Links

- Codebase map: [codebase-map.md](codebase-map.md)
- Design log: [design-log.md](design-log.md)
- Data model: [data-model.md](data-model.md)
- Verification plan: [verification-plan.md](verification-plan.md)
