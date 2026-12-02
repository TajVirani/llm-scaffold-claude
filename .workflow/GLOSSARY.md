# llm-scaffold

An agent-agnostic scaffold for coding-agent skills and hooks, living in `.agents/`. This glossary holds the workflow 2.0 vocabulary.

## Language

### Project knowledge

**Tier A**:
Authored project knowledge that cannot be derived from code: `.workflow/GLOSSARY.md`, capabilities, rules, the decision log, the review lessons and the work profiles, all under the target's `.workflow/` folder. The source of truth; agent-proposed, human-approved.
_Avoid_: Docs, wiki

**Placement ADR**:
The decision record that says which module owns a change and why, written before requirements are settled.
_Avoid_: Placement note

**Term gate**:
A point in discovery where a new or ambiguous term must be agreed with the stakeholder and written to `.workflow/GLOSSARY.md` before work continues.
_Avoid_: Naming check

**Deferred handoff**:
Shelving an out-of-scope item as one file in `.workflow/deferred/` with a back-link to its originating spec, so a later feature can pick it up.
_Avoid_: Parking lot, TODO list

**Session handoff**:
One local, uncommitted file that a fresh session reads to carry on the work of a session that ended or reset its context. It holds what the conversation knew that no artifact records, and points to the rest.
_Avoid_: Handoff alone (clash with **Deferred handoff**), handover, session notes

**Review lesson**:
A lesson a retrospective recorded for the Phase 4 review: a symptom to look for in a set of paths, with the spec it came from and the date, one entry per lesson in the project's review-lessons file (**Tier A**). The standards lens (`review-standards`), or the combined review on the light path, checks every change against them. A lesson a rule, a lint or a profile checklist line already enforces is not one.
_Avoid_: Pitfall, watch item, recurrence check, review rule

**Term list**:
The canonical term names from a glossary, without their definitions, printed by a script and loaded in place of the whole glossary. A definition is looked up by name only when a term in play matches one on the list.
_Avoid_: Glossary index, term map (clash with the glossary map)

### Work classification

**Work type**:
The kind of work a task is (for example frontend or test harness). Each work type has one **work profile**.
_Avoid_: Task category

**Work profile**:
The per-work-type file of operating instructions for coding agents: file locations, approved libraries, language rules, toolchain commands and a mini-review checklist. Injected whole into the agent's launch.
_Avoid_: Persona, config

**Task type**:
The kind of sub-agent a launch runs, one per agent definition: retrieval, library-evaluation, fact-lookup, module-audit, implementation, integration, profile-mini-review, review-standards, review-end-state, review-targets, review-combined, standards-discovery. Not the same as **work type**.
_Avoid_: Agent role

**Model map**:
The project-owned table, `.workflow/model-map.yaml`, that gives each **task type** one row: its model tier, the model alias per host and why. It is the only source of a launch's model.
_Avoid_: Model config

**Launch header**:
The fenced YAML block at the start of every sub-agent launch prompt, naming the **task type** and the fields that type requires.
_Avoid_: Prompt preamble

### Flow

**Router**:
The feature-workflow `SKILL.md`: it finds the feature's state, sizes a new request and loads the one **Step file** the spec's status and **Step marker** name. It holds no phase logic.
_Avoid_: Entry skill, dispatcher, main skill

**Step file**:
One file of feature-workflow steps that the **Router** or another step file loads when the work reaches those steps, read whole and followed. A file split into parts gives several step files.
_Avoid_: Module, phase module, stage file

**Workflow conventions**:
The rules every **Step file** follows for status changes, the **Step marker**, guarded writes, the **Progress line** and sub-agent launches, kept in one file that the **Router** and the step files point to.
_Avoid_: Common rules, shared rules (clash with shared core)

**Light path**:
The short route for a small, clear request: three facts clean (no intent gaps, no irreversible actions, small footprint) lead to a one-task plan and straight to implementation against the existing suites. It is decided at 0.3.20, never at intake, and has one combined review and a five-line report.
_Avoid_: Fast track, quick mode, small path

**Full path**:
The complete route for any request that does not qualify for the **light path**: discovery, verification setup, task breakdown, implementation, review and sign-off.
_Avoid_: Heavy path, medium path

