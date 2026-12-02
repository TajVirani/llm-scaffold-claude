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

## 2026-12-01 Sign-off: stakeholder approval (5.5)

- Approval: yes ("Approve both (Recommended)")
- PR description: approved as shown ("Approve both (Recommended)")
- Proposals: all approved ("Approve all (Recommended)")
- Ruling: depends-on-never-filled: fold in. Asked at 5.5.
- Ruling: preflight-doc-gaps: fold in. Asked at 5.5.
- Ruling: preflight-mentions-elsewhere: fold in. Asked at 5.5.
- Ruling: services-start-entry-point: keep for later. Asked at 5.5.
- Ruling: resolve-launch-header-tidy: dropped. Asked at 5.5.
- Ruling: review-targets-preflight-split: dropped. Asked at 5.5.
- Ruling: stale-lineage-reason: dropped. Asked at 5.5.
- Ruling: blank-reason-in-pass-files (Discovered work: blank reason in review pass files): dropped. Asked at 5.5.
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none

## 2026-12-01 Change request (5.6)

- Request: the stakeholder's 5.5 ruling "As recommended (Recommended)" folds in three items found at 5.4, as one change request: depends-on-never-filled (Depends on is never written before the preflight reads it, so a dependent target loses its command at 1.1), preflight-doc-gaps (Preflight step numbering in review-targets.md, 3.16 relaunch header `mode: preflight`, the 2.5 criterion wording, the unread Baseline column, the verification-plan template header and rule line, the Depends on list, the services_up caller lists in rules-setting.sh and README.md:121), and preflight-mentions-elsewhere (1.1-only mentions in launching.md, resolve-launch.sh, rules-setting.sh and check-review-findings.sh; `serve` and `services_up` descriptions in project-setup and run-toolchain.sh; README.md:39). Evidence for each is in its Discovered work entry above and in artifacts/sign-off-5.4/pr-quality.md.
- Kept from the ask, offered again as the recommended answers when the spec returns to 5.5: approval of the work and PR description, proposals P1-P3 approved, the other rulings above, lessons L1-L4 recorded as drafted.
- Nothing was applied: no proposal written, no ruling carried out, no lesson recorded.

Outcome: loop back (5.6 change request)

## 2026-12-01 Questioning round 2 (5.6 change request)

Seeded by the 5.6 change request above. The other folded-in fixes (Preflight step numbering, 3.16 header, 2.5 wording, template header and rule line, one Depends on list, services_up caller lists, 3.16 mentions, `serve` and `services_up` descriptions, README) are unambiguous edits and were not asked.

**Q1. Who fills the Depends on cell?**

- Options: Written with the row at 1.1 (Recommended) · Preflight infers it from a missing input · Talk it through
- Recommended: written with the row, because the writer of the row knows what the feature supplies, and inferring would mistake a typo for future work (review-targets.md:236,239)
- Answer: "Written with the row (Recommended)"
- Decision: D4. At 1.1 each Targets row is written with its Depends on (what the feature supplies that the command needs: a command, script, file or service; or `none`); the preflight marks such a row `depends`, runs nothing for it and keeps its command; the template says only Baseline comes from the preflight.

**Q2. Should the sign-off report show Baseline?**

- Options: Show it in the report (Recommended) · Record it only · Talk it through
- Recommended: show it, because capturing a baseline is for comparing with the final measurement (spec.md Why)
- Answer: "Show it in the report (Recommended)"
- Decision: D5. Sign-off 5.4 copies each row's Baseline from verification-plan.md into a Baseline column of report.md "Targets vs measured"; the preflight no longer claims to read Baseline.

**Last round. If you take every recommendation, this is the settled design. Right?**

- Answer: "Yes (Recommended)"
- Decision: D6. The settled design: D4, D5, the doc-gap fixes and the doc-drift fixes; everything else stays as built.

Facts looked up instead of asked: none.

## 2026-12-01 Impact classification (5.6 change request)

