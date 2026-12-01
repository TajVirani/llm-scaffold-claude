# Phase 2: Task breakdown

You cut the spec into **tracer-bullet** tasks and write them as the `tasks.md` index plus one task file each, every task with its seam, module, predicted files, size, mode and blocking edges. You are done when the breakdown and its waves have been shown to the stakeholder with their reasons, every slice is specifiable and has a seam, every predicted-file overlap is an edge or a `parallel_with` you decided, `tasks.md` passes the schema validator with a wave for every task and a task file for every record, the files are committed on the spec branch, and the task count and predicted files are within the spec's size budget.

Everything here runs in the main session at spec status `ready-for-dev`. Call the scripts from the project root exactly as written below, with the repo-relative `.agents/skills/feature-workflow/scripts/` prefix (sandboxed projects exclude these exact command lines). Mark the phase as you enter it (`.agents/skills/feature-workflow/scripts/status-transition.sh step .workflow/specs/NNN-slug 2.1`) so a resumed session returns here.

## 2.1 Split into vertical slices

Read `spec.md` (capabilities and constraints), `data-model.md` (what is created, extended or refactored, and the migration order), `verification-plan.md` (journeys), `codebase-map.md` (seams and module findings), the `## Ownership` and `## Shared core` blocks of `.workflow/rules.md`, and the `## File locations` section of each profile in `.workflow/profiles/`. Use `.workflow/GLOSSARY.md` terms in titles.

Draft the slices:

- Each slice cuts a narrow but complete path through every layer it needs (schema, API, UI, tests), is verifiable on its own, and fits one fresh context window.
- One slice works in one module (a key under `modules` in the Ownership block), because one implementation agent owns one module (3.3).
- Respect the profiles' file-location rules, so a slice does not straddle two work types without need.
- Prefactoring comes first: "make the change easy, then make the easy change".
- Migrations follow the order in `data-model.md`.
- A **wide refactor** (one mechanical change whose blast radius spans the codebase) is the exception: sequence it expand, then migrate in batches, then contract, each its own task, each batch blocked by the expand and the contract blocked by every batch.
- Give each slice its blocking edges: the slices that must be done before it can start.
- Name the capability each slice serves: a `CAP-###` from `spec.md`, or its provisional `CAP-NEW-<slug>`. A prefactoring slice names the capability it unblocks.
- **Predict its files**: the repo-relative paths or globs it will create or change, tests included, from `codebase-map.md` and the profile File locations. A Phase 1 harness or suite file counts only when the slice edits it.
- **Size it** from the prediction: `files` (predicted file count), `est_lines` (estimated changed lines) and `points`: **S** up to 5 files and 150 lines, **M** up to 15 files and 400 lines, **L** beyond either or too big for one fresh context window. L is a split signal: split the slice yourself; an L slice stays whole only when no split leaves each piece verifiable on its own, and the breakdown gives that reason.
- **Set its mode**: `hitl` when it needs a human decision, credential or manual step mid-task (the orchestrator asks before launching it, 3.3), otherwise `afk`. A decision you can settle now is settled now, not left to a `hitl` task.

**Overlaps.** Derive the provisional waves from the edges (a slice with no blockers is wave 1; otherwise 1 + the highest wave among its blockers; 2.5 recomputes them by script), then compare `predicted_files` pairwise (glob intersection) among the slices of each wave. Each overlap becomes an edge from the lower id to the higher, so the two never share a wave, unless you decide from the predicted-file overlap that they can run in parallel: the shared files are ones each slice changes in separate places (a shared test file where each adds its own cases, say). Then each lists the other in `parallel_with`, they share the wave and are merged in id order (3.16), and the breakdown shows the pair with that reason. Recompute the waves after adding edges and repeat until no wave holds an overlap without an edge or a `parallel_with`.

**Discovered work.** Breaking the spec down can surface work the spec did not agree to: a bug in the code a slice would build on, a refactor the agreed slices do not need, a slice that would spread into another module, a decision nobody here can make. Prefactoring the spec's own capabilities need is a slice; anything else is not. Never add it as a slice: load [discovered-work.md](discovered-work.md) with origin node `2.1`. It assesses the item first. An item that is no blocker is routed at once (one log line, or a `to ask` entry for the stakeholder's batched question): continue the breakdown. When 2.1 asks a split or a `hitl` question, that ask carries the batched question (00.25). A blocker goes through 00.21: continue the breakdown after 00.28 (or follow it to discovery).

