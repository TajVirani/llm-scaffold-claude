# Design log: Honest test results

Spec: [spec.md](spec.md)

## 2026-11-29 Origin: initiative 001-workflow-audit-fixes, slice S1

- Initiative: .workflow/initiatives/001-workflow-audit-fixes
- Slice: S1 Honest test results
- Binding decisions:
  - IQ1: Yes, these 6 (Recommended). (Question: "Split the audit into six slices, one spec each, built in order in one session: S1 honest test results (items 2, 3, 9), S2 test purpose and surface (items 4, 10), S3 fewer stakeholder asks (item 1), S4 runnable targets at verification setup (item 5), S5 evidence tied to its run (items 6, 7), S6 resumable close through publication (item 8)?")
  - IQ2: Shelve it (Recommended). (Audit item 12 is shelved as .workflow/deferred/agent-behaviour-evals.md.)

## 2026-11-29 Deeper prompt

**Ask:** Make every gate's test result describe exactly what ran: reuse only a result produced with the same selection and settings, never downgrade an unexplained failure, and keep test fixtures inside themselves.

**Goals:**
- A reused result names the run that produced it and is reused only when the tree, command, test selection and execution settings all match.
- Reuse across changed files happens only for paths a profile declares unable to affect that check.
- A gate records which tests ran and gives an empty selection, an interrupted suite, a known baseline failure, a failure owned by an unfinished task, a new failure and a pass distinct outcomes; only the first passes silently.
- The evidence-capture test fixture writes only inside its own repository and the suite stops when setup fails.

**Downstream:** none known (initiative 001, D2)

**Tools and technologies:** no preference beyond the shell-scripts profile (initiative 001, D2)

**Gotchas:** none known beyond audit.md (initiative 001, D2)

**Not asked for:** Running Athena's workspace suites through completion (an Athena change). Speeding up slow suites (chore/trim-tests).

**Original request:** "Use this as the basis for a journey, write out all the specs and run our implementation."

Revisions: first restatement.

Agreement: pending, asked in the first questioning ask

## 2026-11-29 Assumed: placement

- Step: 0.3.4
- Question: Which module owns the change: feature-workflow (run-toolchain.sh and its step files) with test fixture fixes in tests?
- Answer taken: feature-workflow owns it; the fixture fix stays in tests; no placement ADR (no new module or boundary).
- Why safe to assume: Every changed file stays inside the module that already owns it; undone by moving files, nothing else depends on the choice.

## 2026-11-29 Assumed: reuse identity contents

- Step: 0.3.8
- Question: What must match for a reused result: tree and command only, or also the selection and settings?
- Answer taken: Tree, each key's command, the sorted own, excluded and changed selectors, whether test_scoped ran, the e2e flag and the services_up command.
- Why safe to assume: The audit names exactly these inputs; adding a field only makes reuse rarer, never wrong.

## 2026-11-29 Assumed: evidence source reporting

- Step: 0.3.8
- Question: How does a reused result say where it came from?
- Answer taken: Keep reused_from (task id) and add reused_tree and reused_at; fix implementation-gates.md, which calls reused_from an evidence dir.
- Why safe to assume: Additive fields; existing readers ignore them.

## 2026-11-29 Assumed: harness report in this repo

- Step: 0.3.8
- Question: Does this repo's tests/run-all.sh write the machine-readable report so its own gates use the new outcomes?
- Answer taken: Yes: run-all.sh gains a --junit option writing one testcase per suite, and the three profiles name it.
- Why safe to assume: Same capability, dogfooded here; a profile without the key behaves as today minus the unscoped downgrade.

## 2026-11-29 Assumed: fixture fix

- Step: 0.3.8
- Question: How is the evidence-capture fixture fixed?
- Answer taken: Resolve the common dir inside the fixture repo (git -C), stop the suite on any setup failure, and assert the fixture's exclude got the line; same for the unchecked setup in the run-toolchain suite.
- Why safe to assume: Test-only change; the audit names the exact fix.