| Part | Classification | Note |
| --- | --- | --- |
| 1.1 Targets rule (verification-setup.md step 2 and the `depends` bullet) | extend | Depends on written with each row (D4); `depends` keeps the command |
| Targets template (assets/verification-plan.md) | extend | header comment and rule line: only Baseline comes from the preflight; one Depends on list |
| review-targets Preflight section | extend | step numbering, no Baseline read, Depends on list |
| 3.16 relaunch (implementation-waves.md) | extend | names the `mode: preflight` header; load budget holds |
| 2.5 criterion (task-breakdown.md) | extend | names running the row's command, not a launch |
| Sign-off report "Targets vs measured" (sign-off.md 5.4, assets/report.md) | extend | Baseline column (D5) |
| services_up caller docs (rules-setting.sh, README.md) | extend | review-targets named as a direct caller |
| 3.16 and serve/services_up mentions (launching.md, resolve-launch.sh, check-review-findings.sh, project-setup docs, run-toolchain.sh, README.md) | extend | wording only |

## 2026-12-01 Assumed: dependencies Phase 1 supplies

- Step: 0.4.6
- Question: Module audit: a Depends on that 1.2 supplies (the harness builds a coverage command after the preflight) is never rechecked before 4.3. Recheck it?
- Answer taken: After the 1.2 merge, 1.2 reruns the preflight for the rows whose Depends on the harness now supplies, as 3.16 does for a wave.
- Why safe to assume: It is the goal's own rule ("first check as soon as it exists") applied to the one supplier 3.16 does not cover; verification-setup.md is outside the load budget.

## 2026-12-01 Assumed: a service in Depends on

- Step: 0.4.6
- Question: The agent checks Depends on by file existence and `command -v`; how is a service checked?
- Answer taken: A row whose Depends on names a service is `depends` at 1.1; the 3.16 (or 1.2) rerun that names it checks it by running its command.
- Why safe to assume: The command run is the check the preflight already does; no new probe.

## 2026-12-01 Assumed: a Baseline read at 3.16

- Step: 0.4.6
- Question: A row checked at 3.16 takes a value measured after feature code merged into Baseline. Keep it?
- Answer taken: Yes; it is the first value the row can have. Its Baseline cell names where it was read, e.g. `<value> (3.16)`.
- Why safe to assume: A dependent target has no pre-feature value; labelling it keeps the comparison honest.

## 2026-12-01 Conflict check (0.4.7, 5.6 change request)

- No conflict with the goal or the placement. Out of scope noticed: the Preflight step numbering is already a folded-in fix; the 5.4 copy list missing Command is fixed in the same edit as the Baseline column (current work).

## 2026-12-01 Exit gate (0.6, 5.6 change request)

- Scope: Open Questions empty; nothing deferred (services-start-entry-point is kept for the backlog at 5.9).
- System impact: codebase-map.md has the 5.6 module audit; the five stale extracts are replaced by what the code says.
- Data changes: data-model.md classifies the Targets row (Baseline, Depends on) and the report row.
- Testable objectives: four new End state lines, each with a journey (JRN-006 to JRN-009).

## 2026-12-01 Phase 1 re-entry (5.6 change request)

- 1.1: baseline_revision and the four Targets rows kept; no new target (the load-budget row covers the 3.16 edit).
- 1.2: one new suite per new task, because a suite owned by a done task cannot hold red tests without failing the 3.9 gate: lint/preflight-depends-docs (feature-workflow step files and assets), lint/review-targets-preflight-steps-docs (agent), lint/preflight-mentions-docs (feature-workflow scripts and references), lint/setup-preflight-docs (project-setup and README). The 2.5 pin in lint/target-preflight-docs (the old "run the preflight for target" wording) is dropped there and re-expressed in lint/preflight-depends-docs.

## 2026-12-01 Assumed: interfaces under test (5.6 change request)

