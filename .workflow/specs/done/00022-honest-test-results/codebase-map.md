# Codebase map: Honest test results

Affected area: feature-workflow (`.agents/skills/feature-workflow/scripts/run-toolchain.sh` and the step files that call it), hooks (`.agents/hooks/post-implementation-audit.sh`), tests (`tests/scripts/run-toolchain.sh`, `tests/hooks/evidence-capture.sh`, `tests/lib/common.sh`, `tests/run-all.sh`).

## Relevant code

| Item | What it does today | Source |
| --- | --- | --- |
| Modes and CLI | `--spec-dir --task-id --cwd --work-type --profile --e2e --skip --exclude-unfinished --reuse --reuse-check --tail --tree-hash`; reuse modes exclusive. | `.agents/skills/feature-workflow/scripts/run-toolchain.sh:143-175` |
| Link check and isolation values | Skipped under `--reuse-check`; a link into another checkout exits 1 before any key runs. | `run-toolchain.sh:184-202` |
| Test scoping inputs | `excl_list` = `tests` of other records not done (all records with `--exclude-unfinished`); `own_list` = this task's `tests`. | `run-toolchain.sh:237-250` |
| Changed set | Only in an agent worktree off the spec branch: diff vs merge-base plus untracked. | `run-toolchain.sh:253-265` |
| Tree hash | Temp-index `write-tree` excluding workflow data folders and unread Tier A files. | `run-toolchain.sh:109-141` |
| Per-key planning | `test` becomes `test_scoped` when own, excluded or changed set present; no `test_scoped` plus excluded set gives `unscoped`. | `run-toolchain.sh:277-295` |
| Whole-record reuse identity | Match: status pass, same `.tree`, every planned key same command and pass, unscoped or same task id. Selection and settings are not compared. | `run-toolchain.sh:307-315` |
| Candidate order and hit | Own record first, then others; on hit copies toolchain.txt, rewrites ids, sets `reused_from`, exits 0. | `run-toolchain.sh:363-389` |
| Per-key reuse | Same tree and command in a passing candidate (scoped only from own record). | `run-toolchain.sh:319-324`, `:390-396` |
| No-code reuse | `test`/`e2e` reused across trees whose diff changes only .md files and blank or whole-line comments. | `run-toolchain.sh:326-359` |
| services_up | Read only when test/e2e really runs; failure skips test/e2e. | `run-toolchain.sh:405-415`, `:482-486` |
| Key execution | `bash -c` with isolation env; `test` gets WF_EXCLUDE_TESTS(_FILE), WF_TASK_TESTS(_FILE), WF_CHANGED_FILES(_FILE), WF_CHANGED_BASE, WF_TASK_ID, WF_IMPL_BASE. | `run-toolchain.sh:423-450` |
| Result statuses | `pass`, `fail`, `skipped`, `unscoped` (warning, not a failure). | `run-toolchain.sh:458-506` |
| Gate outcome | Overall `fail` when a key or services_up failed; digest to toolchain-digest.txt; exit 1. | `run-toolchain.sh:508-532` |
| Stop audit caller | Always `--reuse`; `--skip test` for Phase 1; `--exclude-unfinished` for integration. | `.agents/hooks/post-implementation-audit.sh:217-253` |
| Stop audit exit handling | rc 0 allow; rc 1 blocks with `.digest`; rc 2 warning allow; loop guard writes `audit.json`. | `post-implementation-audit.sh:257-297` |
| This repo's profiles | agent-docs, shell-scripts and test-harness all set `test: tests/run-all.sh` and a `test_scoped` using `--only-file/--covering-file/--exclude-file`. | `.workflow/profiles/*.md` § Toolchain |
| Harness runner | `tests/run-all.sh` prints a suite with no RESULT line by its exit code; suites selected by name. | `tests/run-all.sh:346-357` |
| Suite helpers | `preflight` exits 2; `new_workdir` exits 2 on mktemp failure; `ko` prints FAIL; `finish` prints RESULT. | `tests/lib/common.sh:32-111` |
| Fixture setup gaps | `tests/hooks/evidence-capture.sh:195` appends exclude via a relative `git-common-dir` from the caller's directory; `:197` unchecked `worktree add`; `tests/scripts/run-toolchain.sh:82`, `:84`, `:354` unchecked setup. | as cited |