**Show the breakdown.** Verification setup drafts it while the Phase 1 builds run ([1.2](verification-setup.md#12-harness-and-ci-checks)): when `design-log.md` already holds a **Breakdown** entry, take the breakdown from there and change only what Phase 1 changed (a Phase 1 test no slice turns green, a discovered-work item that reshapes a slice), showing each change in the next update. Otherwise draft it now. First pick each slice's seam by the [2.3](#23-interfaces-under-test-agreed) rules and log the set as one **Assumed** entry. Then show the breakdown in your next update to the stakeholder as a numbered list, each entry with title, blocked by, what it delivers end to end, module, seam (2.3), capability and predicted files, followed by the waves table (the `## Waves` table of `assets/tasks.md`: wave, task, size points with files and lines, mode, overlaps and how each was settled), with a reason for each choice: why the slices are cut where they are, why each edge gates its task, why an L slice stays whole, why each overlap is an edge or a `parallel_with`. Log it as a **Breakdown** entry in `design-log.md` and go on: the shown breakdown stands unless the stakeholder objects, and an objection changes the breakdown and is shown again. Ask only two things, each as one question in that update: an over-budget split (below) and, for each `hitl` task, whether it really needs a human. Settle 2.2 while you draft; the 2.3 seams come only as that Assumed entry. The size budget is never asked: 2.5 writes the project defaults.

**Predicted over budget?** Before you show the breakdown, total the draft yourself: the slice count, and the sum of each slice's predicted `files` less its predicted entries that are tests (the profiles' `test_patterns`). Compare them with the project defaults (no block: 10 tasks, 30 changed files):

```bash
awk '/^## /{f=($0 ~ /^## Size budget[[:space:]]*$/); next} f && /^```ya?ml/{y=1; next} y && /^```/{exit} y' .workflow/rules.md | yq -o=json '.size_budget'
```

Over either limit, ask the split question, with both figures and a split proposal, and wait for its answer before 2.5: the slices that leave as separate pieces of work (none that a capability's success line, a journey or a Phase 1 test needs, and none a staying slice depends on) and the figures after the split. Options: "Split as proposed (Recommended)": each piece leaves the draft and becomes one line on this spec's backlog list through [00.26](discovered-work.md#0026-add-the-backlog-line), kind `budget-split`, origin node the step you are at (1.2, 2.1 or 2.6). "Keep as one spec": 2.5 raises the budget to the predicted figures. When no slice can leave, recommend Keep. Log the answer as the Breakdown entry's `Size:` line.

**Done when:** the list and the waves table have been shown with their reasons and logged, any split or `hitl` question has its answer, every slice has predicted files, size and mode, and no wave holds an overlap without an edge or a `parallel_with`.

## 2.2 Specifiable?

A slice is specifiable when its acceptance criteria can be written from `spec.md`, `design-log.md` and `verification-plan.md` alone, with no decision left open. A slice that needs a decision nobody has made is not.

**No:** set status `draft` and load `modules/questioning-loop.md`, carrying the open decisions as the first questions of its frontier:

```bash
.agents/skills/feature-workflow/scripts/status-transition.sh status .workflow/specs/NNN-slug draft --step 2.2
```

## 2.3 Interfaces under test agreed?

Each slice's seam is the public interface its tests will drive. Prefer an existing seam to a new one, the highest seam that reaches the behaviour, and as few seams across the feature as possible. Do not ask: 2.1 picked the seams by these rules before showing the breakdown and logged them as one **Assumed** entry ([conventions](../references/conventions.md#asking-the-stakeholder)), each with one line on what it catches and what it misses, shown with the breakdown. Log a new Assumed entry only for a seam Phase 1 changed, and show it in the next update. No test is written at a seam the stakeholder objected to.

**No** (the seam needs an interface change discovery has not settled): set status `draft` and load `modules/questioning-loop.md` with the seam question:

```bash
.agents/skills/feature-workflow/scripts/status-transition.sh status .workflow/specs/NNN-slug draft --step 2.3
```

## 2.4 Modifies shared core?

Read the shared-core globs:

```bash
awk '/^## /{f=($0 ~ /^## Shared core[[:space:]]*$/); next} f && /^```ya?ml/{y=1; next} y && /^```/{exit} y' .workflow/rules.md \
  | yq '.shared_core.paths'
```

A slice that must change a path matching them gets `touches_core: true`, and its task file's **Notes** states the shared-core change it needs as a request: the change at the shared-core interface and the contract its consumer needs. The orchestrator hands these requests to `integration` between waves, in batches of one work type each. Implementation agents never change shared core.

## 2.5 Write the tasks.md index, the task files and the dependency graph

1. **Set the step.** `tasks.md` and the task files under `tasks/` are created or replaced only at 2.5 (or 0.3.20 on the light path):

   ```bash
   .agents/skills/feature-workflow/scripts/status-transition.sh step .workflow/specs/NNN-slug 2.5
   ```

2. **Write the budget into `spec.md`.** Edit its frontmatter `budget:` line (Edit, never Bash) to the project defaults read at 2.1, `budget: {max_tasks: <n>, max_changed_files: <n>}`, without asking. When the Breakdown entry's `Size:` line says the stakeholder kept an over-budget breakdown as one spec, raise each limit it crossed to the predicted figure, for this spec only; that line is its log. Leave `status` and every other key alone. Step 2.5 admits this write; on Codex run `.agents/skills/feature-workflow/scripts/check-write.sh --cwd "$PWD" --path .workflow/specs/NNN-slug/spec.md --proposed <file with the new content>` first.

3. **Write the task files**, one per slice, never one combined file: `.workflow/specs/NNN-slug/tasks/T<nn>-<slug>.md` from `assets/task.md`, numbered `T01`, `T02`, ... in dependency order (blockers first), `<slug>` kebab-case from the title. Each holds what to build, seam, acceptance criteria, predicted files, Phase 1 tests (step 5), size, mode and notes; delete the template comment. Each journey the task proves is an acceptance criterion carrying its id and the purpose and surface from `## Journeys`, so the implementer knows what rule its test answers to and where it runs; a journey with Surface `existing` names the check that proves it. For each `## Targets` row of `verification-plan.md` whose Depends on is not `none` and whose Baseline still reads `n/a (depends)` (the 1.2 rerun fills what the harness supplies), the task that supplies that thing gets the acceptance criterion "the command of target <row> runs against what this task builds": the implementer runs that row's command itself, never a preflight launch, and 3.16 relaunches the preflight once the task merges.

4. **Write the index `.workflow/specs/NNN-slug/tasks.md`** from `assets/tasks.md`. One record per slice in the `tasks:` frontmatter, ids `T1`, `T2`, ... matching the task-file numbers, with `status: pending`, `work_type: null` (the orchestrator classifies at 3.1), `depends_on` from the edges (overlap edges included), `touches_core` from 2.4, `capability`, `title`, `module`, `seam`, `file: tasks/T<nn>-<slug>.md`, `branch: task/NNN-slug/T<nn>-<slug>`, `predicted_files`, `size`, `mode`, `parallel_with` (the pairs 2.1 decided, else `[]`), `tests` (step 5) and `pr: null`. The body carries no per-task text: fill the `## Waves` table (wave from step 7, size, mode, overlaps) and the Mermaid graph, and delete the template comment. After this write, task records change only through `status-transition.sh set-task`.

5. **Assign every Phase 1 test to exactly one task** in its record's `tests` list: the tests that task turns green. Test-to-task assignment, test file placement and shared test files are your call, never asked: when two tasks add cases to one shared test file, 2.1 settled that overlap as an edge or a `parallel_with`. The list of Phase 1 tests is the set of new tests recorded red in the 1.4 known-bad runs under `.workflow/specs/NNN-slug/artifacts/phase-1-known-bad/` (`harness.json`, the e2e results beside it), the 1.2 and 1.3 records naming which suite each belongs to; the browser tests are also the Check column of `## Journeys` in `verification-plan.md`. Write each as a selector the owning profile's test runner understands (a test file path, a test id or a name pattern such as `@JRN-003`). Every Phase 1 test appears in exactly one task's `tests`; a test no task turns green means a slice is missing (back to 2.1). Omit `tests` on a task that owns none. With [tests in tasks](verification-setup.md#tests-in-tasks) there are no Phase 1 tests: write each journey into the acceptance criteria of the task whose capability it proves instead, and give no task `tests`. run-toolchain.sh uses the lists to exclude the red tests of unfinished tasks from each task's `test` run and from the 3.9 gate.

6. **Validate the records** with the yq validator in `assets/tasks.md` ("Read and validate with yq"); it must print `true`. Every `file` must exist: `yq --front-matter=extract '.tasks[].file' .workflow/specs/NNN-slug/tasks.md | while read -r f; do [ -f ".workflow/specs/NNN-slug/$f" ] || echo "missing $f"; done` prints nothing.

7. **Derive the waves** with the overlap check, and check the graph has no cycle or unknown id:

   ```bash
   .agents/skills/feature-workflow/scripts/task-waves.sh --spec-dir .workflow/specs/NNN-slug
   ```

   It prints the waves, a Mermaid graph, the overlap table and the 2.1 waves table, then warnings (`--json` for the same as one object). Its overlap rule: two tasks overlap when some path could match a pattern from each of their `predicted_files` (identical strings, a literal matched by a glob, or two globs that can match a common path; `dir/` means `dir/**`; two different literal paths never overlap). An overlapping pair not already ordered through `depends_on` gets an implied edge from the lower id to the higher, unless both list each other in `parallel_with`; a `parallel_with` listed by one side only is a warning and the edge stays. The script never writes `tasks.md`.

   - **Exit 0, no implied edges:** the waves must match the table 2.1 showed; copy them into `## Waves` and the edges into the Mermaid graph under `## Dependency graph`. Waves are derived, never stored as a key.
   - **Exit 0 with implied edges:** 2.1 missed an overlap. Add each implied edge to the record's `depends_on` (or, when the pair can run in parallel by the 2.1 rule, list each in the other's `parallel_with` and show it in the next update), write the files again and re-run this step.
   - **Exit 2:** a cycle, an unknown id or a duplicate id (reason on stderr): fix the edges in 2.1 and write the files again. Exit 1 is an environment error: stop and report it.

Task issues are not filed here: a split at 2.6 can still remove tasks, so they are filed once 2.6 passes.

**Done when:** `spec.md` carries `budget`, the validator prints `true`, every record's task file exists, `task-waves.sh` exits 0 with no implied edges and no warnings, and every Phase 1 test is in exactly one task's `tests`. Then 2.6.

## 2.6 Within the size budget (task count and predicted files)?

One check before any code is written: the task count, and the sum of the predicted `size.files` of the tasks less each task's `predicted_files` entries that are tests (the profiles' `test_patterns`), against `budget`. Nothing is counted from git here.

```bash
.agents/skills/feature-workflow/scripts/status-transition.sh step .workflow/specs/NNN-slug 2.6
.agents/skills/feature-workflow/scripts/budget-check.sh --spec-dir .workflow/specs/NNN-slug --predicted
```

It prints `{max_tasks, tasks, max_changed_files, changed_files, over[], source, basis, target, merge_base, excluded, files, test_files}`, with `changed_files` the predicted sum less predicted tests (`basis: "predicted"`, `excluded.tests` the files subtracted, `test_files` the test entries).

- **Exit 0 (within):** file the task issues, then commit.
  1. **File the task issues.** Set step 2.5, since the task file's Tracker issue line is a task-file write. For each task in id order, file its tracker issue under the spec's issue and record the URL it prints, then add the task file's Tracker issue line (`assets/task.md` says where). On `skipped: no tracker` record and add nothing; a task that already holds an `issue` is not filed again. Then set step 2.6 again.

     ```bash
     .agents/skills/feature-workflow/scripts/status-transition.sh step .workflow/specs/NNN-slug 2.5
     .agents/skills/issue-tracking/scripts/issue-tracker.sh create-task "$(yq --front-matter=extract '.tracker_issue // ""' .workflow/specs/NNN-slug/spec.md)" .workflow/specs/NNN-slug/tasks/T<nn>-<slug>.md
     .agents/skills/feature-workflow/scripts/status-transition.sh set-task .workflow/specs/NNN-slug T<n> --issue <the printed URL>
     .agents/skills/feature-workflow/scripts/status-transition.sh step .workflow/specs/NNN-slug 2.6
     ```

  2. **Commit** the breakdown on the spec branch so every task branch forks with its task file: `git add .workflow/specs/NNN-slug && git commit -m "Tasks for NNN-slug"` (only spec-folder files; the size budget never counts them). Then load `modules/implementation-setup.md`.
- **Exit 2 (over):** the 2.1 total missed something; never block. When the Breakdown entry's `Size:` line already says kept as one spec, do not ask again: set step 2.5, raise `budget` in `spec.md` to the JSON figures, log that as an **Assumed** entry, and run 2.6 again. Otherwise take the figures back to the [2.1 split question](#21-split-into-vertical-slices) as its split proposal, write the answer at 2.5, then run 2.6 again.
- **Exit 1:** stop and report the environment error; never skip the check.

**Done when:** `budget-check.sh --predicted` exited 0, with a tracker every task record holds its `issue`, and the breakdown is committed on the spec branch.