- Step: 2.3 (drafted at 1.2)
- Question: Which seam does each new slice's tests drive?
- Answer taken: a doc lint over the files each slice changes (lint/preflight-depends-docs for T5, lint/review-targets-preflight-steps-docs for T6, lint/preflight-mentions-docs for T7, lint/setup-preflight-docs for T8). Each catches the required phrases and the removed wording; it misses whether an agent follows the text, as the first pass's doc lints did.
- Why safe to assume: every fix in the change request is a doc or comment edit; the existing seams already prove the code paths.

## 2026-12-01 Breakdown (5.6 change request)

- Shown in: the 1.2 update, beside the harness build
- Slices:
  - T5 Depends on, Baseline in the report, 3.16 header and 2.5 wording (feature-workflow, agent-docs): `modules/verification-setup.md` 1.1 step 2, the `depends` bullet and the 1.2 rerun; `assets/verification-plan.md` comment, rule line and Depends on list; `modules/sign-off.md` 5.4 and `assets/report.md` Baseline column (and Command in the copy list); `modules/implementation-waves.md` 3.16 header within the load budget; `modules/task-breakdown.md` 2.5 criterion. JRN-006, JRN-007, JRN-008. Blocked by none. M: 6 files, about 80 lines; one slice because D4 and D5 and the 3.16 and 2.5 fixes are one path through the step files the main session reads.
  - T6 review-targets Preflight steps (agents, agent-docs): Preflight steps told apart from Method steps, no Baseline read, `depends` keeps the command, inputs table. JRN-006, JRN-008 (agent parts). Blocked by none. S: 1 file, about 30 lines; the agents module is its own owner.
  - T7 Preflight named in scripts and references (feature-workflow, shell-scripts): `scripts/rules-setting.sh`, `scripts/resolve-launch.sh` `when`, `scripts/check-review-findings.sh`, `scripts/run-toolchain.sh:127`, `references/launching.md`. JRN-009 (feature-workflow part). Blocked by none. S: 5 files, about 20 lines; shell-scripts work type apart from T5's step files.
  - T8 Preflight named in project-setup and README (project-setup, agent-docs): `project-setup/modules/profiles.md`, `assets/profiles/TEMPLATE.md`, `assets/profiles/examples/e2e-browser.md`, `modules/files.md`, `assets/docs/rules.md`, `README.md`. JRN-009 (rest). Blocked by none. M by file count (6 files, about 15 mechanical lines); README has no owning module and goes with the other setup docs.
  - No edges: the four touch different files; the phrases each must carry are fixed by the change request and the Phase 1 suites.
- Waves: wave 2: T5, T6, T7, T8. No predicted-file overlap with each other; `tests/README.md` is not predicted by any task (Phase 1 adds the rows).
- hitl tasks: none
- Size: within the project defaults: 8 tasks, about 18 non-test files predicted
- Breakdown written (2.5-2.6, 5.6 change request): T5-T8 added; task-waves exit 0, every overlap ordered by depends_on, no warnings; validator true; budget-check --predicted 8 of 10 tasks, 27 of 30 predicted files (summed per task); tracker skipped.

## 2026-12-01 Review cycle 2

- 3.9 after wave 2: 5245 passed, 0 failed (100 suites), artifacts/gate-3.9-w2.
- The 5.6 loop back starts a new review cycle at pass 1; the first cycle's pass files moved to artifacts/review/cycle-1/pass-1/ so the new pass-1 does not overwrite them (the triage rows above still name the old paths).

## 2026-12-01 Triage, review pass 1 (cycle 2)

| Id | Source lens | Finding | Location | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- | --- |
| F4 | RE-1 | The project-setup docs and the README name the target preflight at 1.1 only, not its 3.16 rerun, against End state "names 3.16 beside 1.1". | `.agents/skills/project-setup/modules/profiles.md:25`, `assets/docs/rules.md:82`, `assets/profiles/TEMPLATE.md:34`, `assets/profiles/examples/e2e-browser.md:103`, `README.md:39` | low | The lines as merged (grep shows no 3.16); a project author still learns the one thing to act on (`serve` must work before feature code exists), so wording only. | patch (applied directly: low wording-only) |