**Large path**:
The planning route for a request whose route is unknown at intake, or that discovery finds is several features: it explores and settles the subject across sessions and emits several ordered specs, each of which then takes the **light path** or the **full path**. It plans; it never builds. A large but well-understood change stays on the full path.
_Avoid_: Epic mode, roadmap mode, planning mode

**Initiative**:
The planning unit a **large path** creates: the subject's goal, its exploration record (what is known, unknown and decided) and the ordered specs it emits. An initiative plans; its specs build.
_Avoid_: Epic, map, program, roadmap, theme

**Slice**:
A planned part of an **initiative** that becomes exactly one spec once its questions are settled and the stakeholder confirms it. A slice is not a spec until it is emitted.
_Avoid_: Child spec, sub-spec, stream, planned spec

**Initiative question**:
One recorded uncertainty inside an **initiative**: a research question that agents answer, or a decision the stakeholder makes. It may depend on other questions or on an emitted spec, and it stays open until settled.
_Avoid_: Ticket, decision ticket, research ticket

**Deeper prompt**:
The stakeholder-agreed rewrite of a feature request (the ask one level up, its goals, downstream work, tools and gotchas, scope unchanged) that the questioning loop takes as its input. Produced at step 0.3.22.
_Avoid_: Expanded prompt, pre-grill

**Frontier**:
The open decisions whose prerequisites are all settled, so the questioning loop can ask them now; recomputed after every round and asked together in one round. Implementation waves use the same word for the pending tasks whose dependencies are all done.
_Avoid_: Answerable set, question queue

**Questioning round**:
One ask in the questioning loop that puts the whole **Frontier** to the stakeholder at once, each question with options and a recommended answer. Called a round for short inside the questioning loop.
_Avoid_: Question batch, grill round

**Deep dive**:
A discussion of one question from a **Questioning round**, held with the stakeholder on its own because they chose to talk it through rather than pick an option.
_Avoid_: Deferred question, follow-up question

**Step marker**:
The gitignored per-spec file recording the workflow step the spec is currently at (and, while blocked, where it blocked from). Write guards read it to decide what may be written.
_Avoid_: Progress file

