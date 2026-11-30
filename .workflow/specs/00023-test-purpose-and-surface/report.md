# Report: Test purpose and surface

Spec: [spec.md](spec.md) · Verification plan: [verification-plan.md](verification-plan.md) · Baseline: `0fb8032c7b45c602076274e22c61faaacbc9f9ca` · Head: `fa7fac9`

## Summary

Every new test and journey now declares a purpose (changed, preserved or fault) and a surface (harness, cli, api, browser or existing), and each purpose has its own rule. 1.4 no longer requires every journey to fail under a blanket 500 fault. Fault journeys are checked at 3.11, first with a control run, then with a perturbed run. The full path builds a browser suite only for browser journeys, and `check-task-result.sh` requires a purpose on each `tests_added` entry when the plan has a Purpose column. The whole harness passes on the tree after `main` was merged in: 5,055 tests in 89 suites, none failed [E1]. The most important gap is in the workflow itself, not in this change: `run-toolchain.sh` stops excluding a task's Phase 1 tests as soon as that task is marked done, even on sibling branches cut before its merge, so T3 and T4 failed their gates until the spec branch was merged into them [E8].

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-NEW-test-purpose Tests judged by their purpose and surface (id assigned when P1 is applied at 5.3) | PASS | [E1], [E3], [E5] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (5.4) | `tests/run-all.sh --junit test-results/harness.xml` | 5,055 passed / 0 failed / 5,055 total, 89 suites; exit 0; test key read from the JUnit report (89 ran, 0 failed, 0 expected, 0 baseline). A fresh run on `fa7fac9`, the merge of `main` (the first test trim and spec 00018; conflicts in verification-setup 1.4 and implementation-finish 3.10 resolved keeping both sides), not a reuse | [E1] |
| Unit and integration (3.9) | same command | gate-3.9-w1 (after wave 1) and gate-3.9-r1 (after rework 1): each 5,068 passed / 0 failed, 86 suites; exit 0. The count fell to 5,055 at 5.4 because `main`'s test trim removed duplicate cases and split install-upgrade into more suites | [E2] |
| 3.1 baseline at `impl_base_revision` | same command | 5,028 passed / 36 failed, 86 suites. The only failing suites were this spec's four Phase 1 suites, which are never counted as baseline, so `artifacts/baseline/test-failures.txt` is empty | [E7] |
| CI | none | no CI in this repo (ADR-0001) | - |

Tool audit (3.5) per task:

| Task | Result | Output |
| --- | --- | --- |
| T1 | clean: shell-scripts lint pass; scoped test 407 passed in 2 suites | [artifacts/T1/](artifacts/T1/) |
| T2 | clean: agent-docs lint pass; scoped test 875 passed in 26 suites | [artifacts/T2/](artifacts/T2/) |
| T3 | clean after rework 1 (F1 to F4): scoped test 1,370 passed in 32 suites | [artifacts/T3/](artifacts/T3/) |
| T4 | clean after the spec branch was merged into its branch: scoped test 1,156 passed in 30 suites | [artifacts/T4/](artifacts/T4/) |

## Targets vs measured

| Target | Threshold | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- |
| Script lint clean | exit 0; 0 shellcheck and comment findings | exit 0; no findings printed | PASS | shell-scripts profile `lint` key | [E4] |
| Test lint clean | exit 0 | exit 0; no findings printed | PASS | test-harness profile `lint` key | [E4] |
| Doc lints clean | exit 0 | exit 0; 4 suites, 129 passed, 0 failed | PASS | `tests/run-all.sh --suite lint/frontmatter --suite lint/step-list --suite lint/symlinks --suite lint/upstream-lineage` | [E4] |
| Load budget kept | exit 0: new-feature start at most 45,000 bytes, implementation resume at most 55,000 | new-feature start 41,392 bytes; implementation resume 54,977 bytes (at review, head `9c4d875`); lint/workflow-load-size still passes 14/14 at 5.4 | PASS | `tests/run-all.sh --suite lint/workflow-load-size` | [E4], [E1] |

## Journeys

