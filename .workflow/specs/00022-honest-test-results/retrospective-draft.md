---
spec: .workflow/specs/00022-honest-test-results
date: 2026-11-29
verdict: accepted-with-open-items
---
<!--
File: Template for .workflow/decisions/retrospectives/NNN-slug.md, one per shipped feature. Drafted by the `retrospective` skill as .workflow/specs/NNN-slug/retrospective-draft.md before the sign-off ask (5.5) and moved here at 5.7; a standalone run writes it here directly. No `status` field lives here. In a draft, each candidate lesson carries `proposed L<n>` where its destination goes.

How to fill it in:
  - Frontmatter: `spec` is the spec folder (.workflow/specs/NNN-slug). `verdict` is one of `accepted`, `accepted-with-open-items`, `rejected`, and matches the "Acceptance verdict" section. A gate that acts on the verdict reads this frontmatter, so keep both in sync. Add no other machine-read fields.
  - Replace each placeholder. If a section has nothing to record, write "None." so a reader knows it was considered.
  - Record observed facts, with a source reference (file:line, test output, report.md section). Leave time estimates out.
  - Every lesson names where it was recorded (Recorded in). Tier A writes (pitfalls.md, rules, profiles) go through the approved 5.7 step; write them with the stakeholder's agreement.
  - Delete this comment in the finished file.
-->

# Retrospective: Honest test results

## Summary

