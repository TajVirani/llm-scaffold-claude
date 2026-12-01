# Design log: Runnable targets at verification setup

Spec: [spec.md](spec.md)

## 2026-11-29 Origin: initiative 001-workflow-audit-fixes, slice S4

- Initiative: .workflow/initiatives/001-workflow-audit-fixes
- Slice: S4 Runnable targets at verification setup
- Binding decisions:
  - IQ1: Yes, these 6 (Recommended). (Question: "Split the audit into six slices, one spec each, built in order in one session: S1 honest test results (items 2, 3, 9), S2 test purpose and surface (items 4, 10), S3 fewer stakeholder asks (item 1), S4 runnable targets at verification setup (item 5), S5 evidence tied to its run (items 6, 7), S6 resumable close through publication (item 8)?")
  - IQ2: Shelve it (Recommended). (Audit item 12 is shelved as .workflow/deferred/agent-behaviour-evals.md.)

## 2026-11-29 Deeper prompt

**Ask:** Find unusable target measurements while the verification plan is written, not at final review.

**Goals:**
- At 1.1 every Targets command is exercised cheaply in the spec worktree: prerequisites, inputs, service readiness and output format.
- A baseline value is captured when possible and recorded with the target.
- A target that needs something the feature supplies records that dependency and gets its first check as soon as it exists.
- The independent final measurement at 4.3 stays.

**Downstream:** none known (initiative 001, D2)

**Tools and technologies:** no preference beyond the shell-scripts profile (initiative 001, D2)

**Gotchas:** none known beyond audit.md (initiative 001, D2)

**Not asked for:** Changing which targets a spec must have, or the harness-run lint target rule (.workflow/deferred/harness-run-lint-target.md).

**Original request:** "Use this as the basis for a journey, write out all the specs and run our implementation."

Revisions: first restatement.

Agreement: pending, asked in the first questioning ask

## 2026-11-29 Assumed: placement

- Step: 0.3.4
- Question: Which module owns the change?
- Answer taken: feature-workflow (verification-setup 1.1, verification-plan asset, implementation-waves) with the review-targets agent definition; no placement ADR.
- Why safe to assume: No new module or boundary.

## 2026-11-29 Assumed: failing preflight

- Step: 0.3.8
- Question: What happens when a target command fails its preflight?
- Answer taken: Fix the command at 1.1 and run it again; a target that still cannot run gets its reason in place of the command now, so the gap is visible before any build.
- Why safe to assume: Moves an existing outcome earlier; nothing new blocks.

## 2026-11-29 Assumed: baseline column

- Step: 0.3.8
- Question: Where does the baseline value go?
- Answer taken: A Baseline column in the Targets table, with the preflight output under artifacts/targets-preflight/.
- Why safe to assume: Additive column; the lens ignores it.

## 2026-11-29 Assumed: services claim

- Step: 0.3.8
- Question: review-targets.md says services are up from 3.9, but a reused 3.9 run starts none. Fix?
- Answer taken: The lens and the preflight start services through services_up themselves before serving.
- Why safe to assume: Fixes a doc-vs-code mismatch the map found; no behaviour removed.

## 2026-11-29 Questioning round 1

Asked in one combined chat round with the five other specs of initiative 001. Stakeholder's whole answer: "yes to all".

**Q0. Keep these assumptions?**

- Options: Keep them all · name a veto
- Recommended: Keep them all
- Answer: "yes to all"
- Offered for veto: placement; failing preflight; baseline column; services claim; vetoed: none

**Q1. Pass this deeper prompt on as written?**

- Options: Yes · Change it
- Recommended: Yes
- Answer: "yes to all"
- Decision: D1. The 2026-11-29 Deeper prompt is agreed.

**Q2. Who runs the target preflight at 1.1?**

- Options: A: review-targets agent in a preflight mode writing artifacts/targets-preflight/; a feature-dependent target gets its first check right after the providing task merges · B: the main session
- Recommended: A, because the lens already knows serve, measure and stop (codebase-map.md, review-targets start procedure)
- Answer: "yes to all"
- Decision: D2. A.

**Last round. If you take every recommendation, this is the settled design. Right?**