## Seams and interfaces

| Interface | Shape (signature, type, contract) | Callers | Source |
| --- | --- | --- | --- |
| `run-toolchain.sh` CLI | exit 0 pass or reuse hit; 1 a key failed, link refusal or reuse-check miss; 2 usage/config. | post-implementation-audit.sh:257; implementation.md:85; integration.md:66; implementation-waves.md:166 (3.9); implementation-gates.md 3.5; verification-setup.md:86 (1.4); sign-off.md:46 (5.4), :279 (`--reuse-check`) | `run-toolchain.sh:11-30`, `:94-98` |
| stdout / toolchain.json | `{status, task_id, work_type, profile, cwd, evidence_dir, tree, ran, results[...], digest, warnings?, reused_from?}` | post-implementation-audit.sh (`.digest`); profile-mini-review.md:83; review-standards.md:56; retrospective evidence.md:44 (`.reused_from == null`) | `run-toolchain.sh:91-92`, `:520-526` |
| `--reuse-check` | Prints the hit's task id; exit 0/1. | sign-off.md:279 | `run-toolchain.sh:374-378` |
| toolchain-digest.txt | Written on fail, removed on pass. | post-implementation-audit.sh:270-272 | `run-toolchain.sh:513`, `:516` |
| check-task-result.sh / check-merge-artifacts.sh | Neither reads toolchain.json. | — | `check-task-result.sh:216`, `:244`; `check-merge-artifacts.sh:62` |

## Prior decisions

| Decision or item | What it says | Source |
| --- | --- | --- |
| Pitfall: lint scope | A `tests/*.sh` change linted only under its own profile reached the spec branch red. | `.workflow/decisions/pitfalls.md` lines 18-21 |
| Pitfall: step-list lint and Phase 1 pin | Suite moved from `lint` to scoped `test`. | `.workflow/decisions/pitfalls.md` lines 108-111 |
| Pitfall: tree is not a git id | `tree` is run-toolchain's content hash. | `.workflow/decisions/pitfalls.md` line 78 |
| Retrospective 004 | `test_scoped` not exercised on a spec with unfinished tasks; P1-P3 profile lines applied. | `.workflow/decisions/retrospectives/004-scoped-test-runs.md` |
| Retrospective 00015 | `--reuse-check` skips the link check by design. | `.workflow/decisions/retrospectives/00015-worktree-provisioning.md` |
| ADR-0001 | `tests/run-all.sh` stays a fast offline bash gate. | `.workflow/decisions/adr/0001-project-baseline.md` |
| per-task-scoped-runs.md | Shelf item on the profile side of `test_scoped`; now applied in this repo (stale). | `.workflow/deferred/per-task-scoped-runs.md` |
| concurrency-check-timing.md | Wall-clock limits can turn a green gate red under load. | `.workflow/deferred/concurrency-check-timing.md` |

## Library options

Not evaluated: no new library named; shell-scripts approves bash, jq and yq (yq v4 also reads XML).

## Module audit

Owning module: feature-workflow

