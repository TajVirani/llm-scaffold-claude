# Codebase map: Done-task exclusion

Affected area: feature-workflow: `.agents/skills/feature-workflow` (scripts/run-toolchain.sh test selection; modules/implementation-waves.md 3.16; modules/implementation-gates.md 3.5); tests: `tests/scripts/run-toolchain.sh`, `tests/run-all.sh`.

## Relevant code

| Item | What it does today | Source |
| --- | --- | --- |
| `run-toolchain.sh` spec root | `spec_root` is `wf_project_root "$cwd"`: for an agent worktree, the owning spec checkout; otherwise the toplevel of `--cwd`. | `.agents/skills/feature-workflow/scripts/run-toolchain.sh:221`; `.agents/lib/workflow-paths.sh:144-158` |
| Scope tasks file | `scope_tasks=$spec_abs/tasks.md`: only the spec checkout's working-tree file is read; no git call. | `run-toolchain.sh:243-246`, `:278-279` |
| Excluded set | With `--task-id` naming a record, or `--exclude-unfinished`, `excl_list` is the `tests` of every record with `.id != TID and .status != "done"`; `own_list` is the task's own `tests`. | `run-toolchain.sh:282-285` |
| Phase 1 list | `phase1_list` is every record's `tests`, any status; used only for the `test` result detail. | `run-toolchain.sh:281`, `:641` |
| Scoped planning | `test_scoped` replaces `test` when own, excluded or changed selectors are non-empty. | `run-toolchain.sh:317-329` |
| Changed set | In an agent worktree, `changed_base` is `git merge-base HEAD spec/<NNN-slug>`; the changed set is the diff from that base plus untracked files. | `run-toolchain.sh:293-305` |
| Expected-failure check | A failing test counts as `expected` when its id or classname equals an excluded selector. | `run-toolchain.sh:67-70`, `:641-643` |
| Tests of done tasks | Done records' `tests` are not excluded, so they run; nothing checks that the done task's merge is in the branch under test. | `run-toolchain.sh:284` |
| Task status writer | `set-task --status` validates `pending|in-progress|done|blocked|split-out`; `done` only from `in-progress` with `--step 3.16`. | `.agents/skills/feature-workflow/scripts/status-transition.sh:98`, `:262-274` |
| 3.16 merge | Per task, in id order: artifacts gate, `git merge --no-ff -m "Merge T<n>: <title>" <branch>`, `set-task --status done --step 3.16`, issue move; then the task branch and worktree are removed. | `.agents/skills/feature-workflow/modules/implementation-waves.md:99-126` |
| Result file head | Each task's `artifacts/T<n>/implementation.yaml` records `head_commit`, the task branch tip the gates ran on. | `.agents/agents/implementation.md` (result block); `.agents/skills/feature-workflow/scripts/check-task-result.sh` |

## Seams and interfaces

| Interface | Shape (signature, type, contract) | Callers | Source |
| --- | --- | --- | --- |
| `run-toolchain.sh` flags | `--spec-dir --task-id [--cwd] --exclude-unfinished --reuse`; the excluded set comes from the spec checkout's `tasks.md`. | implementation-gates 3.5; implementation-waves 3.9, 3.13; sign-off | `run-toolchain.sh:1-30`, `:185-200` |
| `test_scoped` env | `WF_EXCLUDE_TESTS(_FILE)`, `WF_TASK_TESTS(_FILE)`, `WF_CHANGED_FILES(_FILE)`, `WF_CHANGED_BASE`. | the three profiles' `test_scoped` lines | `run-toolchain.sh:43-50`; `.workflow/profiles/test-harness.md:29` |
| `tests/run-all.sh` selection | `--only-file`, `--covering-file`, `--exclude-file`; each name must resolve to a suite or it exits 2. | `test_scoped` in the profiles | `tests/run-all.sh:67-107` |
| Task record fields | `id, status, file, branch, depends_on, touches_core, capability, work_type, predicted_files, size, mode, parallel_with, tests, pr, issue`; no merge-commit or base-sha field. | `set-task` validator; template | `.agents/skills/feature-workflow/assets/tasks.md:28-43`; `status-transition.sh:155-173` |

## Prior decisions

| Decision or item | What it says | Source |
| --- | --- | --- |
| Retrospective 00024, L1 | Keep a done task's Phase 1 tests excluded on a branch that lacks that task's merge; the gap recurred three times in wave 1. | `.workflow/decisions/retrospectives/00024-fewer-stakeholder-asks.md` § Process lessons |
| Task status meaning | `done` means gates passed and the task branch is merged into the spec branch; the code reads only the status string. | `.agents/skills/feature-workflow/assets/tasks.md:48`; `run-toolchain.sh:284` |
| Task branch | Created at wave start, merged `--no-ff`, deleted after the merge. | `.workflow/GLOSSARY.md` § Task branch |
| Deferred: per-task scoped runs | About load now; not about this gap. | `.workflow/deferred/per-task-scoped-runs.md` § Later requests |

## Library options

Not evaluated: no new library named; shell-scripts approves git, jq and yq.

## Module audit

<Added at 0.4.6.>

## Not found

- A field holding a task's merge commit SHA or merged-at time (searched `assets/tasks.md`, the `set-task` validator, implementation-waves 3.16).
- A `tests/scripts/run-toolchain.sh` case for a done task whose merge is absent from the branch (the exclusion cases at lines 499-516 cover only excluded selectors).