- Answer: "yes to all"
- Decision: D3. Settled design confirmed as one feature; written to spec.md at 0.3.19.

## 2026-11-29 Impact classification

| Part | Classification | Note |
| --- | --- | --- |
| Targets table | extend | Baseline and Depends on columns |
| review-targets agent | extend | preflight mode, starts services itself |
| launch header / resolve-launch | extend | mode: preflight for review-targets |
| 1.1 step | extend | preflight launch and fix loop |
| 3.16 wave merge | extend | first check of dependent targets |
| check-review-findings.sh | extend | accepts preflight result file |

## 2026-11-29 Assumed: linking a target to the work it waits for

- Step: 0.4.6
- Question: Module audit: a 1.1 Depends on cell cannot name a task id (tasks exist from 2.5, tasks.md forbids new keys). How is the dependency tracked?
- Answer taken: Depends on names what the feature supplies (a command, script or service), not a task id; 2.5 writes 'run the preflight for target <row>' into the acceptance criteria of the task that supplies it; 3.16 reruns the preflight for every row whose Depends on now exists.
- Why safe to assume: Keeps the decided behaviour (first check as soon as it exists) without a schema change; reversible text.

## 2026-11-29 Assumed: preflight file shape

- Step: 0.4.6
- Question: The checker needs a pass dir or field and accepts only pass, fail, not_measurable. How is the preflight file validated?
- Answer taken: check-review-findings.sh recognises the targets-preflight/ path as preflight, needs no pass number there, and accepts runnable, baseline, depends, not_runnable; a Codex task name s<NNN>_review_targets_preflight.
- Why safe to assume: Contained in the checker and launching table; 4.3 files are unchanged.

## 2026-11-29 Exit gate (0.6)

- 0.4.7: no conflict with the goal or the placement; the module audit's blocking notes are settled as Assumed entries above.
- Scope, system impact, data changes and testable objectives are clear: spec.md Non-goals and Open Questions, codebase-map.md Module audit, data-model.md, verification-plan.md End state and Journeys.

## 2026-12-01 Targets filled (1.1)

- Spec worktree created on `spec/00025-runnable-targets-at-setup`; baseline_revision cacc148675df1e6d49412876a68ce5009f1dc1d8.
- Four Targets rows: script lint, test lint, doc lints, load budget. No new threshold assumed: each comes from a profile or ADR-0004.
- Every command was run once on the baseline from the spec checkout: script lint exit 0, test lint exit 0, doc lints exit 0 (129 passed), load budget exit 0 (new-feature start 41,366 of 45,000 bytes; implementation resume 54,933 of 55,000).
- Finding: the implementation resume has 67 bytes of headroom, and this spec adds a 3.16 step to `modules/implementation-waves.md`, which that load counts. The task that edits 3.16 must offset its growth in that file (trim or move text to the step that uses it, as ADR-0004 says); raising the limit is not in scope.

## 2026-12-01 Assumed: journey purpose and surface

- Step: 1.1
- Question: The Journeys table predates the Purpose and Surface columns spec 00023 added. What are they?
- Answer taken: Every journey is Purpose `changed` (new behaviour) and Surface `harness` (doc lints and script tests); no browser journey, so 1.3 is skipped.
- Why safe to assume: Each journey reads a doc or runs a script; none has a running application to drive.

## 2026-12-01 Assumed: interfaces under test

