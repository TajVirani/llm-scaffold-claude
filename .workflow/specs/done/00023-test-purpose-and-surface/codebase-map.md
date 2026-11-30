# Codebase map: Test purpose and surface

Affected area: feature-workflow (`modules/verification-setup.md`, `modules/task-breakdown.md`, `modules/implementation-waves.md`, `modules/implementation-gates.md`, `modules/implementation-finish.md`, `assets/verification-plan.md`, `assets/task.md`), agents (`.agents/agents/implementation.md`, `review-end-state.md`), project-setup example e2e profile, tests (doc lints).

## Relevant code

| Item | What it does today | Source |
| --- | --- | --- |
| Tests in tasks variant | No CAP-NEW and no new suite: skip 1.2-1.3, journeys `in task`, 1.4 once after the last wave. | `.agents/skills/feature-workflow/modules/verification-setup.md:38-47` |
| 1.2 harness build | Harness, CI checks, coverage commands, fixtures; stubs so tests fail on assertion. | `verification-setup.md:113-117` |
| 1.3 browser suite | One test per journey tagged `JRN-###`; brief asks for the `E2E_INJECT_FAULT=1` switch. | `verification-setup.md:121-127` |
| 1.4 baseline run | Every new test must fail on an assertion at HEAD. | `verification-setup.md:135-142` |
| 1.4 fault run | Re-run e2e with `E2E_INJECT_FAULT=1`; every journey must fail. | `verification-setup.md:143` |
| 1.4 tests-in-tasks check | Non-test files restored to `impl_base_revision`; every test the tasks added must fail; a test passing on old code reopens its task. | `verification-setup.md:157-164` |
| Task-to-test assignment | Each Phase 1 test into exactly one task's `tests`; journeys into the acceptance criteria of their capability's task. | `.agents/skills/feature-workflow/modules/task-breakdown.md:84-86` |
| 3.13 suite existence | Full path assumes both suites exist because Phase 1 built them. | `.agents/skills/feature-workflow/modules/implementation-waves.md:156` |
| 3.9 harness gate | `--exclude-unfinished --reuse`; last wave needs the whole harness. | `implementation-waves.md:161-184` |
| 3.10-3.11 browser run | `run-toolchain.sh --e2e` on the merged branch. | `.agents/skills/feature-workflow/modules/implementation-finish.md:7-10` |
| Implementation agent | Test-first; only own Phase 1 tests must go green; never weaken another task's red test; `tests_added` kind behaviour/negative/edge. | `.agents/agents/implementation.md:34-55`, `:111-139` |
| check-task-result.sh | Result-file shape only (`tests_added` = file, test, kind); reads no test outcomes or known-bad evidence. | `.agents/skills/feature-workflow/scripts/check-task-result.sh:24`, `:206-214` |
| Evidence hook | Leading `E2E_INJECT_FAULT=1` marks a run fault-injected. | `.agents/hooks/evidence-capture.sh:84`, `:306` |
| Example browser profile | Journeys tagged `@JRN-###`; fixture routes `**/api/**` to 500 under the fault switch. | `.agents/skills/project-setup/assets/profiles/examples/e2e-browser.md:64-72` |
| Verification-plan template | Journeys with `@JRN-###` tag and Check column (`MISSING` until 1.3); Suites table. | `.agents/skills/feature-workflow/assets/verification-plan.md:24-55` |
| Task template | `Phase 1 tests:` line; journeys go into acceptance criteria. | `.agents/skills/feature-workflow/assets/task.md:19-25` |
| Review end-state lens | A journey with absent or failing evidence is `missing`. | `.agents/agents/review-end-state.md:22-28`, `:49`, `:52` |

## Seams and interfaces

| Interface | Shape (signature, type, contract) | Callers | Source |
| --- | --- | --- | --- |
| `tasks.md` record `tests:` | Selector list per task. | task-breakdown 2.5; run-toolchain.sh | `run-toolchain.sh:243-244` |
| `artifacts/phase-1-known-bad/` | 1.4 run records; no script reads it. | verification-setup 1.4; task-breakdown 2.5 | `verification-setup.md:135`, `:146` |
| `E2E_INJECT_FAULT` | Env var set by 1.4, honoured by the example fixture, detected by the hook. | as cited | `evidence-capture.sh:84` |
| Journeys table | Id, Journey, Proves, Steps, Expected outcome, Check; 3.11 reopens through Proves. | 1.3, 2.5, review-end-state | `verification-plan.md:24-30` |

## Prior decisions