## 2026-11-29 Questioning round 1

Asked in one combined chat round with the five other specs of initiative 001. Stakeholder's whole answer: "yes to all".

**Q0. Keep these assumptions?**

- Options: Keep them all · name a veto
- Recommended: Keep them all
- Answer: "yes to all"
- Offered for veto: placement; reuse identity contents; evidence source reporting; harness report in this repo; fixture fix; vetoed: none

**Q1. Pass this deeper prompt on as written?**

- Options: Yes · Change it
- Recommended: Yes
- Answer: "yes to all"
- Decision: D1. The 2026-11-29 Deeper prompt is agreed.

**Q2. How does the runner learn which tests ran and failed?**

- Options: A: optional profile key `test_report` naming a JUnit XML report; outcomes classified from it; without it any nonzero test exit fails · B: exit code only · deep dive
- Recommended: A, because vitest, pytest, Playwright and jest all write JUnit and yq reads XML (codebase-map.md, Library options)
- Answer: "yes to all"
- Decision: D2. A.

**Q3. Tests already failing at the base revision?**

- Options: A: recorded once at 3.1; not a task-gate failure; listed as known gaps in report.md, pr-body.md and the 5.5 ask · B: fail every gate
- Recommended: A
- Answer: "yes to all"
- Decision: D3. A.

**Q4. Wording-only reuse?**

