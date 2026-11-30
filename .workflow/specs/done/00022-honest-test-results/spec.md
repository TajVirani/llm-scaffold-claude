---
status: done
baseline_revision: c7b004eb76abfb5f5ce0836e47f2108f3adbe2c9
spec_branch: spec/00022-honest-test-results
impl_base_revision: 3ce6480a1e676b264cb8e8b198da59ceb3faa915
light_path: false
followup_review_recommended: false
deferred: [.workflow/deferred/browser-suite.md]
tracker_issue: ""
budget: {max_tasks: 10, max_changed_files: 30}
initiative: 001-workflow-audit-fixes
---
# Honest test results

## Why

Origin: initiative 001-workflow-audit-fixes, slice S1 (Honest test results). A gate must pass only on a test run that proves what the gate asks. Today run-toolchain.sh reuses an earlier pass when the tree, command and task id match, even when the included and excluded test selection changed after another task finished, and it treats every Markdown or comment-looking change as inert although Markdown holds this repo's tested instructions (audit item 2). When unfinished tasks own excluded tests and the profile has no scoped run, any nonzero test exit, an unrelated regression or a crashed runner included, is downgraded to a warning (audit item 3). The evidence-capture test fixture writes .git/info/exclude through a relative path from the caller's checkout and the suite still reports passes after that setup fails (audit item 9). The goal: reused results carry the selection and settings that produced them, each gate records distinct outcomes (pass, empty selection, interrupted suite, known baseline failure, new failure), and the fixture stays inside itself and stops on setup failure.

## Capabilities

- **CAP-018** Honest toolchain results
  - **intent:** A gate's test result describes exactly what ran: a reused result carries the selection and settings that produced it, and an unexplained failure is never recorded as expected.
  - **success:** run-toolchain.sh refuses to reuse a pass whose selectors, scoped flag, e2e flag or services_up differ, reuses across trees only for a profile's `reuse_inert` paths, classifies a `test_report` JUnit file into pass, empty, interrupted, expected (unfinished task), baseline and fail, and fails any nonzero test exit when no report is declared; `tests/run-all.sh --junit` creates the report's folder; the harness suites prove each case.

## Constraints

- bash 3.2, jq and mikefarah yq v4 only (shell-scripts profile); yq reads the JUnit XML.
- `.agents/` never depends on `tests/` (rules.md).
- toolchain.json stays backward-readable: new fields are additive; `status` keeps pass and fail.
- Known baseline failures never fail a task gate; they surface as known gaps at 5.4 and 5.5 (D3).

## Non-goals

- Speeding up slow suites (audit item 11, `chore/trim-tests` branch).
- Changing Athena's workspace suite runner.

## Success signal

A gate passes only when the tests it needs actually ran on this tree with this selection: a reused pass from a different selection runs again, a crashed or empty run fails, and failures owned by unfinished tasks or already failing at the base are named instead of hidden. The end-state objectives and journeys are in verification-plan.md.

## Assumptions

- feature-workflow owns the change; the fixture fix stays in tests (design-log Assumed: placement).
- Reuse identity covers tree, command, own/excluded/changed selectors, scoped flag, e2e flag and services_up (Assumed: reuse identity contents).
- `tests/run-all.sh --junit` writes one testcase per suite (built, T2) and creates the report's folder (T5, change request D7); the three profiles name it (P2, applied at 5.3) (Assumed: harness report in this repo).
- A failing test that any task's `tests` selector names is never `baseline` (review pass 1, F1).

## Links

- Codebase map: [codebase-map.md](codebase-map.md)
- Design log: [design-log.md](design-log.md)
- Data model: [data-model.md](data-model.md)
- Verification plan: [verification-plan.md](verification-plan.md)
- Initiative: [001-workflow-audit-fixes](../../../initiatives/001-workflow-audit-fixes/initiative.md)

## Known gaps

- Gate skipped (3.10 browser suite): this repo has no e2e-browser profile. Handoff: [.workflow/deferred/browser-suite.md](../../../deferred/browser-suite.md)