Failed lenses: none
Gaps: no live target preflight has run yet (end-state, not_verifiable; settled by the first real 1.1 preflight on a later spec); load budget as a number is the targets lens's row (Load budget kept: pass); the targets lens ran its lint rows without sourcing isolation.env (as in cycle 1; the rows read no isolation value).
Outcome: clean, to sign-off
- Patched directly: F4 (15b54c3)

## 2026-12-01 Discovered work: preflight-services-failure-path

- Found at: step 5.4 by pr-quality (complexity, cycle 2). Kind: bug
- Problem and evidence: in a preflight, a `services_up` failure has two routes. `.agents/agents/review-targets.md:49` (setup) sends it to step 6, which `:233` maps to P6, skipping P1 and P2 (no Targets read, no row marked `depends`); `:238` (P3) handles the same failure by marking every row not yet `depends` as `not_runnable`, which assumes P1 and P2 ran. The two routes give different result files, and P6 (`:245`) needs one entry per row.
- Assessment and ruling: to ask (convoluted), recommended fold in because it is a defect in this change's own agent text and the fix is one clause in `:233` (in a preflight, a `services_up` failure in the setup runs P1 and P2, then is handled at P3).

## 2026-12-01 Sign-off: stakeholder approval (5.5)

- Approval: yes ("Approve both (Recommended)")
- PR description: approved as shown ("Approve both (Recommended)")
- Proposals: all approved ("Approve all (Recommended)")
- Ruling: preflight-services-failure-path: fold in. Asked at 5.5.
- Ruling: services-start-entry-point: keep for later. Asked at 5.5.
- Ruling: resolve-launch-header-tidy: dropped. Asked at 5.5.
- Ruling: review-targets-preflight-split: dropped. Asked at 5.5.
- Ruling: stale-lineage-reason: dropped. Asked at 5.5.
- Ruling: blank-reason-in-pass-files (Discovered work: blank reason in review pass files): dropped. Asked at 5.5.
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none

## 2026-12-01 Change request (5.6)

- Request: the stakeholder's 5.5 ruling "As recommended (Recommended)" folds in preflight-services-failure-path: in a preflight, a `services_up` failure has two routes in `.agents/agents/review-targets.md` (`:49` sends it to step 6, which `:233` maps to P6, skipping P1 and P2; `:238` handles it at P3 after P1 and P2). Fix: one clause in `:233` so a preflight's setup failure still runs P1 and P2 and is handled at P3. Evidence in its Discovered work entry above and in artifacts/sign-off-5.4/pr-quality.md.
- Kept from the ask, offered again as the recommended answers when the spec returns to 5.5: approval, P1-P3, the other rulings, L1-L4 as drafted.
- Nothing was applied.

Outcome: loop back (5.6 change request)

## 2026-12-01 Questioning round 3 (5.6 change request)

Seeded by the 5.6 change request above. The frontier holds no decision: the stakeholder's ruling names the fix (one clause in review-targets.md:233).

- Decision: D7. In a preflight, a `services_up` failure during the setup does not jump to P6: the agent runs P1 and P2 (read the targets, mark `depends` rows), then handles the failure at P3 (every row not yet `depends` is `not_runnable` with the reason), then P5 and P6. Confirmed by the stakeholder's 5.5 ruling "As recommended (Recommended)", which named this fix; not asked again.

## 2026-12-01 Impact classification (second 5.6 change request)

| Part | Classification | Note |
| --- | --- | --- |
| review-targets Preflight intro (`.agents/agents/review-targets.md:233`) | extend | a setup `services_up` failure runs P1 and P2, then P3 (D7) |

No data-model change. No second module audit: the part is one sentence in a file the 5.6 audit already covered.

## 2026-12-01 Exit gate (0.6, second 5.6 change request)