| Kind | Finding | Source |
| --- | --- | --- |
| reuse | `--task-id baseline` already writes into `artifacts/baseline/`; run_key writes selection files beside the record, the pattern for `test-failures.txt`. | `scripts/run-toolchain.sh:268`, `:433-436` |
| reuse | A non-record task id in the spec checkout without `--exclude-unfinished` runs plain `test` on the whole suite: the baseline run's selection; `--skip` drops other keys. | `run-toolchain.sh:240-246`, `:257`, `:284`, `:152-155` |
| reuse | `worktree-setup.sh scratch <name> <commit>` builds a worktree at any commit (but a scratch worktree triggers `test_scoped`, so the baseline runs in the spec checkout at 3.1 while HEAD is impl_base_revision). | `scripts/worktree-setup.sh:11-13`; `run-toolchain.sh:257-260` |
| reuse | Descriptive keys are read one at a time and never run; `e2e_report` is the precedent. | `run-toolchain.sh:228-235`, `:270`, `:283-285`, `:88` |
| reuse | yq v4 required with a version check; reads XML. | `run-toolchain.sh:178-179` |
| reuse | Results builder `jq -c '. + [{...}]'` with conditional fields. | `run-toolchain.sh:503-505` |
| gap | Reuse identity (`planned` = {key, command}) ignores selection and settings; a re-run of one gate id after a task status changed reuses the old record. | `run-toolchain.sh:294`, `:309-315`, `:319-324` |
| gap | No-code reuse uses a fixed extension list; no profile input. | `run-toolchain.sh:326-359`, `:397-401` |
| gap | Nothing counts tests: a zero-test run exits 0 and records pass; implementation-gates documents that as intended. | `run-toolchain.sh:491`; `modules/implementation-gates.md:16` |
| gap | No interrupted outcome; no INT/TERM trap; toolchain.txt is truncated first but toolchain.json written last, so an interrupted run leaves an old passing json beside a partial txt that `--reuse` can copy. | `run-toolchain.sh:418`, `:442`, `:491-498`, `:525`, `:310` |
| gap | No baseline: 3.9's bar says every test that passed at impl_base_revision still passes, but a test already failing there fails the gate; 3.1 runs nothing. | `modules/implementation-waves.md:173`; `modules/implementation-setup.md:19` |
| gap | No `selection`, `reused_tree`, `reused_at`; per-key hits set reused_from only on the key; selection files not copied on reuse. | `run-toolchain.sh:383-384`, `:323`, `:520-524` |
| gap | report.md asks for passed/failed/total; the record holds no counts. | `assets/report.md:30-32`; `modules/sign-off.md:49`, `:66` |
| constraint | `unscoped` is named at 3.5 and 3.9; both texts change. | `modules/implementation-gates.md:16`; `modules/implementation-waves.md:169` |
| constraint | Exit contract 0/1/2 stays; new statuses map onto 0 or 1. | `run-toolchain.sh:94-98` |
| constraint | `--reuse-check` at 5.8 must still hit `sign-off-5.4` on an unchanged merge: their selections must compare equal. | `modules/sign-off.md:279-282` |
| constraint | The last-wave 3.9 gate runs unscoped `test`, which 5.4 reuses. | `run-toolchain.sh:314`; `modules/sign-off.md:43` |
| constraint | 3.1 re-runs on resume and rework skips it; baseline capture must be idempotent. | `modules/implementation-setup.md:3`, `:19` |
| constraint | Every `artifacts/*/toolchain.json` is a reuse candidate, a baseline record included. | `run-toolchain.sh:367-369` |
| constraint | `-h` prints the header: the header is the interface doc. | `run-toolchain.sh:161` |
| constraint | A `TODO:` placeholder in a descriptive key is not caught today. | `run-toolchain.sh:298-305` |

## Not found

- `--tree-hash` callers outside run-toolchain.sh. Reported by retrieval.
- Readers of `reused_from` beyond the retrospective selector and tests. Reported by retrieval.
- "reuse identity" and "gate outcome" definitions. Reported by retrieval.
- Doc disagrees with code: `implementation-gates.md` 3.5-3.6 step 9 says `reused_from` is "the evidence dir it came from"; code sets the task id (`run-toolchain.sh:323`, `:383`). Reported by retrieval.
- Suite setup failures are not asserted anywhere; they surface only as later assertion failures. Reported by retrieval.
- Module audit: no JUnit or report parsing, no reuse_inert/selection/baseline list, no INT/TERM trap. Codebase-map's "overall fail only when a key failed": a failing services_up also fails the run (`run-toolchain.sh:476`). Reported by module-audit.