**Progress line**:
The line that leads every orchestrator update to the stakeholder: the phase and the step's position in it, counted on the spec's path (`Phase 1 of 6 · step 23 of 47 — Discovery: Compute the frontier (0.3.8)`). Display only; derived from the **Step marker**, never stored (D84).
_Avoid_: Status line (the host's context bar), progress bar

### Branches and tasks

**Spec branch**:
The branch `spec/NNN-slug` that carries all of one spec's work, created off main at 1.1 (0.3.20 on the light path) and checked out in the spec's **Spec worktree**. Red by design from the Phase 1 commit until the last wave merges; reaches main only through the sign-off PR or local merge, and is deleted with the safe `git branch -d` once merged (D85, D111, D112).
_Avoid_: Feature branch, integration branch

**Spec worktree**:
The git worktree `.workflow/.spec-worktrees/NNN-slug` inside the main checkout, on the **Spec branch**, that one spec runs in from 1.1 (0.3.20 on the light path) until sign-off removes it. The main checkout stays on its own branch, so several specs run in one clone (D111).
_Avoid_: Spec clone, feature worktree

**Spec checkout**:
The checkout that holds one spec's step marker, `artifacts/` and agent worktrees, and where the orchestrator's session works: its **Spec worktree**, or the main checkout for a spec started before spec worktrees. Scripts find it with `wf_project_root` in `.agents/lib/workflow-paths.sh`, which maps an **Agent worktree** to the checkout it sits in (D111).
_Avoid_: Main checkout (only the repository's first worktree), project root (ambiguous)

**Session worktree**:
A git worktree the host creates for one whole session, outside the workflow, such as Claude Code desktop's `.claude/worktrees/<name>` on a `claude/<name>` branch. It is neither the main checkout, a **Spec worktree** nor an **Agent worktree**; a session in one resumes a spec by moving into that spec's **Spec worktree**.
_Avoid_: Isolation worktree (Claude Code's `isolation: "worktree"` for one sub-agent launch), desktop worktree, Claude worktree

**Task branch**:
The short-lived branch `task/NNN-slug/Tnn-<slug>` one implementer works on, on both paths, in its own **Agent worktree** under the **Spec checkout**'s `.workflow/.worktrees/`, forked from the **Spec branch** tip at wave start, merged back `--no-ff` and deleted after the merge (D85, D111).
_Avoid_: Worktree branch, feature branch

**Task file**:
The Markdown file `tasks/Tnn-<slug>.md` that holds one task's body (what to build, seam, acceptance criteria, predicted files, size, mode). The `tasks.md` index holds the task's record; the task file holds what the implementer reads (D85).
_Avoid_: Ticket, task section

**Agent worktree**:
The git worktree under the **Spec checkout**'s `.workflow/.worktrees/<name>` that the orchestrator creates for one coding launch (a Phase 3 task, a Phase 1 build or an integration batch), named `s<NNN>_t<N>`, `s<NNN>_phase_1_<work type>` or `s<NNN>_integration_<work type>`. The worktree guard confines the agent to it.
_Avoid_: Task worktree (Phase 1 and integration are not tasks), named worktree, isolation worktree (Claude Code's own `isolation: "worktree"`)

**Worktree setup**:
The scripted step that creates a **Spec worktree** or an **Agent worktree** and makes it ready to run and test: the project's dependencies installed, its gitignored config copied in, and the spec's isolation values set.
_Avoid_: Provisioning, bootstrap (names the greenfield bootstrap order), environment setup

**Result file**:
The one YAML file a coding or review sub-agent (implementation, integration, profile-mini-review) writes under `<spec_dir>/artifacts/<id>/` in the **Spec checkout**, holding its structured result for the orchestrator to check by script. Not a Phase 4 lens's pass file.
_Avoid_: Return file, output file, result block (the block is its content)

**Browser-suite evidence**:
The files the evidence-capture hook copies from one browser-suite run into the spec's `artifacts/`, filed by run and journey: screenshots, traces, videos, console and network logs, the run's JSON report and an evidence index.
_Avoid_: Browser evidence, e2e evidence, e2e results

**Browser-suite run output**:
The files the browser suite's runner writes in the project itself on every run: its results folder and its HTML report. The source **Browser-suite evidence** is copied from.
_Avoid_: Test results, e2e output, run artifacts

**Artifacts gate**:
The check `check-merge-artifacts.sh` runs before every merge into the spec branch (1.2, 1.3, 3.2, 3.16). It refuses a branch or commit that adds, changes or deletes anything under `<spec_dir>/artifacts/` since its merge-base with the spec branch.
_Avoid_: Merge gate (too broad), artifacts check

**Target preflight**:
The review-targets agent launched with `mode: preflight` at verification setup (1.1), and again at the wave merge (3.16) for rows whose dependency a merged task supplied. It runs each Targets row's command once to prove it can run, reads a baseline value when it can, and writes `artifacts/targets-preflight/review-targets.yaml`; it never fails the spec and is not the 4.3 measurement.
_Avoid_: target dry run, targets check, pre-review

**Done folder**:
The folder `.workflow/specs/done/` that a spec moves into once its sign-off PR has merged, with the spec and every task record marked complete. Keeps the top level of `.workflow/specs/` to specs still in flight; a spec in it is read as context only and its number is never reused.
_Avoid_: Spec archive, closed specs, z_ prefix

**Sign-off PR**:
The one PR/MR that merges a **Spec branch** into the main branch, opened at sign-off (5.8). Its description follows the **PR template**, or the project's own PR/MR template when the `pr_template` setting names one. Not a task PR, which only records a **Task branch** merging into the spec branch.
_Avoid_: Feature PR, merge PR, final PR

**PR template**:
The fixed sections a **Sign-off PR** description must fill: link to issue, what changed, why the change, why this approach, things to note, step-by-step test instructions, **Blast radius**, risk and reversibility scores, the areas and seams that changed, and how to undo the PR. Each section is filled from evidence in the spec folder, not claims.
_Avoid_: PR description template, PR body format, MR template

**Tracker issue**:
The issue on the project's GitLab or GitHub tracker that a spec or a task is filed as. A spec's tracker issue gives the spec its number; a task's is a sub-issue (GitHub) or child task (GitLab) of its spec's.
_Avoid_: Ticket, child issue, issue tracker (the **Work backlog** is not on the tracker)

**Issue flow**:
The project's agreed mapping of the three stages a **Tracker issue** moves through (backlog, in progress, done) onto tracker labels or board columns. Its backlog stage is not the **Work backlog**.
_Avoid_: Ticket flow, board flow

**Tracker adoption**:
The one-time move of a project that already has specs onto its tracker: active specs are filed as **Tracker issues** and renamed to their issue numbers, and finished specs in the **Done folder** take the `old_` prefix so their numbers cannot collide.
_Avoid_: Migration (names data-model migrations), retrofit, backfill

### Scope control

**Blast radius**:
Everything outside the changed files that a change can affect if it is wrong: the modules and scripts that call the changed code, the steps that run it, and the target projects that install it. Reported in the **PR template** so a reviewer knows where a failure would show up.
_Avoid_: Impact area, footprint (the light-path test's size measure)

**Discovered work**:
Work found outside a spec's agreed scope while the feature is under way. Agents report it with its proof and never fix it. An unproven report is one log line; a simple fix on the current work goes back to the worker; a blocker is ruled on by the user before anything continues; anything else waits for one batched question, where the user folds it in, keeps it for later on the **Work backlog**, or drops it.
_Avoid_: Scope creep, side quest

**Work backlog**:
The project-level folder of discovered work the user kept for later, and of pieces a size-budget split moved out of a spec: one list per spec, one line per item, each a candidate next feature. Nothing goes on it without the user's ruling.
_Avoid_: Deferred shelf, issue tracker

**Size budget**:
The soft limit on a spec's task count and changed-file count. The changed-file count is the review load of the feature's PR/MR: files a reviewer sees against the main branch that changed since Phase 3 began, minus tests. It keeps a spec's tasks scoped and never stops in-scope work: a breakdown predicted over it is asked about a split when the breakdown is shown, and an overrun during the build is logged and reported at sign-off.
_Avoid_: Quota, cap

## Relationships

- A **Work type** has exactly one **Work profile**; a launch's **Work profile** is chosen from the task's **Work type**.
- A **Task type** is resolved to a model through the **Model map**, using the **Launch header**.
- **Discovered work** the user keeps for later becomes one line on its spec's list in the **Work backlog**; out-of-scope items found during discovery go through a **Deferred handoff** instead.
- A **Size budget** split agreed when the breakdown is shown puts each piece that leaves on its spec's list in the **Work backlog**.
- The **Deeper prompt** is the input from which the questioning loop computes its first **Frontier**.
- Each task has one **Task file** and one **Task branch**, on every path; every **Task branch** forks from and merges into the spec's one **Spec branch**.
- A **Large path** runs on exactly one **Initiative** and emits one or more specs; each emitted spec takes the **Light path** or the **Full path**.
- A spec whose discovery finds several features converts into an **Initiative**; a **Deferred handoff** item that grows large or unclear seeds one.
- An **Initiative** holds many **Initiative questions** and many **Slices**; each **Slice** becomes exactly one spec, and an **Initiative question** may depend on an emitted spec.
- A **Review lesson** is written by the retrospective of exactly one spec and checked by the review-standards (or review-combined) **Task type** on every later spec's review.
- Each spec has one **Sign-off PR**, and its description follows the **PR template**, which reports the change's **Blast radius**.
- Each spec has one **Tracker issue**, and each of its tasks has one under it; every **Tracker issue** moves through the project's **Issue flow**.

## Flagged ambiguities

- "medium path" was used for the **Full path**: resolved, the full path keeps its name; the **Large path** is a planning route, not a larger build route.
- "map" was proposed for the **Initiative**: resolved, "map" already names the codebase map, the **Model map** and the glossary map, so the planning unit is an **Initiative**.
- "module" was used both for a code module that owns paths (`.workflow/rules.md` Ownership) and for a file of workflow steps: resolved, bare "module" means the code module; a file of workflow steps is a **Step file**.
