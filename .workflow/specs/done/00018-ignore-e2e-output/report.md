# Report: Keep e2e test output out of git

Spec: [spec.md](spec.md) · Verification plan: [verification-plan.md](verification-plan.md) · Baseline: `7b39f4e` · Head: `9c049a4`

## Summary

Browser-suite output no longer reaches git in a target project. The evidence-capture hook writes a `.gitignore` into each evidence folder before it files anything, and that file names only the hook's own outputs, so toolchain and audit records beside them stay committed. `install.sh` and this repo's `.gitignore` also ignore `test-results/` and `playwright-report/`. The full harness passes 4976/4976. The most important gap: this repo has no browser suite, so the change is proven on a Playwright-shaped fixture report, not on a real Playwright run in a target project.

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-019 Browser-suite output stays out of git | PASS | [E1], [E2] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (3.9, re-run at 5.4) | `tests/run-all.sh` | 4976 passed, 0 failed, 82 suites; exit 0 | [E1] |
| CI | none (no CI; the run by hand is the whole gate) | not applicable | none |

Tool audit (3.5) per task:

| Task | Result | Output |
| --- | --- | --- |
| T1 | clean | [artifacts/T1/](artifacts/T1/) |
| T2 | clean (run by the orchestrator after the agent stalled) | [artifacts/T2/](artifacts/T2/) |
| T3 | clean on its own passages; the only failures were T4's and T5's passages in the shared lint suite, and one load-flaky suite that passed alone (design-log Assumed entries) | [artifacts/T3/](artifacts/T3/) |
| T4 | clean | [artifacts/T4/](artifacts/T4/) |
| T5 | clean | [artifacts/T5/](artifacts/T5/) |

## Targets vs measured

| Target | Threshold | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- |
| Hook time added by the ignore file | not measured | not measured: one small file write per run, not measurable as a number | not measured | none | [E3] |
| Hook errors | exit 0 for every input | not measured: asserted per case by `hooks/evidence-capture` | not measured | none | [E3] |
| Script lint clean | exit 0; 0 shellcheck findings | 0 shellcheck findings; check-comments exit 0 | PASS | `script-lint` (verification-plan.md) | [E3] |
| Harness lint clean | exit 0; 0 shellcheck findings | 0 shellcheck findings; check-comments exit 0 | PASS | `harness-lint` (verification-plan.md) | [E3] |
| Agent-docs lint clean | exit 0; each suite 0 failed | the lens left it unmeasured; settled at 4.8: 39, 36, 41 and 13 passed, 0 failed | PASS | the four `lint/*` suites (verification-plan.md) | [E4] |
| Line coverage of changed shell code | not measured | not measured: no bash coverage tool | not measured | none | [E3] |

## Journeys

<!-- One row per journey in the spec verification plan. Result: the journey outcome in the run evidence index. Evidence: its folder path as plain text, never a link, because that evidence is gitignored. -->

This repo has no browser suite, so every journey is a harness check; there is no evidence index. Results come from the 5.4 harness run [E1].

| Journey | Result | Evidence (local path) |
| --- | --- | --- |
| JRN-001 Direct run filed and ignored | PASS | `hooks/evidence-capture` in `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-002 Toolchain run keeps its records | PASS | `hooks/evidence-capture` in `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-003 Ignore file comes first | PASS | `hooks/evidence-capture` in `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-004 Workflow-data commit skips evidence | PASS | `scripts/commit-workflow-data` in `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-005 Install writes the run-output lines | PASS | `scripts/install-payload` in `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-006 Docs describe ignored evidence | PASS | `lint/browser-suite-evidence-docs` in `artifacts/sign-off-5.4/toolchain.txt` |

The browser-suite evidence (screenshots, traces, console and network logs) is gitignored and never committed: it stays in the spec checkout only.

Behaviour verification: the hook ran end to end in fixture git repos against a Playwright-shaped JSON report with attachments, and `git status`, `git check-ignore` and a real `commit-workflow-data.sh` commit showed the evidence ignored and the toolchain records tracked. A real Playwright run in a target project was not exercised: this repo has no browser suite.

## Review outcome

- Review passes: 1 (rework ceiling 5; 0 used) · Findings: 3 patched (F1-F3, readable-code and glossary names), 0 left open, 2 dismissed with reason (F4 duplication, F5 a gap settled as met); see the design-log triage entry
- Follow-up review recommended: no; every finding was low and patched or dismissed
- PR quality (5.4): 0 orphans; 2 low complexity findings (PQ1 lint helpers repeated across suites, PQ2 the hook's output list in three places); payload bookkeeping 0; duplicates, seams, docs and commit hygiene skipped as settled by review · [pr-quality.md](artifacts/sign-off-5.4/pr-quality.md)
- Size budget: 5 of 10 tasks, 9 of 30 changed files (budget-check.sh at 5.4) · within

## Known gaps

- A real Playwright run in a target project: this repo has no browser suite, so the success signal (a sign-off PR diff with no screenshot, trace, video, log or report) is proven on a fixture. Settled by the first target-project spec that runs its browser suite after reinstalling. Handoff: [.workflow/deferred/browser-suite.md](../../../deferred/browser-suite.md)
- Codex firing evidence-capture after a live browser-suite run: only the template wiring was checked (review-end-state).
- Hook time and hook exit codes are asserted by the suite, not measured as numbers; line coverage is not measured (no bash coverage tool, [.workflow/deferred/bash-line-coverage.md](../../../deferred/bash-line-coverage.md)).
- PQ1 (low): `tests/lint/browser-suite-evidence-docs.sh:35-49` adds its own `passage()` and `sentences()` beside similar helpers in other lint suites.
- PQ2 (low): `.agents/hooks/evidence-capture.sh:218` and `:221` (and the header at `:28-29`) list the hook's outputs separately; a new output added to one list only would drift.
- Spec 00026-evidence-tied-to-its-run also edits `evidence-capture.sh`: whichever lands second adds the other's new hook output to the ignore list.
- Flaky under load: `hooks/audit-sync-resume`, `scripts/spec-worktree` and `scripts/install-upgrade` each failed once while other specs' harness runs loaded the machine, and passed when re-run alone (design-log Assumed entries).

## Deferred

- [.workflow/deferred/tracked-evidence-cleanup.md](../../../deferred/tracked-evidence-cleanup.md): untrack evidence that earlier specs already committed (HITL)
- [.workflow/deferred/evidence-rerun-leftovers.md](../../../deferred/evidence-rerun-leftovers.md): clear an interrupted run's leftovers on re-run (AFK)

## How to verify

1. `tests/run-all.sh --suite hooks/evidence-capture --suite scripts/commit-workflow-data --suite scripts/install-payload --suite lint/browser-suite-evidence-docs`
2. Every suite prints `PASS`, 0 failed.
3. In a target project, re-run `install.sh`, run the browser suite, then `git status`: no `test-results/`, `playwright-report/` or files under the spec's `artifacts/e2e-*/` are listed.

## Evidence

- [E1] `artifacts/sign-off-5.4/toolchain.txt`: `TOTAL passed=4976 failed=0 skipped=0 xfail=0 (82 suites)`; also the 3.9 gate `artifacts/gate-3.9-w1-r2/toolchain.txt`, same total.
- [E2] `artifacts/phase-1-known-bad/record.md`: the same 20 checks failed on assertions before the change.
- [E3] `artifacts/review/pass-1/review-targets.yaml` and `artifacts/review/pass-1/targets/`.
- [E4] the four `lint/*` suite runs at 4.8, logged as F5 in design-log.md.