| Journey | Result | Evidence (local path) |
| --- | --- | --- |
| JRN-001 Plan template carries purpose and surface | PASS (lint/test-purpose-plan-docs, 11 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-002 1.4 judges by purpose | PASS (lint/test-purpose-rules-docs, 26 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-003 Fault check from a green control | PASS (lint/test-purpose-rules-docs, 26 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-004 Browser suite only when needed | PASS (lint/test-purpose-rules-docs, 26 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-005 Result files carry purpose | PASS (scripts/check-task-result, 157 passed) | `artifacts/sign-off-5.4/toolchain.txt` |
| JRN-006 Agents know the rules | PASS (lint/test-purpose-agents-docs, 6 passed) | `artifacts/sign-off-5.4/toolchain.txt` |

Every journey is proven at the harness surface. There is no browser suite and no `evidence-index.json`: no journey has a browser surface, so under the rule this spec adds, 3.13-3.14 record no gap.

Behaviour verification: the JRN-005 cases run `check-task-result.sh` against fixture result files and plans. One passes with a purpose on every entry, one exits 1 and names the entry with no purpose when the plan has the column, and one passes when the plan is older. Before the build, every new check failed on an assertion; the two JRN-005 cases that pin kept behaviour passed by design (data-model M1) [E3]. The end-state lens also probed the shipped plan template in a scratch worktree, and a result file with no purpose was rejected with exit 1 [E5]. The rest is step and agent text, pinned by doc lints. No live run has yet shown agents following the new purpose rules: this spec's own plan has no Purpose column, so its result files were not checked for purpose (F7).

## Review outcome

- Review passes: 1 (rework 1 of 5) · Findings: 5 patched (F1 to F4 by T3 rework 1, merged as `353b481`; F5 applied directly in `66f48e1`, which also fixed the same stale 1.4 line in `.agents/hooks/claude-settings.template.md:16` that the rework reported), 1 left open as noise (F7), 1 dismissed as false (F6); 0 discovered work, 0 proposals from review (design-log.md, 2026-11-30 Triage, review pass 1) [E5]
- Failed lenses: none · Follow-up review recommended: no (`followup_review_recommended: false`)
- PR quality (5.4): duplicate detection skipped; 1 orphaned variable found (new test suite); 1 complexity issue found (check-task-result.sh at 299 code lines, four-level nesting); seam conformance skipped; documentation conformance skipped; 0 findings in Payload bookkeeping; commit hygiene skipped. The skipped checks were settled by the Phase 4 review · [pr-quality.md](artifacts/sign-off-5.4/pr-quality.md) [E6]
- Size budget: 4 of 10 tasks, 15 of 30 changed files (budget-check.sh at 5.4) · within [E9]

## Known gaps

- PR quality, orphaned code: `tests/lint/test-purpose-rules-docs.sh:71` sets `SETUP_TEXT` and never reads it; the file-level SC2034 disable hides it ([pr-quality.md § Orphaned Code](artifacts/sign-off-5.4/pr-quality.md#orphaned-code)).
- PR quality, complexity: `.agents/skills/feature-workflow/scripts/check-task-result.sh` is at 299 code lines against the threshold of 300 (+29 here), and the purpose check adds a fourth level of nesting inside the jq `tests_added` check (lines 240-244) ([pr-quality.md § Complexity Issues](artifacts/sign-off-5.4/pr-quality.md#complexity-issues)).
- Triage gap: the `has_paragraph`, `lowercase` and `section` helpers are copied across the three new lint suites (standards lens; the same family as work backlog 00022 B4, the shared `md_section` helper).
- Triage gap: target projects that already copied the old e2e-browser example into `.workflow/profiles/e2e-browser.md` keep its blanket fault line. That is outside this repo (end-state lens, not_verifiable).
- Triage gap: typecheck, format and boundary have no command in any profile, so nothing covers them for this change (standards lens, not_checked).
- Standards lens, not_checked: the three purpose rules are restated in five places (implementation.md, review-end-state.md, verification-setup 1.4, implementation-finish 3.11, the verification-plan asset). The lens did not raise this as a finding, because each copy sits in a different agent's or step's context. A later edit that misses one copy would show the harm.
- Targets lens, not_checked: no profile has a serve or serve_ready key, so no build was started; no target needed one.
- F7 (noise): T1 labels one new test `changed` though it passed at the task's start, so it is really `preserved`. The label is not enforced because this spec's plan has no Purpose column.
- Workflow gap seen during wave 1: `run-toolchain.sh` excludes the Phase 1 tests only of tasks whose status is not `done`, read from the spec checkout's `tasks.md` (`run-toolchain.sh:284`). T2 was merged and marked done mid-wave, so the gates of T3 and T4, whose branches were cut before T2's merge, ran T2's suite without T2's change and failed. Both returned `blocked`, and passed once the spec branch was merged into their branches (`b21406f`, `441d325`) [E8].
- Process, during wave 1: a 600 s stall watchdog stopped three implementation agents (T1 once, T3 and T4 twice each) while their scoped test runs crawled under load averages of 12 to 17. Each was resumed and finished [E10].
- Load-sensitive suites: four suites failed in the Phase 1 known-bad run and passed alone (`rerun-load-suites.txt`, 261 passed); `scripts/spec-worktree` failed once in a T3 run and passed alone; four suites failed the `wording-p1` run of the F5 comment patch and passed alone (146 passed). This is work backlog 00022 B1; the second test-trim pass on `chore/trim-tests-2` is fixing it but is not merged [E3], [E10].
- Tests already failing at the implementation base (`baseline` status): none (5.4 run: `tests.baseline` empty; `artifacts/baseline/test-failures.txt` empty) [E1], [E7].

## Deferred

None. (spec.md `deferred: []`.)

## Open items

None. No discovered-work item is waiting for a ruling, and pr-quality raised no expert-panel decision point.

## How to verify

1. `tests/run-all.sh --suite lint/test-purpose-plan-docs --suite lint/test-purpose-rules-docs --suite lint/test-purpose-agents-docs --suite scripts/check-task-result`: all four pass (11, 26, 6 and 157 checks).
2. `tests/run-all.sh --suite lint/workflow-load-size`: passes; with `-v` the implementation resume load point prints at most 55,000 bytes.
3. `grep -n 'every journey test fails' .agents/skills/feature-workflow/modules/verification-setup.md`: prints nothing.
4. `tests/run-all.sh --junit test-results/harness.xml`: 5,055 passed, 0 failed, 89 suites.

## Evidence

- [E1] artifacts/sign-off-5.4/toolchain.txt and toolchain.json (whole harness on `fa7fac9`, classified from the JUnit report)
- [E2] artifacts/gate-3.9-w1/toolchain.txt and artifacts/gate-3.9-r1/toolchain.txt
- [E3] artifacts/phase-1-known-bad/record.md, harness.txt, harness.xml and rerun-load-suites.txt
- [E4] artifacts/review/pass-1/review-targets.yaml and targets/ (load-budget-kept-verbose.txt for the byte figures)
- [E5] artifacts/review/pass-1/review-standards.yaml and review-end-state.yaml; design-log.md, 2026-11-30 Triage, review pass 1
- [E6] artifacts/sign-off-5.4/pr-quality.md
- [E7] artifacts/baseline/toolchain.txt and test-failures.txt (empty)
- [E8] artifacts/T3/implementation-r1.yaml and artifacts/T4/implementation.yaml summaries; commits `b21406f` (Merge spec branch into T4) and `441d325` (Merge spec branch into T3); `.agents/skills/feature-workflow/scripts/run-toolchain.sh:276-286`
- [E9] `.agents/skills/feature-workflow/scripts/budget-check.sh --spec-dir .workflow/specs/00023-test-purpose-and-surface` at 5.4: tasks 4 of 10, changed_files 15 of 30, over []
- [E10] orchestrator session log `aa4157d5-283c-456b-bf86-bb8a201052d6.jsonl`: stall notices at 2026-11-30T17:08:54Z (T4), 17:11:32Z (T1), 17:18:21Z (T3), 17:31:51Z (T4), 17:51:16Z (T3); load averages 16.51 (17:11Z), 12.76 (17:58Z), 15.96 (19:16Z); artifacts/wording-p1/toolchain.txt