- Scope: Open Questions empty; nothing deferred.
- System impact: codebase-map.md "Module audit (5.6 change request)" covers review-targets.md; no stale extract.
- Data changes: none.
- Testable objectives: one new End state line and JRN-010.
- Phase 1 and breakdown (second 5.6 change request): lint/preflight-services-route-docs merged (05eb41c), 1.4 red on assertions; T9 added, blocked by T6; task-waves exit 0, no warnings; validator true; tracker skipped.

## 2026-12-01 Review cycle 3

- 3.9 after wave 3: 5248 passed, 0 failed (101 suites), artifacts/gate-3.9-w3.
- Cycle 2's pass files moved to artifacts/review/cycle-2/pass-1/.

## 2026-12-01 Triage, review pass 1 (cycle 3)

| Id | Source lens | Finding | Location | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- | --- |
| F5 | RE-1 | Lines that name the target preflight still give 1.1 only, or no step, against End state "names 3.16 beside 1.1"; the cycle-2 patch missed them. | `.agents/skills/project-setup/modules/files.md:44`; `scripts/run-toolchain.sh:127`; `README.md:121` | low | The lines as merged; wording only, no reader acts differently. | patch (applied directly: low wording-only) |
| F6 | RE-2 | The cycle-2 patch set the 3.16 rerun beside "before any feature code exists", but 3.16 runs after feature code merges. | `project-setup/modules/profiles.md:25`, `assets/profiles/TEMPLATE.md:34`, `assets/profiles/examples/e2e-browser.md:103`, `assets/docs/rules.md:82`, `README.md:39` | low | The lines as merged; the timing is wrong in the text only. | patch (applied directly: low wording-only) |
| F7 | RS-1 | The comment above `SERVICES_STRAIGHT_TO_P6` restates the grep below it. | `tests/lint/preflight-services-route-docs.sh:27` | low | readable-code.md R3 (quoted in the pass file). | patch (applied directly: readable-code breach) |

Failed lenses: none
Gaps: no live target preflight has run yet (end-state; settled by the first real 1.1 preflight on a later spec); the targets lens ran its lint rows without sourcing isolation.env (the rows read no isolation value).
Outcome: clean, to sign-off
- Patched directly: F5, F6, F7 (efa1b74)

## 2026-12-01 Discovered work: preflight-blocked-rerun-overwrites

- Found at: step 5.4 by pr-quality (complexity, cycle 3). Kind: bug
- Problem and evidence: `.agents/agents/review-targets.md:238` (P3) marks "every row not yet `depends`" `not_runnable` on a blocked start; on a rerun whose task line names some rows, P1 has copied every other row unchanged, so a blocked rerun overwrites those rows' baselines and reasons, and the next rerun copies the overwritten entries forward. The P3 wording dates from the first build (T3); T9's single route makes it reachable for a `services_up` failure too.
- Assessment and ruling: to ask (convoluted), recommended fold in because it is this change's own agent text and the fix is one phrase in P3 (only the rows this run checks become `not_runnable`; copied rows keep their entries).

## 2026-12-01 Sign-off: stakeholder approval (5.5)

- Approval: yes ("Approve both (Recommended)")
- PR description: approved as shown ("Approve both (Recommended)")
- Proposals: all approved ("Approve all (Recommended)")
- Ruling: preflight-blocked-rerun-overwrites: fold in ("Fold in (Recommended)"). Asked at 5.5.
- Ruling: services-start-entry-point: keep for later (standing ruling, restated in the ask). Asked at 5.5.
- Ruling: resolve-launch-header-tidy, review-targets-preflight-split, stale-lineage-reason, blank-reason-in-pass-files: dropped (standing rulings, restated in the ask). Asked at 5.5.
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none

## 2026-12-01 Change request (5.6)