| Decision or item | What it says | Source |
| --- | --- | --- |
| ADR-0001 | `tests/run-all.sh` by hand is the gate. | `.workflow/decisions/adr/0001-project-baseline.md:12` |
| Pitfalls | Fork Phase 1 worktrees from the spec branch; never overlap a 3.9 gate with a full-harness run. | `.workflow/decisions/pitfalls.md` lines 83, 113 |
| Retrospective 00014 | Phase 1 took about 56 minutes for 14 journeys in one serial build. | `.workflow/decisions/retrospectives/00014-tracker-issue-spec-ids.md:83` |
| known-bad-evidence-path.md | 1.4 relative evidence path lands in the removed scratch worktree; partly stale (1.4 now uses absolute paths at :135, :138; :146, :164 still relative). | `.workflow/deferred/known-bad-evidence-path.md` |
| browser-suite.md | This repo has no browser suite; whether it needs one is a HITL decision. | `.workflow/deferred/browser-suite.md` |
| Rules | `.agents/` never depends on `tests/`; bash 3.2. | `.workflow/rules.md:138`, `:153` |

## Library options

Not evaluated: no new library named.

## Module audit

Owning module: feature-workflow

| Kind | Finding | Source |
| --- | --- | --- |
| reuse | The tests-in-tasks known-bad technique (non-test files restored to impl_base_revision in a scratch worktree) is the before-run both the changed and preserved rules need. | `modules/verification-setup.md:157-164` |
| reuse | Scratch worktree lifecycle, absolute evidence paths and the `--e2e` toolchain run serve a 3.11 perturbed run. | `modules/verification-setup.md:131`, `:133` |
| reuse | Assertion-failure reading rules per runner. | `modules/verification-setup.md:142` |
| reuse | StrykerJS step already scoped to changed existing behaviour. | `modules/verification-setup.md:144` |
| reuse | Light-path suite-existence facts can decide "existing" and "browser only when needed". | `modules/implementation-waves.md:156` |
| reuse | Journeys already have Expected outcome and Proves; 3.11 reopens through Proves. | `assets/verification-plan.md:28-30`; `modules/implementation-finish.md:10` |
| reuse | check-task-result.sh `one_of([...])` enum pattern for `tests_added`. | `scripts/check-task-result.sh:206-214`, `:317` |
| gap | 1.4 single bar: every new test must fail at HEAD; a preserved test sends the build back. Tests-in-tasks bar is blanket too. | `modules/verification-setup.md:142`, `:149`, `:164` |
| gap | Blanket 500 run "(always)"; 1.3 always asks for the switch; Done-when requires both suites. | `modules/verification-setup.md:3`, `:123`, `:143`, `:166` |
| gap | Phase 1 test list = tests red at 1.4; 2.5 has no rule for preserved or fault tests. | `modules/task-breakdown.md:86` |
| gap | 3.10-3.11 has one verdict and no control/perturbed step. | `modules/implementation-finish.md:5-10` |
| gap | 1.5 always fills a Browser row; Suites rows fixed. | `modules/verification-setup.md:170`; `assets/verification-plan.md:52-55` |
| gap | check-task-result.sh accepts `{file, test, kind}` only. | `scripts/check-task-result.sh:24`, `:54`, `:211` |
| constraint | The checker also validates Phase 1 results; older `-r<k>` rounds keep the old shape. | `scripts/check-task-result.sh:8-10` |
| constraint | 3.4 reads `tests_added.kind`; `purpose` sits beside it. | `modules/implementation-gates.md:8` |
| constraint | Anchors `#14-do-both-suites-fail-a-known-bad-build`, `#tests-in-tasks`, `#313-do-both-suites-exist`, `#310-311-browser-suite-against-the-running-feature` are linked from other step files; steps.tsv titles for 1.4, 3.13, 3.11 are linted. | `modules/implementation-waves.md:11`, `:174`; `references/steps.tsv:74`, `:92`, `:96` |
| constraint | Journeys are full-path only; ids stable; evidence keyed by JRN id. | `references/steps.tsv:66-69`; `assets/report.md:49-55` |

## Not found

- "test purpose" anywhere; "test surface" only in pr-quality references (`codebase-design.md:63`). Reported by retrieval.
- Code that reads known-bad evidence or checks assertion failures. Reported by retrieval.
- Tests asserting the tests-in-tasks text, `in task`, `phase-1-known-bad` or the assertion bar. Reported by retrieval.
- Doc disagrees with doc: `implementation-waves.md:156` says full-path suites exist because Phase 1 built them; tests in tasks skips Phase 1 builds. Reported by retrieval.
- Module audit: no purpose or surface field anywhere; no per-test perturbation spec; no script judges assertion failures; no full-path journey-to-acceptance-criteria rule. 1.4 record paths at `verification-setup.md:146`, `:164` are still relative (shelf item known-bad-evidence-path.md); `assets/spec.md:26` restates the blanket must-fail rule. Reported by module-audit.