- Spec: `.workflow/specs/00022-honest-test-results/spec.md` (capability CAP-018, assigned when P1 was applied at the first pass through 5.3)
- Report: `.workflow/specs/00022-honest-test-results/report.md` (head `74646be`)
- Tasks: 5 done (T1 to T5; T5 came from the change request), 0 split out (`tasks.md`)
- History: the first sign-off ask (5.5) was approved, including "Retrospective lessons: recorded as drafted" for L1 to L11 (design-log.md, Sign-off entry). At 5.3 the rerun of the harness under P2 came back `interrupted`, and the stakeholder chose a change request (5.6, D7). That gave T5, a second review cycle (F7 to F10) and this second 5.5 ask. The retrospective was never finished, so L1 to L11 are asked again here with L12 onward.
- Evidence available: spec.md (Assumptions updated for T5 and D7), verification-plan.md (JRN-007 step 2 added), report.md, tasks.md, design-log.md (triage cycle 1 passes 1 and 2, the Change request (5.6) entry, Questioning round 2 with D7, Assumed: change request breakdown, triage cycle 2 pass 1), proposals.md (P1 to P3 `approved`, P4 `proposed`), work backlog `.workflow/specs/work-backlog/00022-honest-test-results.md` (B1, B2), artifacts/ (phase-1-test-harness; phase-1-known-bad with its T5 section and harness-T5.txt; T1 to T5 with result files; gate-3.9-w1 to w3, r1 and cr; wording-p2, wording-p2-docs, wording-c2p1, wording-c2p1-docs; review/cycle-1/pass-1 and pass-2; review/pass-1 for cycle 2; sign-off-5.3; sign-off-5.4 with the second pr-quality.md), git `c7b004e..de79d9b` (41 commits; 21 files outside `.workflow/` changed, +1099 / -269; budget-check counts 19), `.workflow/review-lessons.md`, `.workflow/decisions/pitfalls.md`, `.workflow/model-map.yaml`, previous retrospective 00019, and the orchestrator session log (`aa4157d5-283c-456b-bf86-bb8a201052d6.jsonl`, read for agent launches, result-file checks and the lenses' hand-back notes).
- Evidence missing: no `.workflow/deferred/` file has this spec as `origin_spec` (it only added a Later requests line to `browser-suite.md`); no browser evidence (no browser suite in this repo); no live 3.1 baseline capture (`artifacts/baseline/` does not exist: the first 3.1 ran before T3 built it, and the change request wave did not capture one). The git range ends at `de79d9b`; the second 5.4 files (report.md, pr-body.md, spec.md, sign-off-5.4/) are not committed yet.

## Measurements

| Measure | Value |
| --- | --- |
| Elapsed | first log entry 2026-11-29; first commit 2026-11-29T13:33:51-05:00, last 2026-11-29T23:41:32-05:00; span 10 h 7 min. That includes 4 h 56 min with no commit between `dce48b6` (18:15, T5 built) and `c578585` (23:11, T5 merged); the T5 mini-review was launched at 23:09 local. The cause of the gap is not in the files. Phase 0 ran before the first commit, in one session with the five other specs of initiative 001: not recorded |
| Waits | 12 answers recorded plus 0 deep dive exchanges: 6 in Questioning round 1 (one combined "yes to all" reply covering six specs), 5 at the first 5.5 (one combined reply), 1 in Questioning round 2 (the change request). Minutes: not recorded |
| Agent launches | implementation 8 (Phase 1 build, T1 to T5, T1 and T3 rework 1), mini-review 7, integration 0, review lenses 9 (two cycles, three passes of three). Discovery: not recorded in files; the session log shows one retrieval and one module-audit for this spec, six pr-quality launches (three at each pass through 5.4) and two retrospective drafts. Result-file resumes: 3 (T2 implementation, T2 mini-review, T1 rework mini-review; session log 19:01Z, 19:02Z, 21:08Z). The T5 mini-review's two shape faults were fixed by the orchestrator without a resume |
| Tasks | 5 (T1 to T5); rework 1 of 5 |
| Files changed | 19 of 30 (budget-check.sh at 5.4) |
| Review | 2 cycles, 3 passes (cycle 1: passes 1 and 2; cycle 2: pass 1) |
| Change requests | 1 (5.6, D7: run-all creates the report folder) |
| Tests | 5,017 passed, 0 failed, 83 suites on the final tree (`artifacts/wording-c2p1/toolchain.txt`; the sign-off-5.4 record reuses that run on the same tree `690ce01`) |
| Harness runs | 14 run (12 pass, 1 fail `wording-p2`, 1 interrupted `sign-off-5.3`), 2 reused (`sign-off-5.4` and `wording-c2p1-docs`, both from `wording-c2p1`); Phase 1 skipped `test` |
| Findings by class | triage: 2 high, 3 medium, 5 low, 0 false, 0 unproven. Routes: 9 patch (F1 to F3 by rework 1; F4 to F6 applied directly in d5a1f07; F7, F9, F10 applied directly in 74646be), 0 decision needed, 0 discovered work, 1 proposal (F8 to P4), 0 none. Mini-review fails: 2 (T1 round 1 and the rework round, both one readable-code fix applied by the orchestrator) |

## Result against the spec

| Spec item (end state, acceptance, target) | Met | Evidence |
| --- | --- | --- |
| CAP-018 success line: refuse reuse when selection or settings differ, cross-tree reuse only for `reuse_inert`, six JUnit outcomes, any nonzero exit fails with no report, `--junit` creates the report's folder, harness proves each case | yes | report.md § Capabilities and § Journeys; `artifacts/wording-c2p1/toolchain.txt` (5,017 passed, 83 suites); `artifacts/gate-3.9-cr/toolchain.json` (`tests.ran: 83`) |
| Constraint: bash 3.2, jq and yq v4 only; yq reads the JUnit XML | yes | `artifacts/T2/implementation.yaml` evidence.green (suites run under /bin/bash 3.2.57); script and test lint targets pass (`artifacts/review/pass-1/review-targets.yaml`). Not checked under an early yq v4 release (review-standards cycle 2 not_checked) |
| Constraint: `.agents/` never depends on `tests/` | yes | review-end-state cycle 2 checked: `.agents/lib/test-paths.sh` only names `tests/` as a default test pattern |
| Constraint: toolchain.json stays backward-readable, additive fields, top-level `status` keeps pass and fail | yes | data-model.md lines 25 and 28; `artifacts/sign-off-5.4/toolchain.json` carries `selection`, `reused_tree`, `reused_at` and `tests` beside the old keys, `status: pass` |
| Constraint: known baseline failures never fail a task gate and surface as known gaps at 5.4 and 5.5 | yes | JRN-004 and JRN-006; JRN-009 (sign-off 5.4 text); report.md § Known gaps, baseline line (none at 5.4) |
| Success signal: a gate passes only when the tests it needs ran on this tree with this selection | partly | this repo's gates now classify the harness from its JUnit report (`gate-3.9-cr`, `wording-c2p1`), and the 5.3 run was honestly recorded `interrupted` (`artifacts/sign-off-5.3/toolchain.json`). But F8: this repo's `reuse_inert` names README.md and PLAN/**, which four lint suites read, so a README-only or PLAN-only edit reuses a test pass until P4 is applied (report.md § Known gaps) |
| End state 1: reuse refused when selectors, scoped, e2e or services_up differ; reused record names reused_from, reused_tree, reused_at | yes | JRN-001, JRN-002 |
| End state 2: cross-tree reuse only when every changed path matches `reuse_inert`; a Markdown change outside them runs the tests | yes | JRN-003; the mechanism is right, the values this repo chose are F8 (review-end-state cycle 2, checked list) |
| End state 3: with `test_report`, six outcomes, only empty, interrupted and fail fail the run | yes | JRN-004; live in this repo at `gate-3.9-cr` (ran 83, none failed, expected or baseline) |
| End state 4: no `test_report` means any nonzero exit is `fail`; `unscoped` never written | yes | JRN-005; `.workflow/profiles/TEMPLATE.md` and `per-task-scoped-runs.md` fixed by P3 (review-end-state cycle 2, checked list) |
| End state 5: 3.1 records base failures in `artifacts/baseline/test-failures.txt`; 5.4 lists baseline outcomes | partly | script and step text do it (JRN-006, JRN-009); no live 3.1 capture has run (report.md § Behaviour verification) |
| End state 6: `tests/run-all.sh --junit` writes one testcase per suite, and the three profiles name it as `test_report` | yes | `--junit` built (T2) and creates its folder (T5, JRN-007 step 2); P2 applied at 5.3, so all three profiles name `test-results/harness.xml` (review-end-state cycle 2, checked list) |
| End state 7: evidence-capture fixture writes only inside itself and exits non-zero on setup failure | yes | JRN-008 (`hooks/evidence-capture-fixture`, 6 passed in `gate-3.9-cr`) |
| JRN-001 to JRN-009 | yes | report.md § Journeys; red at the Phase 1 merge except JRN-008, which passed there by design (`artifacts/phase-1-known-bad/record.md`); JRN-007 step 2 red on the pre-T5 run-all.sh (`artifacts/phase-1-known-bad/harness-T5.txt`) |
| Target: script lint clean | yes | exit 0, 0 findings (`artifacts/review/pass-1/review-targets.yaml`) |
| Target: test lint clean | yes | exit 0 over 94 files (same file) |
| Target: doc lints clean | yes | 129 passed, 0 failed (same file) |
| Target: report classification adds little time | no number | not measurable by design (verification-plan.md § Targets; design-log Assumed: no performance target) |

Built but not asked for: `run-toolchain.sh` refuses a `test_report` or `reuse_inert` still holding a `TODO:` placeholder, with exit 2 (`artifacts/T1/implementation-r1.yaml` tests_added). The rule that a failing test any task's `tests` selector names is never `baseline` came from review (F1); it is in spec.md § Assumptions.

## Behavior verification

The journeys run `run-toolchain.sh` and `run-all.sh` against fixture repositories, using stub test commands that write real JUnit files and exit with chosen codes. The whole harness passed on the final tree: 5,017 tests in 83 suites (`artifacts/wording-c2p1/toolchain.txt`). The 5.4 record reuses that run on the same tree (`artifacts/sign-off-5.4/toolchain.json`: `reused_from: wording-c2p1`, tree `690ce01`).

This repo's own gates now use the feature live. The 3.9 gate after T5 and the 5.4 run read the test key from the JUnit report (`tests.ran: 83`). The first 5.3 rerun under P2 showed the `interrupted` outcome in a real run: all 5,015 tests passed, but run-all could not write the report, so the gate failed instead of passing (`artifacts/sign-off-5.3/toolchain.json`, exit 2).

Not exercised in a live run:

- The 3.1 baseline capture. The first 3.1 ran before T3 wrote it, and the change request wave did not run one.
- Cross-tree reuse through `reuse_inert` in this repo. `wording-c2p1-docs` reused a pass from the same tree, not across trees.
- Agents following the new 3.1, 3.5, 3.9 and 5.4 wording (end-state lens, not_verifiable in both cycles).

## Findings

| Finding | Source | Disposition | Link |
| --- | --- | --- | --- |
| F1 (high): the 3.1 baseline is captured at impl_base_revision, which already holds the red Phase 1 tests, so a task's own red tests could pass its gates as `baseline` | review-end-state cycle 1 pass 1 RE-1 (scratch-worktree reproduction); design-log triage cycle 1 pass 1 | accept: patched in rework 1 (1f788fa run-toolchain.sh and tests, 4c8ae61 the 3.1 text); spec.md Assumptions states the rule | - |
| F2 (high): implementation-gates.md:31, review-triage.md:152 and the post-implementation-audit.sh header still said `--reuse` skips `test` for comment and doc changes | review-standards cycle 1 pass 1 RS-1; repeats RL-003 | accept: patched in rework 1 (4c8ae61, 1f788fa); T3 added a negative lint for the old phrase | - |
| F3 (low): run-toolchain.sh:335 comment restated its line | review-standards cycle 1 pass 1 RS-2 | accept: deleted in rework 1 | - |
| F4 (medium): a `test_report` path that is not git-ignored changes the tree hash every run, so reuse never hits | review-end-state cycle 1 pass 2 RE-1 | accept: wording patched in d5a1f07; the ignore line came with P2 (`dce48b6`) | - |
| F5 (medium): implementation-waves.md:169 (3.9) said reuse needs only the same tree and commands | review-standards cycle 1 pass 2 RS-1 (lens high, triage medium); repeats RL-003 | accept: patched in d5a1f07 | - |
| F6 (low): `test_scoped_ran` was set while planning, before anything ran | review-standards cycle 1 pass 2 RS-2 | accept: renamed `test_scoped_planned` in d5a1f07 | - |
| F7 (low): sign-off.md:43 (5.4) still said the harness runs again only when code changed | review-standards cycle 2 RS-1 (lens high, triage low); repeats RL-003 | accept: patched in 74646be | - |
| F8 (medium): this repo's profiles mark README.md and PLAN/** as `reuse_inert` ("paths no test or lint reads"), but lint/install-matcher-docs, lint/review-escalation-docs, lint/review-lessons and lint/step-list read them, so a README-only or PLAN-only edit that breaks them reuses a test pass | review-standards cycle 2 RS-2 and review-end-state cycle 2 RE-1, both reproduced; `grep -l 'REPO_ROOT/README.md\|REPO_ROOT/PLAN' tests/lint` lists the four suites | kept pending P4, ruled at 5.5 (P4 keeps only `*.html`) | proposals.md P4 |
| F9 (low): tests/run-all.sh:391 bash 3.2 empty-array guard in write_junit had no reason comment | review-standards cycle 2 RS-3 | accept: comment added in 74646be | - |
| F10 (low): tests/lint/honest-results-docs.sh:86,90 called a step file a "feature-workflow module" | review-standards cycle 2 RS-4; GLOSSARY.md Step file _Avoid_ | accept: renamed in 74646be | - |
| With `test_report` declared, a task whose changed files no suite covers and which owns no tests gets `empty` and fails its gate | review-end-state cycle 2 not_verifiable (reproduced with `--covering-file` on an uncovered script) | accept: the spec intends it ("a crashed or empty run fails"; data-model TestOutcome); the lens suggested the stakeholder confirm at 5.5 | - |
| JRN-007's yq reads use yq's default XML attribute prefix, so an early yq v4 release with another default is untested | review-standards cycle 2 not_checked | accept: only the test reads it this way; `run-toolchain.sh` pins `--xml-attribute-prefix`, and the installed yq passes | - |
| The new step wording has not been followed in a live run | review-end-state not_verifiable, both cycles | accept: the next spec's 3.1 baseline capture is the first live check | - |
| `--reuse-check` across differing services_up values cannot occur in this repo (both empty) | triage cycle 1 pass 1 gaps | accept: only a project that declares services_up can show it | - |
| Load-sensitive suites: hooks/codex-adapters died once in the Phase 1 parallel full run; scripts/next-spec-number failed two checks in the wording-p2 run; both passed on the same tree straight after | `artifacts/phase-1-known-bad/record.md:6`; `artifacts/wording-p2/toolchain.txt:35-36,122` | kept (ruled at the first 5.5: fold into a second test-trim pass) | work backlog B1 |
| `run-toolchain.sh` is 511 code lines, over the 300-line complexity threshold, and its key loop nests four levels | `artifacts/sign-off-5.4/pr-quality.md` § Complexity Issues | kept (ruled at the first 5.5) | work backlog B2 |
| `tests/run-all.sh` is 355 code lines (315 on main), over the 300-line threshold | `artifacts/sign-off-5.4/pr-quality.md` § Complexity Issues | kept (proposed, ruled at 5.5): one backlog line to move the JUnit writer and suite selection into `tests/lib/` files, as pr-quality.md suggests | - (backlog line to be written at 5.9) |
| `tests/lint/honest-results-docs.sh:27-37` adds a seventh copy of the lint `section()` awk helper | `artifacts/sign-off-5.4/pr-quality.md` § Complexity Issues (near-copies in five other lint suites) | kept (proposed, ruled at 5.5): one backlog line for a shared `md_section` helper in `tests/lib/` | - (backlog line to be written at 5.9) |
| `tests/lib/common.sh:42` `xfail()` has no caller | first 5.4 pr-quality.md § Orphaned Code (commit 43ec0a5) | accept: older than this spec and not touched by it; the second 5.4 pr-quality run reports 0 orphans | - |
| `artifacts/T1/mini-review-r2.yaml` failed `check-task-result.sh` (`items[12].location` missing) yet T1 was merged | first draft of this retrospective; session log 2026-11-29T20:27:15Z | accept: fixed after a resume (session log 21:08Z) and committed in 43ec0a5; the checker exits 0 on it now | - |
| Browser gate skipped (3.10, 3.14) | spec.md § Known gaps | kept | [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md) |

## Previous-retrospective follow-through

From `.workflow/decisions/retrospectives/00019-deep-dive-discussion.md` § Action items:

| Earlier action item | Landed | Evidence |
| --- | --- | --- |
| L1: have `commit-workflow-data.sh` (and so `spec-worktree.sh create`) leave out, or warn about, uncommitted glossary hunks another in-flight spec's design log names | no evidence found | `commit-workflow-data.sh` has no glossary or in-flight check (grep); no commit has touched it since 2026-11-22 (`git log --since=2026-11-22`) |
| L2: in `questioning-loop.md` 0.3.19 "Last round", do not add the summary question while a module audit launched beside the round is still out | no evidence found | the Last round bullet (questioning-loop.md:83) has no such line; no commit has touched the file since 2026-11-22. In this spec, the module audit's notes became four Assumed entries at 0.4.6 after the settled design was confirmed (design-log.md, D5, then the 0.4.6 entries). One of them, "baseline capture", is where F1 came from. |

## Process lessons

| Lesson | Kind | Recorded in |
| --- | --- | --- |
| L1: RL-003 (prose left stale after a script's behaviour changes) came back three times in this spec: F2 (high, files no task predicted), F5 (medium) and F7 (low, sign-off.md:43, in the second review cycle). F2 needed a rework round; F5 and F7 were patched directly. The review lesson and the pitfall "Grep the modules for the old behaviour when a loop-back decision changes a script" are both already recorded, but they only act at Phase 4. Proposed: at 2.5, when a task changes what a script accepts, prints, reuses or exits with, the brief of the task that owns the prose includes a grep of `.agents/` (step files, SKILL.md, hook headers) for the old behaviour. It also adds a negative doc lint for the old wording, the way T3's rework did (`tests/lint/honest-results-docs.sh`). | skill change (feature-workflow 2.5 task briefs) | proposed L1: action item. RL-003 already present; pitfall already present |
| L2: T3 knowingly left the 3.9 reuse wording stale. Its reason was that the implementation-resume load point had 4 bytes left under its 55,000-byte limit (`artifacts/T3/implementation-r1.yaml` considered_not_built). That gap became F5. The fix fit under the limit by trimming two phrases in the same paragraph (d5a1f07; `lint/workflow-load-size` passes). A size limit is a reason to trim or to return discovered work, never a reason to leave a behaviour description wrong. | checklist line (judgement): agent-docs profile Mini-review checklist | proposed L2: action item (a 5.3 proposal in a later feature) |
| L3: a result file that fails `check-task-result.sh` was merged. At 3.7 the T1 rework mini-review's check was piped into `head -3`, followed by `;`. It printed `items[12].location: missing or not a string`, and T1 was merged at 3.16 anyway (session log 2026-11-29T20:27:15Z to 20:30:29Z). It was fixed only later, after a resume (21:08Z, committed in 43ec0a5). L16 is a second case in the same spec. In that case `check-merge-artifacts.sh` exited 0 while the T5 mini-review still failed the checker (session log 2026-11-30T04:11:02Z). This is the failure the pitfall "Never pipe a gate checker into head inside a && chain" records, and that pitfall says "Prevented by: none yet". Proposed tool rule: the 3.16 merge gate (`check-merge-artifacts.sh` or a sibling check) runs `check-task-result.sh` on the task's newest implementation and mini-review files, and refuses the merge when either one fails. | tool rule (mechanical) | proposed L3: action item; pitfall already present |
| L4: result-file vocabulary that does not match the checker caused five checker rejections in this spec: three resumes and two orchestrator fixes (session log). (a) The T2 implementation wrote `tool-covered` in `self_review`, which the checker allows only in mini-review items. `readable-code.md:58` says to mark R4 `tool-covered`. (b) The T2 mini-review put `fixes` on items that did not fail. (c) The T1 rework and T5 mini-reviews both left out `location` on their `tool-covered` R4 item. `profile-mini-review.md:87` describes `location` only for pass and fail. (d) The T5 mini-review wrote an unquoted `location` value holding `: `, although `profile-mini-review.md:67` says to double-quote string values (pitfall "Quote every YAML string that contains `: ` in a result file" already present). Proposed: say in `profile-mini-review.md` that every item needs a `location` (for `tool-covered`, the covering command) and that `fixes` goes only on a failing R item. Say in `readable-code.md` that `tool-covered` is a mini-review verdict, and that `self_review` uses `pass`. | skill change (agent definitions and references) | proposed L4: action item |
| L5: `task_review: pr` in `.workflow/rules.md:127` has never produced a task PR on this machine. `gh` is not installed, and "gh not installed" is in the design logs of 001, 003, 005, 008, 00014, 00016, 00017, 00019 and this spec (design-log.md, Merge route). The 00015 retrospective raised it as an open question. Proposed: set `task_review: local`, or install `gh`, so the setting matches what happens. | rule | proposed L5: action item (a 5.3 proposal in a later feature, or applied by a human) |
| L12: review pass folders collide across review cycles. `review-triage.md:11` restarts the pass number at 1 after any loop back, and lenses write to `artifacts/review/pass-<n>/` (`review-triage.md:42`, the lens definitions). So cycle 2's pass 1 would have overwritten cycle 1's pass 1. The orchestrator moved cycle 1 to `artifacts/review/cycle-1/` by hand and rewrote the paths in report.md, design-log.md and this draft with `sed` (design-log.md, newest triage entry; session log 2026-11-30T04:12:08Z). Proposed: put the cycle in the path (`artifacts/review/cycle-<c>/pass-<n>/`), or keep counting passes across cycles. | skill change (review-triage step 1 and the lens output paths) | proposed L12: action item |
| L14: proposal P2 changed this repo's test command to `tests/run-all.sh --junit test-results/harness.xml`, but the command was first run at 5.3, after approval. There the missing `test-results/` folder made run-all exit 2 and the test key `interrupted`, although all 5,015 tests passed (`artifacts/sign-off-5.3/toolchain.json`). T2 had even pinned "missing folder exits 2" as its unwritable-report test (`artifacts/T5/implementation.yaml` summary). It cost a change request, T5, a second review cycle, a second 5.4 and a second 5.5 ask (design-log.md, Change request (5.6)). Proposed: a proposal that changes a profile's `test` or `lint` command is dry-run at 5.4, with the proposed command in the spec checkout, before the 5.5 ask. | skill change (sign-off 5.4) | proposed L14: action item |
| L16: the orchestrator again piped `check-task-result.sh` into `head -1` and chained it with `&&`, now on T5's mini-review.yaml. That hid exit 1 (an unquoted colon at line 30, then a `tool-covered` item without `location`), and `status-transition.sh` moved the step to 3.16 anyway. It was caught only because the parse error printed; the orchestrator fixed the file before the merge (session log 2026-11-30T04:10:52Z to 04:11:07Z; merge `c578585` at 04:11:18Z). Same root as L3. | tool rule (mechanical) | proposed L16: folded into L3's action item; pitfall already present |

## Pitfalls

| Failure observed | Where | Prevented by | pitfalls.md entry |
| --- | --- | --- | --- |
| L6: two suites failed full parallel harness runs under load and passed on the same tree straight after. hooks/codex-adapters died with no RESULT line (Phase 1 known-bad run); it has done this before, in 001 and 004. scripts/next-spec-number failed two fixture checks ("the branch's initiative.md is a loose object") in the wording-p2 run; this is new. After this spec, a nonzero test exit is never downgraded, so a flaky suite fails the gate and someone has to rerun it by hand. Proposed title: "Track a suite that fails only under load the first time it fails a full run". | `tests/hooks/codex-adapters.sh`, `tests/scripts/next-spec-number.sh`; 3.9 gates and 5.4 | none yet; tracked as work backlog B1 | proposed L6: new entry |
| L13: this repo's `reuse_inert` values (README.md, PLAN/**) were chosen at D4 and approved as P2 on the premise "Markdown under .agents/ is what this repo's tests check". Four lint suites read README.md and PLAN/ (`tests/lint/install-matcher-docs.sh:34`, `review-escalation-docs.sh:185`, `review-lessons.sh:79`, `step-list.sh:22-23`), so a README-only or PLAN-only edit that breaks them reuses a test pass (F8). Proposed title: "List a path's readers in tests/ before declaring it reuse_inert". | `.workflow/profiles/shell-scripts.md:42`, `test-harness.md:31`, `agent-docs.md:36` | none yet (P4 corrects the values, not the habit) | proposed L13: new entry |
| L15: two cycle-2 review lenses probed from a scratch worktree and ran `run-toolchain.sh`. Its evidence dir resolves to the real spec checkout (`run-toolchain.sh:308`, `$spec_abs/artifacts/$task_id`), so they wrote `artifacts/probe-1`, `artifacts/probe-2` (review-standards) and `artifacts/probe-readme` (review-end-state) into the live spec folder. Both deleted them (their hand-back notes, session log). Lens definitions say a lens "changes nothing in the checkout but that file". Proposed title: "Keep a scratch-worktree probe's toolchain evidence inside the scratch worktree". | review-standards and review-end-state probes; `run-toolchain.sh` evidence path | none yet | proposed L15: new entry, plus an action item |
| A gate checker's failure was piped into `head` and not acted on: a failing T1 result file was merged (L3), and the T5 step advanced to 3.16 past a failing file (L16) | 3.7/3.16, `artifacts/T1/mini-review-r2.yaml`, `artifacts/T5/mini-review.yaml` | none yet | already present ("Never pipe a gate checker into head inside a && chain") |
| Prose left stale after a script's behaviour changed (F2, F5, F7; L1) | feature-workflow step files, hook header | none yet | already present ("Grep the modules for the old behaviour when a loop-back decision changes a script") |
| An unquoted `: ` in a result-file value broke YAML parsing (T5 mini-review; L4) | `artifacts/T5/mini-review.yaml:30` | `profile-mini-review.md:67` says to double-quote; not enforced | already present ("Quote every YAML string that contains `: ` in a result file") |

## Feature notes

- L7: the run-toolchain suite went from 132 checks taking 96 to 156 s (full runs in specs 00015 to 00019) to 177 checks taking 216 to 397 s in this spec's full runs. It is now the second slowest suite, after scripts/install-upgrade (`artifacts/gate-3.9-*/toolchain.txt`, `artifacts/phase-1-known-bad/harness.txt`). `run-toolchain.sh` itself is 511 code lines (pr-quality.md, backlog B2). Speeding up suites was a non-goal of this spec (audit item 11, `chore/trim-tests`), so that work should count this suite. (design-log.md, proposed L7: a 2026-11-29 Retrospective notes section)

## Model observations

| Task type | Host | Observation | Alias change |
| --- | --- | --- | --- |
| L8: implementation | claude opus | First cycle, 7 launches. The Phase 1 build and T1 to T4 each finished in one launch, and the T1 and T3 reworks each converged in one launch (T3 needed one fix round after the stop audit, to put back a clause that `lint/review-escalation-docs` pins). T1 correctly returned `blocks-this-task` discovered work for four pre-spec assertions that pinned folder-name reuse order, instead of changing them silently. T2 wrote `tool-covered` in `self_review` and needed one resume. T3 left a known wording gap in `considered_not_built` that became F5. | none (proposed L8) |
| L9: profile-mini-review | claude haiku | First cycle, 6 reviews. T1 round 1 caught an opaque name (`chg`), and the rework round caught a copied SC2016 reason that named the wrong jq variable; the orchestrator applied both fixes without a fix round. Two result files failed their shape check: T2 put `fixes` on items that did not fail (one resume), and the T1 rework review left out a `location` (one resume, after the merge). This is the third spec in a row with mini-review shape failures (009, 00015). | none; the shape fix is L4 (proposed L9) |
| L10: review-end-state | claude opus | Cycle 1 pass 1 found F1, the high finding that would have let a task's red Phase 1 tests pass its gates, and proved it in a scratch worktree. Pass 2 found F4 (the report path must be git-ignored). | none (proposed L10) |
| L11: review-standards | claude opus | Cycle 1 pass 1 found F2 (high) and named RL-003. Pass 2 found F5, which triage downgraded from high to medium because it was wording only, and the script refuses the reuse either way. Both passes found one readable-code low (F3, F6). | none (proposed L11) |
| L17: implementation | claude opus | T5 (change request) finished in one launch, test-first: red (`passed=94 failed=2`, both new JRN-007 step 2 cases), then green (`passed=96 failed=0`) (`artifacts/T5/implementation.yaml` evidence). It noticed that the old unwritable-report case used a missing folder, which T5 makes writable, and moved it to a path under a regular file. | none (proposed L17) |
| L18: profile-mini-review | claude haiku | The T5 review passed all 8 items with file:line locations, but its YAML failed the checker twice. First, an unquoted colon in the R5 `location` (line 30), against `profile-mini-review.md:67`. Second, no `location` on the `tool-covered` R4 item, the same miss as the T1 rework review. The orchestrator fixed both with `sed` and `yq` (session log 2026-11-30T04:11:00Z, 04:11:07Z). That makes four shape faults in three of this spec's seven mini-review files. | none; the shape fix is L4 (proposed L18) |
| L19: review-standards | claude opus | Cycle 2 found RS-1 to RS-4 (F7, F8, F9, F10). RS-2 was F8, the `reuse_inert` readers, reproduced in a fixture repo nested in its scratch worktree. RS-1 named RL-003 again. It graded RS-1 and RS-2 high; triage set them low and medium. An early probe wrote `probe-1` and `probe-2` into the live spec folder (L15). | none (proposed L19) |
| L20: review-end-state | claude opus | Cycle 2 independently found the same F8 (RE-1) and proved that a README-only edit breaks `lint/review-escalation-docs`. It could not repeat the reuse in a spec-checkout clone because the worktree guard refused the clone (its not_checked). It reported the `empty` outcome for uncovered-file-only tasks as not_verifiable, for the stakeholder to confirm, rather than as a finding. Its first probe wrote `probe-readme` into the live spec folder (L15). | none (proposed L20) |
| L21: review-targets | claude haiku | Cycle 2 was clean: three targets passed and one was not measurable by design. It ran the test-lint target in two steps (file list, then xargs) because the worktree guard refused the combined git pipeline, and it said so in the target's `reason` (`artifacts/review/pass-1/review-targets.yaml`). | none (proposed L21) |

## Action items

Lessons stay proposed until the 5.5 ask; each becomes an action item only if approved there.

| Item | Owner | Awaiting human application |
| --- | --- | --- |
| L1 (proposed): 2.5 task briefs grep `.agents/` for prose that describes a script behaviour the spec changes, and add a negative doc lint for the old wording | scaffold maintainer | yes |
| L2 (proposed): agent-docs profile Mini-review checklist line: a size limit never excuses leaving a behaviour description stale; trim or return discovered work | scaffold maintainer (5.3 proposal in a later feature) | yes |
| L3 (proposed, with L16 folded in): the 3.16 merge gate runs `check-task-result.sh` on the task's newest result files and refuses the merge on failure | scaffold maintainer | yes |
| L4 (proposed): align `profile-mini-review.md` (location on every item; `fixes` only on a failing R item) and `readable-code.md` (`tool-covered` is mini-review only) with `check-task-result.sh` | scaffold maintainer | yes |
| L5 (proposed): set `task_review: local` in `.workflow/rules.md`, or install `gh` | stakeholder | yes |
| L12 (proposed): put the review cycle in the lens output path, or keep counting passes across cycles (`review-triage.md:11` and `:42`, lens definitions) | scaffold maintainer | yes |
| L14 (proposed): sign-off 5.4 dry-runs any proposed change to a profile's `test` or `lint` command in the spec checkout before the 5.5 ask | scaffold maintainer | yes |
| L15 (proposed): lens instructions (review-standards, review-end-state, review-combined) or `run-toolchain.sh` keep probe evidence inside the scratch worktree | scaffold maintainer | yes |

## Acceptance verdict

`accepted-with-open-items` (machine verdict, draft).

- All five tasks are `done` (`tasks.md`).
- Nine of ten triage findings are patched (F1 to F7, F9, F10). F8 (medium) is open and routed to proposal P4 (design-log.md, triage cycle 2 pass 1: "Outcome: open items, to sign-off").
- The capability's success line, the four constraints, end states 1 to 4, 6 and 7, JRN-001 to JRN-009 and the three measurable targets are met.

Two items are only partly met:

- The success signal: a README-only or PLAN-only edit still reuses a test pass in this repo until P4 is applied (F8).
- End state 5: the 3.1 baseline capture has not run in a live spec.

These are named and tracked: P4 in proposals.md, and the live run and F8 in report.md § Known gaps. No blocking finding is open, so the verdict is accepted with open items, not rejected.

## Open questions

- If P4 is rejected at 5.5, F8 stays open and the success signal stays partly met. It would then need an accepted gap or a backlog line before this verdict holds.
- The project-setup template and module give `["*.md", "docs/**"]` as the `reuse_inert` example (`.agents/skills/project-setup/assets/profiles/TEMPLATE.md:38`, `modules/profiles.md:28`). That is the same premise F8 disproved in this repo, and P4 only fixes this repo's profiles. Should a target project's example stay as it is?
- Should a task whose changed files no suite covers fail its gate as `empty` (review-end-state cycle 2 asked the stakeholder to confirm)?
