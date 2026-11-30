---
status: ready-for-dev
baseline_revision: "31f2f0b15e6e4c5914e1c3008fd5928ac3b88268"
spec_branch: spec/00020-backlog-after-sign-off
impl_base_revision: "e7791e9c66a7106625465b81b6d724d0928e995c"
light_path: false
followup_review_recommended: false
deferred: [.workflow/deferred/browser-suite.md]
tracker_issue: ""
budget: {max_tasks: 10, max_changed_files: 30}
---

# Record leftovers found after sign-off in the work backlog

## Why

No piece of work the stakeholder chooses to keep for later should be lost or kept outside the workflow, whatever point of a spec's life it is found at. Today the write guard (`check-write.sh`) admits work-backlog writes only at 00.26 and 5.9, plus 0.1.4 of a spec seeded from an item; once 5.7 sets the spec `done` its step cannot change, and once 5.8 moves it to the Done folder its `.step` is gone. In Commonplace spec 00046 the pre-merge `pr-quality` check found a medium bug and two cleanups after 5.7; the stakeholder chose to keep them for later, every route to the backlog was denied, and the items went into a notes file outside the repo. `pr-quality` had since moved to 5.4, but its findings reached the stakeholder only as known gaps, so they could not be kept for later, and a leftover found during the merge and close or for a finished spec still had nowhere to go. This change routes 5.4 findings through the 5.5 ruling list and gives a `done` spec one narrow, guarded way to gain a backlog line, without weakening the guard for any other write.

## Capabilities

- **CAP-NEW-late-backlog-writes** Leftovers found at or after sign-off can be kept on the work backlog
  - **intent:** The stakeholder can keep for later any discovered work found at sign-off (the 5.4 `pr-quality` findings) or after it (during the merge and close, or for a spec already in the Done folder), and it lands on the spec's work-backlog list.
  - **success:** (1) `pr-quality` writes its report to a path the caller names and gives each finding a `Recommended: fix | keep for later | drop` line, naming nothing in feature-workflow; (2) sign-off 5.4 records each finding as a `to ask` Discovered work entry, the 5.5 list question carries it, and a "keep" ruling is a backlog line after 5.9; (3) `check-write.sh` allows, for an origin spec whose status is `done` (in `.workflow/specs/` or the Done folder), a main-session write that appends exactly one well-formed `- [open]` line with the next `B<n>` and changes nothing else (or creates the list as the template heading plus that one line), and denies it from a sub-agent, without proposed content, or with any other change; (4) every backlog write the guard allows or denies today keeps its verdict; (5) `tests/run-all.sh` passes.

## Constraints

- Sub-agents are still denied every backlog write; the done-spec case is main session only and is checked after every existing rule (D6).
- Nothing under the Done folder is written, and a `done` spec's status and step stay closed: no step is set on a done spec.
- A late append happens only after the stakeholder rules "keep for later" in chat (D8).
- `pr-quality` names nothing in feature-workflow: `standalone-skills` may depend on no module (`.workflow/rules.md` § Ownership, D1).
- The guard's backlog branch keeps running before `require_yq`: the done-spec status read uses sed or awk.
- The allowed backlog steps stay in step in all seven places that name them.
- `check-write.sh` stays under 300 code lines: the done-spec check lives in `scripts/_done-backlog.sh`, sourced by it (D12). The 5.6 change request folds in the eight fixes listed in D13, and the second one the five listed in D15; `done_spec_list_verdict` takes its inputs as arguments.

## Non-goals

- Re-opening a `done` spec or setting a step on one.
- Editing anything under the Done folder, `design-log.md` included.
- Changing how discovered work is assessed or routed before sign-off.
- The CAP-011 wording that says 5.7 refuses open backlog items.
- `pr-quality`'s base branch (`origin/main`) and the missing 00.27 section.

## Success signal

A pr-quality finding at 5.4 that the stakeholder rules "keep for later" at 5.5 is an open line on the spec's backlog list after 5.9; and a leftover the stakeholder keeps after 5.7, before or after the Done folder move, is added as one open line that the guard allows, while the same edit from a sub-agent, or one that changes any other line, is denied. Until the merge that line is committed through `commit-workflow-data.sh` under one subject, and `check-write.sh` stays under 300 code lines.

## Assumptions

- The Assumed entries in [design-log.md](design-log.md): "leftover" means discovered work; the done-spec case sits last in the guard; the pr-quality report shape; numbering, origin node and commit of a late line; how the guard sees a done spec; the hooks pass proposed content for backlog paths; a done spec with no list; 00.26 for a done spec; how a 5.4 finding is classed; committing after the merge; Phase 1 targets; the seams under test. Each offered for veto and kept. A late line's origin node is `5.8` both before and after the Done folder move (design-log "Discovered work: Phase 1 build notes", superseding `done`). From the 5.6 change request: the audit's out-of-scope lines; the change-request seams; edges from the change-request tasks to done tasks. A late line is committed in the spec checkout through `commit-workflow-data.sh` until the spec branch is merged, then in the main checkout ("Supersedes: Assumed: committing a late line"); the rule lives once, in 00.26's done spec variant.

## Links

- Source: GitHub issue [TajVirani/llm-scaffold-claude#6](https://github.com/TajVirani/llm-scaffold-claude/issues/6)
- Codebase map: [codebase-map.md](codebase-map.md)
- Design log: [design-log.md](design-log.md)
- Data model: [data-model.md](data-model.md)
- Verification plan: [verification-plan.md](verification-plan.md)
- Tasks: [tasks.md](tasks.md)
- Proposals: [proposals.md](proposals.md)
- Report: [report.md](report.md)

## Known gaps

- Gate skipped (3.10 browser suite): this repo has no browser suite; every journey is a harness check. Handoff: [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md)