- Request: the stakeholder's 5.5 ruling "Fold in (Recommended)" folds in preflight-blocked-rerun-overwrites: on a blocked preflight rerun whose task line names some rows, P3 in `.agents/agents/review-targets.md:238` marks every row not yet `depends` as `not_runnable`, overwriting the rows P1 copied unchanged. Fix: one phrase in P3 so only the rows this run checks become `not_runnable` and copied rows keep their entries.
- Kept from the ask: approval, P1-P3, the other rulings, L1-L4 as drafted.
- Nothing was applied.

Outcome: loop back (5.6 change request)

## 2026-12-01 Questioning round 4 (5.6 change request)

The frontier holds no decision: the stakeholder's ruling names the fix.

- Decision: D8. On a blocked start (a `services_up` failure, a URL that already answers, a build not ready), P3 marks `not_runnable` only the rows this run checks that are not yet `depends`; rows P1 copied unchanged from the existing result file keep their entries. Confirmed by the stakeholder's 5.5 ruling "Fold in (Recommended)", which named this fix; not asked again.

## 2026-12-01 Impact classification (third 5.6 change request)

| Part | Classification | Note |
| --- | --- | --- |
| review-targets Preflight P3 (`.agents/agents/review-targets.md:238`) | extend | a blocked start marks only the rows this run checks (D8) |

No data-model change; no module audit (one phrase in a file the 5.6 audit covered).

## 2026-12-01 Exit gate (0.6, third 5.6 change request)

- Scope: Open Questions empty; nothing deferred. System impact: covered by the 5.6 module audit. Data changes: none. Testable objectives: one End state line and JRN-011.
- Phase 1 and breakdown (third 5.6 change request): lint/preflight-blocked-rerun-docs merged (88b902b), 1.4 red on assertions; T10 added, blocked by T9; validator true; task-waves exit 0; budget-check --predicted 10 of 10 tasks, 29 of 30 predicted files (summed per task), within.

## 2026-12-01 Review cycle 4

- 3.9 after wave 4: 5251 passed, 0 failed (102 suites), artifacts/gate-3.9-w4.
- Cycle 3's pass files moved to artifacts/review/cycle-3/pass-1/.

## 2026-12-01 Triage, review pass 1 (cycle 4)

| Id | Source lens | Finding | Location | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- | --- |
| F8 | RS-1 | About 15 lines list where the target preflight runs as "1.1 and 3.16" and leave out the 1.2 rerun the fold-in added (claimed as Shotgun Surgery). | review-targets.md:3; check-review-findings.sh:12,43; launching.md:40,68; rules-setting.sh:30,46; resolve-launch.sh:87; run-toolchain.sh:127; project-setup profiles.md:25, files.md:44, rules.md:82, TEMPLATE.md:34, e2e-browser.md:103; README.md:39,121 | low | The lines as merged; wording only: verification-setup 1.2, the one place that acts, has the rerun. The repetition itself is what JRN-009 required (the Phase 1 suites pin 3.16 in those lines), so the smell part is not routed. | patch (applied directly: low wording-only) |

Failed lenses: none
Gaps: no live target preflight has run yet (settled by the first real 1.1 preflight on a later spec); the targets lens ran its lint rows without sourcing isolation.env (the rows read no isolation value).
Outcome: clean, to sign-off
- Patched directly: F8 (89f7cd54)

## 2026-12-01 Sign-off: stakeholder approval (5.5)

- Approval: yes ("Approve both (Recommended)")
- PR description: approved as shown ("Approve both (Recommended)")
- Proposals: all approved ("Approve all (Recommended)")
- Ruling: services-start-entry-point: keep for later ("As recommended (Recommended)"). Asked at 5.5.
- Ruling: resolve-launch-header-tidy: dropped. Asked at 5.5.
- Ruling: review-targets-preflight-split: dropped. Asked at 5.5.
- Ruling: stale-lineage-reason: dropped. Asked at 5.5.
- Ruling: blank-reason-in-pass-files: dropped. Asked at 5.5.
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none
- 5.9: services-start-entry-point kept for later (B1 in .workflow/specs/work-backlog/00025-runnable-targets-at-setup.md); the four dropped items get nothing beyond their rulings.