- Options: A: drop the built-in docs-and-comments rule; profile `reuse_inert` globs; this repo lists README.md, PLAN/** and *.html · B: keep the rule
- Recommended: A, because Markdown under .agents/ is what this repo's tests check
- Answer: "yes to all"
- Decision: D4. A.

**Last round. If you take every recommendation, this is the settled design. Right?**

- Answer: "yes to all"
- Decision: D5. Settled design confirmed as one feature; written to spec.md at 0.3.19.

## 2026-11-29 Impact classification

| Part | Classification | Note |
| --- | --- | --- |
| toolchain.json record | extend | adds selection, reused_tree, reused_at, per-key outcome detail; see data-model.md § ToolchainRecord |
| test result status values | extend | adds empty, interrupted, expected, baseline; removes unscoped; see data-model.md § TestOutcome |
| reuse_match / reused_key / no-code reuse | refactor | identity includes selection and settings; cross-tree reuse only via reuse_inert |
| profile Toolchain keys test_report, reuse_inert | create | descriptive keys read by run-toolchain.sh |
| baseline failure list | create | artifacts/baseline/test-failures.txt written at 3.1 |
| tests/run-all.sh --junit | create | JUnit report, one testcase per suite |
| evidence-capture and run-toolchain test fixtures | refactor | setup stays inside the fixture and stops on failure |
| step files calling run-toolchain (3.1, 3.5, 3.9, 5.4) | extend | baseline capture at 3.1; outcomes named at gates and in report.md |

## 2026-11-29 Assumed: interrupted runs leave no reusable record

- Step: 0.4.6
- Question: Module audit: an interrupted run leaves an old passing toolchain.json beside a truncated toolchain.txt that --reuse can copy. Fix here?
- Answer taken: Yes: remove the previous toolchain.json before the first key runs and write it last, and trap INT/TERM to write an interrupted record.
- Why safe to assume: Part of the interrupted outcome this spec builds.

## 2026-11-29 Assumed: which run supplies reused evidence

- Step: 0.4.6
- Question: Candidates are ordered own record first, then by folder name, not time. Order by time?
- Answer taken: Own record first, then newest first by the record's ran_at; reused_at names the supplying run's time.
- Why safe to assume: Only changes which equal record is named; the outcome is the same.

## 2026-11-29 Assumed: baseline capture

- Step: 0.4.6
- Question: Where and when is the baseline captured?
- Answer taken: At 3.1, in the spec checkout while HEAD is impl_base_revision, with run-toolchain --task-id baseline (whole suite, other keys skipped); skipped when artifacts/baseline/test-failures.txt exists; with no test_report the file records 'no report' and baseline classification is off.
- Why safe to assume: Idempotent on resume; a scratch worktree would run test_scoped instead of the whole suite.

## 2026-11-29 Assumed: test counts in the report

- Step: 0.4.6
- Question: report.md asks for passed/failed/total but nothing counts tests. Fill them?
- Answer taken: Yes, from results[].tests when test_report is declared; otherwise the summary line as today.
- Why safe to assume: Additive report detail.

## 2026-11-29 Scope decision: 1.4 known-bad run outcome

- Module audit noted 1.4 judges its run by report, overlapping the new `expected` status. 1.4 is rewritten by spec 00023 (test purpose and surface), which will name the outcome; not deferred, not in this spec.

## 2026-11-29 Exit gate (0.6)

- 0.4.7: no conflict with the goal or the placement; the module audit's blocking notes are settled as Assumed entries above.
- Scope, system impact, data changes and testable objectives are clear: spec.md Non-goals and Open Questions, codebase-map.md Module audit, data-model.md, verification-plan.md End state and Journeys.

## 2026-11-29 Assumed: no performance target

- Step: 1.1
- Question: Set a time threshold for JUnit classification?
- Answer taken: Not measured; one yq read of a small file per run, behaviour proven by JRN-004.
- Why safe to assume: A threshold would not change what is built; a number can be added later.

## 2026-11-29 Assumed: task seams

- Step: 2.3
- Question: Which interface does each task's tests drive?
- Answer taken: T1, T2: the run-toolchain.sh CLI and its toolchain.json (catches reuse and outcome behaviour; misses agent wording). T3: the tests/run-all.sh CLI and its JUnit file. T4: step-file text through a doc lint (catches missing rules; misses whether agents follow them). T5: the project-setup profile template text through the same lint.
- Why safe to assume: Existing, highest seams; Phase 1 tests already drive them.

## 2026-11-29 Breakdown quiz

- Asked at: 1.2, while the Phase 1 harness build ran.
- Slices: T1 reuse identity (run-toolchain.sh; JRN-001-003; M); T2 outcomes, baseline, interrupted (run-toolchain.sh; JRN-004-006; M); T3 run-all --junit (tests; JRN-007; S); T4 step-file text (feature-workflow modules and report asset; JRN-009; S); T5 profile template keys (project-setup; S).
- Edges: T2 after T1 (same file); T4 and T5 after T2. parallel_with: none. hitl: none.
- Offered for veto: interrupted runs leave no reusable record; which run supplies reused evidence; baseline capture; test counts in the report; no performance target; task seams; vetoed: none
- Size: within budget (5 tasks, about 9 non-test files against 10/30).
- Decision: D6. Breakdown approved: "Approve (Recommended)". This repo's profile values (test_report, reuse_inert) go to 5.3 as proposals.

## 2026-11-29 Phase 1: no browser suite

1.3 skipped: this repo has no e2e-browser profile and no journey crosses a browser (.workflow/deferred/browser-suite.md).

## 2026-11-29 Discovered work: Phase 1 build (1.2)

- Item 1 (requirement, can-wait): docs outside feature-workflow still describe the `unscoped` status this spec removes: `.agents/skills/project-setup/modules/profiles.md:24`, `.agents/skills/project-setup/assets/profiles/TEMPLATE.md:31`, `.agents/skills/project-standards/assets/coverage.md:20`, `.workflow/profiles/TEMPLATE.md`. Ruling: current work. T5 (project-setup) takes the two project-setup files and the one-line project-standards wording (same concept, the profile key docs); `.workflow/profiles/TEMPLATE.md` is Tier A and goes to 5.3 as a proposal with the profile values.
- Item 2 (decision, can-wait): the run-toolchain suite already holds JRN-003 and JRN-005 checks from spec 00015, so a grep by JRN id alone mixes specs. Ruling: unproven as a problem; evidence is filed per spec folder and the new checks sit under their own section headers. One line, nothing else.

## 2026-11-29 Known-bad run (1.4)

- Every new harness test failed on an assertion at the Phase 1 merge; record in artifacts/phase-1-known-bad/record.md.
- hooks/codex-adapters died once under the parallel full run and passed alone (97/97); load-sensitive, matching .workflow/deferred/concurrency-check-timing.md.

## 2026-11-29 Assumed: T1 and T2 merged into one task

- Step: 2.1 (re-checked after Phase 1)
- Question: Phase 1 put the reuse and the outcome tests in one suite, tests/scripts/run-toolchain.sh, and this repo's selectors are whole suites, so the suite cannot belong to two tasks. Keep T1 and T2 apart or merge them?
- Answer taken: Merge them into one task (run-toolchain.sh reuse identity and outcomes, M, about 350 lines); the tasks renumber to T1 run-toolchain, T2 run-all --junit, T3 step-file text, T4 profile and standards docs.
- Why safe to assume: Same file, same seam, same module; it only removes an edge, and a suite-level selector can name one owner only.

## 2026-11-29 Discovered work: T1 (3.4)

- Four assertions in tests/scripts/run-toolchain.sh (lines ~219-230, written before this spec) expect folder-name reuse order (R1); the agreed order is own record first, then newest first (Assumed: which run supplies reused evidence), so the fixture now names R3. Ruling: current work, simple and on this task's suite: T1 updates the four expected values to R3. No question to the stakeholder.

## 2026-11-29 Merge route

task_review is pr, but open-task-pr.sh printed `skipped: gh not installed` for T1 and T2; task PRs are skipped and tasks merge locally into the spec branch.

3.14: browser gate skipped (no e2e-browser profile); Later requests line added to .workflow/deferred/browser-suite.md.

## 2026-11-29 Triage, review pass 1

| Finding | Source lens | Claim | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- |
| F1 | RE-1 | The 3.1 baseline is captured at impl_base_revision, which already holds the red Phase 1 tests, and classification never removes Phase 1 tests from it, so a task's still-red Phase 1 tests pass its 3.5 and 3.9 gates as `baseline`. | high | Lens reproduction in a scratch worktree; confirmed by reading classify_test_run: baseline ids are matched without removing any task's `tests` selectors. Defeats the spec's goal (a gate passes only on tests that ran green). | patch T1: a failing test id matching any task record's `tests` selector is never `baseline` (it is `expected` when the task is unfinished, else `fail`), and the baseline capture drops such ids; add a test; T3 states the rule in 3.1 |
| F2 | RS-1 | implementation-gates.md:31 (3.8 patch), review-triage.md:152 (6.3 patch) and the post-implementation-audit.sh:37 header still say `--reuse` skips `test` when only comments and docs changed. | high | grep shows the three lines; run-toolchain.sh no longer has no-code reuse (reuse_inert only). Repeats RL-003 (stale docs after a behaviour change). | patch T3 (the two step files) and T1 (the hook header line) |
| F3 | RS-2 | run-toolchain.sh:335 comment says what the next line does. | low | Quoted line; readable-code R3. | patch T1: delete the comment |

Failed lenses: none
Gaps: this repo's profiles name no test_report or reuse_inert until the 5.3 proposals land (end-state lens; settled by the 5.3 profile proposals); agents following the new 3.1, 3.5, 3.9 and 5.4 wording is not observed in a live run (end-state lens; settled by the next spec's 3.1 baseline capture); --reuse-check across differing services_up values cannot occur here (both empty) (end-state lens; settled only in a project that declares services_up).
Outcome: rework 1 of 5

## 2026-11-29 Triage, review pass 2

| Finding | Source lens | Claim | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- |
| F4 | RE-1 | A `test_report` path that is not ignored changes the tree hash on every run, so reuse never hits; the template and profiles module do not say the path must be ignored. | medium | tree_hash adds untracked, non-ignored files (`run-toolchain.sh` tree_hash); the two doc lines named no ignore rule. | patch (wording, applied directly) |
| F5 | RS-1 | implementation-waves.md:169 (3.9) says a record of the same merged tree with the same commands is reused; reuse now also needs an equal test selection. | medium | Quoted line vs the selection rule in run-toolchain.sh; repeats RL-003. Graded medium: wording only, the script refuses the reuse either way. | patch (wording, applied directly) |
| F6 | RS-2 | `test_scoped_ran` is set while planning, before anything runs (R1). | low | Quoted lines 316, 326, 375. | patch (rename, applied directly) |

Failed lenses: none
Gaps: this repo's profiles name no test_report or reuse_inert until the 5.3 proposals land, and .workflow/profiles/TEMPLATE.md and .workflow/deferred/per-task-scoped-runs.md still describe `unscoped` (end-state lens; settled by the 5.3 proposals); agents following the new step wording is not observed in a live run (end-state lens; settled by the next spec's 3.1 capture).
Outcome: clean, to sign-off
Patched directly: F4, F5, F6 (d5a1f07)
Note: the shell-scripts toolchain run on d5a1f07 failed two fixture checks in scripts/next-spec-number ("the branch's initiative.md is a loose object"), an object-packing race under load; the agent-docs run on the same tree straight after ran the whole harness green (artifacts/wording-p2-docs/).

## 2026-11-29 Sign-off: stakeholder approval (5.5)

- Offered for veto: T1 and T2 merged into one task; vetoed: none
- Approval: yes ("Approve both (Recommended)"); publication route shown: local merge into main, no push (gh not installed)
- PR description: approved as shown
- Proposals: all approved ("Approve all (Recommended)")
- Ruling: load-sensitive-suites (hooks/codex-adapters, scripts/next-spec-number fail gates under load): keep for later, to fold into a second test-trim pass ("As recommended (Recommended)")
- Ruling: run-toolchain-split (run-toolchain.sh at 511 code lines, over the 300-line threshold): keep for later ("As recommended (Recommended)")
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none

## 2026-11-29 Change request (5.6): run-all creates the report folder

- At 5.3, after P2 was applied, the harness rerun (artifacts/sign-off-5.3/) passed all 5,015 tests but the test key was `interrupted`: `run-all: cannot write the JUnit report to test-results/harness.xml` (exit 2), because the folder does not exist.
- Stakeholder: "Change request: run-all creates the folder (Recommended)". T2's `--junit` creates the report's parent folder, with a test; sign-off resumes after.
- Already applied at 5.3 and kept: P1 (CAP-018), P2 (profiles and the ignore line), P3 (template, shelf note); the 5.9 backlog lines are written.

Outcome: loop back (5.6 change request)

## 2026-11-29 Questioning round 2

**Q1. How is the missing report folder fixed?** (the change request)

- Options: A: `tests/run-all.sh --junit` creates the report's parent folder · B: profiles create it before running
- Recommended: A
- Answer: "Change request: run-all creates the folder (Recommended)"
- Decision: D7. A. One task (T5) in module tests, tests written in the task (CAP-018 now exists, so tests in tasks applies); JRN-007 gains a step for a report path in a folder that does not exist.

**Last round.** No other question opened: the settled design is the 0.3.19 design plus D7, confirmed by the stakeholder's answer.

## 2026-11-29 Impact classification (change request)

| Part | Classification | Note |
| --- | --- | --- |
| tests/run-all.sh --junit | extend | creates the report's parent folder before writing (D7) |

Module audit: no new launch; the change sits in the tests module's run-all.sh, which the 0.4.6 audit did not need to cover beyond T2's writer.

## 2026-11-29 Exit gate (0.6, change request)

- Scope, impact, data and objectives clear: D7 adds one step to JRN-007; no new capability.

Phase 1: tests in tasks (no new capability or suite): CAP-018 now exists, so the JRN-007 step 2 test is written in task T5; 1.4 runs after its wave.

## 2026-11-29 Assumed: change request breakdown

- Step: 2.1
- Question: How is D7 cut?
- Answer taken: one task T5 (tests module, test-harness work type, after T2 by its file overlap), its test written in the task.
- Why safe to assume: the stakeholder named the fix; one file and its suite.

## 2026-11-29 Triage, review pass 1

Review cycle 2, after change request D7 (T5). The first cycle's pass files moved to `artifacts/review/cycle-1/` so this cycle's pass 1 does not overwrite them.

| Finding | Source lens | Claim | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- |
| F7 | RS-1 | sign-off.md:43 (5.4) says the toolchain runs the harness again only when code changed, the no-code reuse rule this change removed; repeats RL-003. | low | Quoted line vs run-toolchain.sh cross-tree reuse (reuse_inert only). Graded low: wording only, the 5.4 command is the same and the script decides the reuse. | patch (wording, applied directly) |
| F8 | RS-2, RE-1 | This repo's profiles mark README.md and PLAN/** as `reuse_inert` ("paths no test or lint reads"), but lint/install-matcher-docs, lint/review-escalation-docs, lint/review-lessons and lint/step-list read them; a README-only or PLAN-only edit that breaks those suites reuses a test pass. | medium | Both lenses reproduced it (fixture repo; a README-only change failing lint/review-escalation-docs; JRN-003 shows the reuse). D4's premise (only Markdown under `.agents/` is read by tests) does not hold. No test reads the `.html` files' contents (search of tests/: only install-payload's never-installed name check). | proposal P4 |
| F9 | RS-3 | tests/run-all.sh:391, the bash 3.2 empty-array guard in write_junit has no reason comment (R2). | low | Same guard at run-all.sh:443 carries the reason. | patch (comment, applied directly) |
| F10 | RS-4 | tests/lint/honest-results-docs.sh:86,90 call a step file a "feature-workflow module", an _Avoid_ alias in the glossary (R1). | low | GLOSSARY.md **Step file**: _Avoid_: Module. | patch (rename, applied directly) |

Failed lenses: none
Gaps: with `test_report` declared, a task whose changed files no suite covers and which owns no tests gets `empty` and fails its gate, which the spec intends (end-state lens; the stakeholder may confirm at 5.5); agents following the new 3.1, 3.5, 3.9 and 5.4 wording is not observed in a live run (end-state lens; settled by the next spec's 3.1 baseline capture); JRN-007's yq reads use yq's default XML attribute prefix, so an early v4 release with another default is untested (standards lens; settled by running the suite under that release); report classification time is not measurable as a stable number (targets lens; JRN-004 proves the behaviour).
Outcome: open items, to sign-off
Patched directly: F7, F9, F10 (74646be)

## 2026-11-30 Sign-off: stakeholder approval (5.5)

- Offered for veto: change request breakdown (one task T5, its test written in the task); vetoed: none ("Keep it (Recommended)")
- Approval: yes ("Approve both (Recommended)"); publication route shown: local merge into main, no push (gh not installed)
- PR description: approved as shown
- Proposals: all approved ("Approve all (Recommended)"); P1-P3 were applied at the first 5.3, P4 is new
- Ruling: load-sensitive-suites (B1): keep for later ("As recommended (Recommended)")
- Ruling: run-toolchain-split (B2, now also its four-level key loop): keep for later ("As recommended (Recommended)")
- Ruling: run-all-size (tests/run-all.sh at 355 code lines, pr-quality 5.4): kept for later (B3) ("As recommended (Recommended)")
- Ruling: lint-section-helper (seventh copy of the lint section() helper, pr-quality 5.4): kept for later (B4) ("As recommended (Recommended)")
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none

## 2026-11-30 Retrospective notes

- The run-toolchain suite went from 132 checks taking 96 to 156 s (full runs in specs 00015 to 00019) to 177 checks taking 216 to 397 s in this spec's full runs, now the second slowest suite after scripts/install-upgrade; a second test-trim pass (`chore/trim-tests`) should count it, see .workflow/decisions/retrospectives/00022-honest-test-results.md