- Step: 2.3 (drafted at 1.2)
- Question: Which seam does each slice's tests drive?
- Answer taken: T1 `resolve-launch.sh` (its requirements output and payload check; catches the header shapes accepted and denied, misses nothing the pre-launch hook adds, since the hook calls it). T2 `check-review-findings.sh` on a file path (catches the preflight file's shape and reason rule; misses whether review-targets writes that shape). T3 and T4 a doc lint over the step files, the agent definition and the template (catches the required phrases and paths and the removed 3.9 claim; misses whether an agent follows them).
- Why safe to assume: Each is an existing seam the neighbouring suites already drive; no new interface.

## 2026-12-01 Breakdown

- Shown in: the 1.2 update, beside the harness build
- Slices:
  - T1 Preflight launch header (resolve-launch.sh, references/launching.md task-name row s<NNN>_review_targets_preflight; JRN-002), blocked by none. Module feature-workflow, shell-scripts. Cut alone because it is the one launch-contract change and is verifiable by its own script test.
  - T2 Preflight result file checked (check-review-findings.sh accepts artifacts/targets-preflight/review-targets.yaml with runnable, baseline, depends, not_runnable and a reason for the last two; rules-setting.sh services_up doc names the lens and preflight; JRN-003), blocked by none. Module feature-workflow, shell-scripts. Separate from T1: different script, different journey.
  - T3 review-targets knows preflight (.agents/agents/review-targets.md: preflight procedure, starts services through services_up itself, output path, stale 3.9 claim removed; updates tests/lint/review-escalation-docs.sh, which pins the old services wording; JRN-004), blocked by none. Module agents, agent-docs. The agents module is its own owner, so it is its own slice.
  - T4 1.1 preflight step, template columns and 3.16 check (modules/verification-setup.md 1.1 launch, fix loop and reason rule; assets/verification-plan.md Baseline and Depends on columns; modules/implementation-waves.md 3.16 first check of a dependent target, offset in the same file to hold the 55,000-byte implementation-resume budget; modules/task-breakdown.md 2.5 acceptance-criteria line; modules/review-triage.md line on starting services; tests/lint/stakeholder-asks-docs.sh if it pins the 1.1 wording; JRN-001, JRN-005), blocked by none. Module feature-workflow, agent-docs. M: about 6 files, 150 lines; one slice because the 1.1 rule, the template it fills and the 3.16 check that reads it are one path.
  - No edges: the four touch different files and each journey passes on its own slice; the names they share (`mode: preflight`, the output path, the result values) are fixed in spec.md and data-model.md.
- Waves: wave 1: T1, T2, T3, T4. No predicted-file overlap.
- hitl tasks: none
- Size: within the project defaults: 4 tasks, about 10 non-test files predicted

## 2026-12-01 Phase 1 builds

- 1.2 merged (phase-1-test-harness, e7c47e5): new suite lint/target-preflight-docs (JRN-001, 004, 005); new cases in scripts/resolve-launch (JRN-002) and scripts/check-review-findings (JRN-003). The build reports `tests/lint/review-escalation-docs.sh:62-63` and its `tests/README.md` row pin the old review-targets services wording (T3 updates them), and `tests/lint/stakeholder-asks-docs.sh:165-166` needs the 1.1 threshold line to keep "assume and log" (T4).
- 1.3 skipped: no journey with a browser surface

## 2026-12-01 Assumed: one doc-lint suite per task

- Step: 2.5 (back to 1.2)
- Question: lint/target-preflight-docs holds JRN-004 (T3, agents module) and JRN-001 and JRN-005 (T4, feature-workflow), but a task's `tests` selector is a whole suite and each Phase 1 test belongs to one task. How is it assigned?
- Answer taken: Split JRN-004 into its own suite, tests/lint/review-targets-preflight-docs.sh, in a second round of the 1.2 build; 1.4 is re-run for the two doc suites.
- Why safe to assume: Same checks, moved between files; S3 split JRN-004 the same way for the same reason.
- 1.2 round 2 merged (b9725f1): JRN-004 moved into lint/review-targets-preflight-docs; 1.4 re-run on both doc suites passes (record.md).

## 2026-12-01 Breakdown written (2.5-2.6)

- Phase 1 changed the breakdown: T3 also updates tests/README.md; T4 needs no review-triage.md change, so it is S (4 files, about 100 lines). Each task owns one Phase 1 suite: T1 scripts/resolve-launch, T2 scripts/check-review-findings, T3 lint/review-targets-preflight-docs, T4 lint/target-preflight-docs.
- task-waves.sh: one wave, no overlaps, no warnings. budget-check.sh --predicted: 4 of 10 tasks, 9 of 30 files; within. Tracker: skipped, no tracker.
- Proposal for 5.3: a glossary term "Target preflight" (review-targets run at 1.1 with mode: preflight).

## 2026-12-01 Discovered work: blank reason in review pass files

- Found by: profile-mini-review of T2 (artifacts/T2/mini-review-r1.yaml, out_of_scope_noticed), origin node 3.7.
- Problem: T2 made check-review-findings.sh refuse a whitespace-only `reason` on every measurement row, review pass files included; T2's task file says a review pass file keeps its current rules.
- Evidence: a pass-1 review-targets.yaml with one not_measurable row whose reason is three spaces gives rc=0 at c61e04b and rc=1 ("measurements[0].reason: missing or empty, required when not_measurable") at c750b10; check-review-findings.sh:178.
- Ruling: current work. T2 limits the whitespace check to the preflight file in a 3.8 fix round.
- The underlying gap (a review pass file accepts a whitespace-only reason on a not_measurable row, at the baseline too) is out of scope: to ask (out of scope). Recommendation: drop; it predates this spec and no lens writes a blank reason.

## 2026-12-01 Merge route

task_review is pr, but open-task-pr.sh printed `skipped: gh not installed` for T1; task PRs are skipped and tasks merge locally into the spec branch, as in 00022.

## 2026-12-01 Triage, review pass 1

| Id | Source lens | Finding | Location | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- | --- |
| F1 | RE-1 | Before a preflight rerun (1.1 or 3.16) the main session renames `review-targets.yaml` to `review-targets-r<k>.yaml`, but a preflight that names rows copies every other row's entry "from the existing result file", which the rename has just removed; a 3.16 rerun cannot keep the rows it does not check. | `.agents/skills/feature-workflow/modules/verification-setup.md:63`; `.agents/agents/review-targets.md:235` | medium | verification-setup.md:63 "Before every rerun, here or at 3.16, rename the earlier file to `review-targets-r<k>.yaml`"; review-targets.md:235 "copy every other row's entry from the existing result file unchanged". Developer harm: the first 3.16 rerun on a spec with a dependent target. | patch (rework, T4): copy the earlier file to `review-targets-r<k>.yaml` instead of renaming it, so the plain file stays for the agent to copy unnamed rows from |
| F2 | RS-1 | The comment above `reason_given` restates the line under it and gives no reason for treating preflight and pass files differently. | `.agents/skills/feature-workflow/scripts/check-review-findings.sh:170` | low | readable-code.md R3 (quoted in the pass file): a comment that says what the next line does is a breach. | patch (applied directly: readable-code breach) |
| F3 | (gap) | Load budget as a number | lint/workflow-load-size | settled | `tests/run-all.sh -v --suite lint/workflow-load-size`: implementation resume 54,884 bytes (limit 55,000); new-feature start 41,366 (limit 45,000). | none |

Failed lenses: none
Gaps: whether a live review-targets agent follows the Preflight section (end-state, not_verifiable; settled by the first real 1.1 preflight on a later spec); review-targets ran its lint rows without sourcing isolation.env because this session's worktree isolation refused it (targets, not_checked; the same sourcing exists at the baseline, review-targets.md:91; the rows read no isolation value).
- Patched directly: F2 (7649485)
Outcome: rework 1 of 5

## 2026-12-01 Discovered work: depends-on-never-filled

- Found at: step 5.4 by pr-quality (doc conformance, Tier 1; orphan check). Kind: bug
- Problem and evidence: Depends on is never written before the preflight that reads it. `verification-setup.md:34` (1.1 step 2) does not ask for it, `assets/verification-plan.md:44` says "Baseline and Depends on come from the 1.1 preflight", and `review-targets.md:236` marks a row `depends` only "when the Depends on cell names something absent"; with the cell empty, a missing script fails the prerequisite check (`review-targets.md:239`) as `not_runnable`, `verification-setup.md:59` fixes and reruns once, then replaces the command with the reason. A dependent target loses its command and never reaches 2.5 or 3.16, contrary to the spec's success line.
- Assessment and ruling: to ask (convoluted), recommended fold in because the capability's dependent-target path rests on it; the fix is in this spec's own step file, template and agent (1.1 step 2 writes each row's Depends on or `none` with the row; the template says only Baseline comes from the preflight; the `depends` bullet keeps the cell; optionally a missing prerequisite the feature will supply is `depends`).

## 2026-12-01 Discovered work: preflight-doc-gaps

- Found at: step 5.4 by pr-quality (complexity, seam, orphan and doc-drift checks). Kind: bug
- Problem and evidence: wording gaps in this change's preflight docs, each with its anchor in `artifacts/sign-off-5.4/pr-quality.md`: the Preflight steps in `review-targets.md:229-244` reuse Method step numbers, so "go to step 6" is ambiguous on a blocked run; `implementation-waves.md:127` never says the 3.16 relaunch carries `mode: preflight`; `task-breakdown.md:82` asks an implementer to "run the preflight", a launch it cannot make; the Baseline column is read by nothing (`review-targets.md:28,235`); `assets/verification-plan.md:3,11` does not mention the new columns; the list of what Depends on may name differs (`verification-setup.md:58`, `assets/verification-plan.md:48` vs `review-targets.md:235`); `rules-setting.sh:29-30,43-44` and `README.md:121` do not name review-targets as a direct `services_up` caller.
- Assessment and ruling: to ask (convoluted), recommended fold in because each is a small edit in a file this spec already changes, and two (the 3.16 header, the step numbering) can send an agent down the wrong procedure.

## 2026-12-01 Discovered work: services-start-entry-point

- Found at: step 5.4 by pr-quality (duplicate, complexity and seam checks). Kind: refactor
- Problem and evidence: starting services through `services_up` now lives in three places that already differ: `review-targets.md:46` (from `$PWD`, saved isolation.env), `run-toolchain.sh:399-402,717-721` and `spec-worktree.sh:87` (`stop_services`).
- Assessment and ruling: to ask (scope-expanding), recommended keep for later because a shared entry point changes run-toolchain.sh and spec-worktree.sh, which this spec does not otherwise touch.

## 2026-12-01 Discovered work: resolve-launch-header-tidy

- Found at: step 5.4 by pr-quality (seam and complexity checks). Kind: refactor
- Problem and evidence: `resolve-launch.sh:87` adds a per-shape `values` key a `FORMATS` entry could replace; `--mode` (`:14,129,154`) clashes with the script's own modes and with tasks.md `mode`; each header flag is handled in five places (`:117,129,154,156,257-259`).
- Assessment and ruling: to ask (scope-expanding), recommended drop because it works and is tested; this is a style note, not a defect.

## 2026-12-01 Discovered work: review-targets-preflight-split

- Found at: step 5.4 by pr-quality (complexity check). Kind: refactor
- Problem and evidence: `.agents/agents/review-targets.md` is 286 lines, the largest agent definition (next 197); every 4.3 run loads ~60 lines of preflight it never uses.
- Assessment and ruling: to ask (scope-expanding), recommended drop because the file is under the 300-line threshold and the load lint passes.

## 2026-12-01 Discovered work: preflight-mentions-elsewhere

- Found at: step 5.4 by pr-quality (orphan and doc-drift checks). Kind: bug
- Problem and evidence: docs outside this change's core still describe the preflight or services incompletely: `references/launching.md:40,68`, `resolve-launch.sh:87`, `rules-setting.sh:29`, `check-review-findings.sh:11,43` name 1.1 but not 3.16; `project-setup/modules/profiles.md:25`, `assets/profiles/TEMPLATE.md:34`, `assets/profiles/examples/e2e-browser.md:103`, `run-toolchain.sh:127` say `serve` is used at 4.3 only; `project-setup/modules/files.md:44`, `assets/docs/rules.md:80-82` describe `services_up` as for test and e2e only; `README.md:39` lists review-targets only as a Phase 4 lens.
- Assessment and ruling: to ask (scope-expanding), recommended fold in because this change made each of these docs incomplete; each is a one-clause edit.

## 2026-12-01 Discovered work: stale-lineage-reason

- Found at: step 5.4 by pr-quality (payload bookkeeping). Kind: bug
- Problem and evidence: `upstream-lineage.json:114` says tech-leads-club/agent-skills is named in review-targets.md; no file names it, on main or this branch.
- Assessment and ruling: to ask (out of scope), recommended drop because it predates this change and misleads no agent.

Dropped at 5.4 (pr-quality `Recommended: drop`): `has_words` near `filled` (deliberate split), `JQ_DEFS` placement of two helpers, the `test:` types on `c750b10` and `909f45f`. Not re-recorded: the workflow-data commit subjects, already open as work-backlog 00014-tracker-issue-spec-ids.md#B2.
