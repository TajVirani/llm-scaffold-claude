<!--
File: Template for .workflow/decisions/pitfalls.md (Tier A). Copied by project-setup; written at 5.7 by the retrospective skill, with approval.
Rules:
  - Admit a pitfall only when something actually went wrong. A suspicion or a trap-looking fact is not an entry.
  - Remove an entry only when the thing it is about is gone, or a tool now enforces it. Never remove it because it has not recurred.
  - Each entry is a terse imperative that names the permitted alternative, plus the four fields below.
Entry shape (newest first):

## {Short imperative title}
- What happened: {the observed failure}
- Where: {file or area}
- Spec: {.workflow/specs/NNN-slug}
- Prevented by: {the rule or check that now prevents it, or "none yet"}
-->
# Pitfalls

## Predict tests/README.md for a task that adds or changes a suite
- What happened: T3 and T4 each updated their suite's row in `tests/README.md`, which neither task predicted, so task breakdown saw no overlap, both ran in one wave, and T4's 3.16 merge conflicted and needed a merge round and a second mini-review.
- Where: task breakdown 2.1, predicted files
- Spec: .workflow/specs/done/00025-runnable-targets-at-setup
- Prevented by: none yet

## Leave files triage gave another rework out of a rework's done check
- What happened: triage gave the design-log Breakdown shape to T1's rework (F1), but T2's rework was told to clear every `breakdown quiz` match under `.agents/`; `assets/design-log.md` matched, so both parallel reworks renamed the same shape, and the merge of T2 had to keep T1's version (`692bc27`).
- Where: Phase 4 rework briefs from review triage; `.agents/skills/feature-workflow/assets/design-log.md`
- Spec: .workflow/specs/done/00024-fewer-stakeholder-asks
- Prevented by: none yet (retrospective 00024 action item L3)

## Limit how many task toolchain runs go at once on a loaded machine
- What happened: four parallel wave-1 tasks each ran a scoped stop-audit toolchain (26 to 32 suites for the three doc tasks, since `--covering-file` pulls in every lint suite that reads a changed step file) while other sessions' harness runs held the load average at 12 to 17; the 600 s stall watchdog stopped T1, T3 and T4 five times, each stop leaving uncommitted edits and an `interrupted` run that needed a resume or an orchestrator rerun, and running in the background and polling did not prevent it.
- Where: Phase 3 wave 1 (3.3-3.5) stop audits; `.agents/skills/feature-workflow/scripts/run-toolchain.sh` scoped selection
- Spec: .workflow/specs/done/00023-test-purpose-and-surface
- Prevented by: none yet (Later requests line in `.workflow/deferred/per-task-scoped-runs.md`; retrospective 00023 action item L2)

## Check a process's parent before killing a duplicate toolchain run
- What happened: the orchestrator saw two processes matching `task-id T4` in `pgrep -fl`, took the second for a duplicate stop-audit run and killed PID 56367; it was the real run and the other line was its zsh wrapper, so the run was recorded `interrupted` and redone, costing about 7 minutes.
- Where: orchestrator, 3.5 toolchain reruns
- Spec: .workflow/specs/done/00023-test-purpose-and-surface
- Prevented by: none yet

## Call a fail-closed deny outside any `>file` redirect
- What happened: under bash 3.2, the Codex guard's fail-closed EXIT trap printed its deny JSON while a `cmd >"$TMP/body"` redirect was still open, so the deny went into the file, the hook exited 0 with empty stdout, and a spec.md Add or Update whose content could not be built was allowed.
- Where: `.agents/hooks/codex-write-guard.sh` (spec.md Add and Update paths)
- Spec: .workflow/specs/done/00020-backlog-after-sign-off
- Prevented by: the helper checks its own errors and calls `deny_json` outside any redirect; "00020 JRN-008" in `tests/hooks/codex-adapters.sh`

## Run an implementation task's own tests in the foreground, and commit before waiting
- What happened: T1, T2 and T3 backgrounded their own toolchain or suite runs, then stalled until the host killed them ("no progress for 600s"); T1 and T2 left their edits uncommitted and no result file, so each needed a resume and T2's audit had to be run by the orchestrator.
- Where: Phase 3 implementation launches (3.3), on a machine loaded by other specs' harness runs
- Spec: .workflow/specs/done/00018-ignore-e2e-output
- Prevented by: none yet (say in the implementation brief: run scoped suites in the foreground with a long timeout, commit before any long run)

## Track a suite that fails only under load the first time it fails a full run
- What happened: in full parallel harness runs, hooks/codex-adapters died with no RESULT line (Phase 1 known-bad run; as before in 001 and 004), and scripts/next-spec-number failed two fixture checks ("the branch's initiative.md is a loose object") in the wording-p2 run; both passed on the same tree straight after. Since this spec a nonzero test exit is never downgraded, so a flaky suite fails the gate and someone has to rerun it by hand.
- Where: `tests/hooks/codex-adapters.sh`, `tests/scripts/next-spec-number.sh`; 3.9 gates and 5.4
- Spec: .workflow/specs/done/00022-honest-test-results
- Prevented by: none yet; tracked as work backlog B1 (`.workflow/specs/work-backlog/00022-honest-test-results.md`)

## List a path's readers in tests/ before declaring it reuse_inert
- What happened: this repo's profiles declared README.md and PLAN/** `reuse_inert` (D4, approved as P2) on the premise that only Markdown under `.agents/` is read by tests, but lint/install-matcher-docs, lint/review-escalation-docs, lint/review-lessons and lint/step-list read them, so a README-only or PLAN-only edit that broke those suites would have reused a test pass (F8, medium; corrected by P4).
- Where: `.workflow/profiles/shell-scripts.md`, `test-harness.md`, `agent-docs.md` (`reuse_inert`)
- Spec: .workflow/specs/done/00022-honest-test-results
- Prevented by: none yet (P4 corrected the values, not the habit)

## Keep a scratch-worktree probe's toolchain evidence inside the scratch worktree
- What happened: two cycle-2 review lenses ran `run-toolchain.sh` from a scratch worktree; its evidence dir resolves to the real spec checkout (`$spec_abs/artifacts/$task_id`, run-toolchain.sh:308), so they wrote `artifacts/probe-1`, `artifacts/probe-2` and `artifacts/probe-readme` into the live spec folder, against the lens rule that a lens changes nothing in the checkout but its pass file; both lenses deleted them.
- Where: review-standards and review-end-state probes; `.agents/skills/feature-workflow/scripts/run-toolchain.sh` evidence path
- Spec: .workflow/specs/done/00022-honest-test-results
- Prevented by: none yet (retrospective 00022 action item L15)

## Lint a task's tests with the test-harness profile too
- What happened: T1 (work type shell-scripts) changed `tests/*.sh`; its toolchain linted only the shell-scripts paths, so a shellcheck SC2034 warning in the new test reached the merged spec branch and failed the 3.9 gate, costing a fix round.
- Where: implementation-setup 3.1 classification; `run-toolchain.sh` per-task lint
- Spec: .workflow/specs/done/00017-handoffs-from-session-worktrees
- Prevented by: none yet (brief the implementer to run the test-harness lint when its task changes `tests/`, or let `run-toolchain.sh` lint changed files by the profile that owns each path)

## Give every new spec or task key a writer step
- What happened: the spec template gained `tracker_issue` and six steps read it, but no step wrote it; 0.1.4 still said "frontmatter unchanged", so on a tracker project every later tracker call would have exited 2 (F1, high, fixed in rework 1)
- Where: `.agents/skills/feature-workflow/modules/discovery.md` (0.1.4)
- Spec: .workflow/specs/done/00014-tracker-issue-spec-ids
- Prevented by: `lint/issue-tracking-docs` checks that 0.1.4 names `tracker_issue`; for other keys, none yet

## Make a migration fill every record the later steps read
- What happened: Tracker adoption filed each active spec's issue but no task issues, so an adopted spec past 2.5 would stop at 3.3 on `issue-tracker.sh move ""` with no step to clear it (F12, medium, fixed in rework 2)
- Where: `.agents/skills/issue-tracking/scripts/tracker-adoption.sh`
- Spec: .workflow/specs/done/00014-tracker-issue-spec-ids
- Prevented by: `tests/scripts/tracker-adoption.sh` JRN-011 checks that a pending task gets its issue; for other migrations, none yet

## Leave no copy of a rule in the step file it moved out of
- What happened: the Claude launch rule and the agent-worktree confinement rule moved to `references/launching.md`, but verification-setup 1.2/1.3 kept its own copy beside the new pointer, so the rule had two homes (F3, medium, fixed in rework 1)
- Where: `.agents/skills/feature-workflow/modules/verification-setup.md`
- Spec: .workflow/specs/done/009-slim-workflow-context
- Prevented by: none yet; `lint/shared-rule-homes` checks only the marker lines it lists

## Quote every YAML string that contains `: ` in a result file
- What happened: a profile-mini-review result file held an unquoted string with `: ` inside, so `check-task-result.sh` could not parse it (go-yaml "mapping values are not allowed in this context") and the reviewer had to be resumed to rewrite it
- Where: `.workflow/specs/done/00010-worktree-guard-followups/artifacts/T1/mini-review.yaml` (3.7)
- Spec: .workflow/specs/done/00010-worktree-guard-followups
- Prevented by: `check-task-result.sh` refuses the file (exit 2) and the orchestrator resumes the agent once; the launch brief now asks to quote such strings

## Give a job started under set -m its own stdin
- What happened: turning job control on (`set -m`) to start each harness suite in its own process group also stopped bash from giving the background job `/dev/null` as stdin, so suites read the runner's stdin (a terminal read would stop the run with SIGTTIN; a pipe's input would be consumed). Found by review (F1, medium), fixed in rework 1.
- Where: `tests/run-all.sh` `start_suite`
- Spec: .workflow/specs/done/00011-interrupted-run-cleanup
- Prevented by: the stdin end-of-file check in `tests/scripts/run-all-selection.sh`

## Name no `.workflow/` path in an installed asset
- What happened: the shipped `assets/pr-template.md` issue stub named `.workflow/deferred/spec-issue-creation.md`, a file only this scaffold repo holds, so every target project's Sign-off PR would cite a dead path (F1, medium, a rework); the T6 fix round then failed mini-review R4 for naming `.workflow/deferred/` in the same template's guidance.
- Where: `.agents/skills/*/assets/` (installed into target projects)
- Spec: .workflow/specs/done/008-pr-description-template
- Prevented by: partly. `check-comments.sh` now fails ids and `.workflow/` paths in shell comments; asset-template guidance comments are not covered yet (design: `.workflow/deferred/archive/comment-id-lint.md`)

## Grep the modules for the old behaviour when a loop-back decision changes a script
- What happened: D19 (from the 4.5 loop-back) made `check-pr-body.sh` project mode read every heading level, but `modules/sign-off.md` 5.4 still said a host template had only `##` headings and that exit 2 meant "no `##` headings"; both review lenses flagged it (F7, F8, medium), costing rework 1.
- Where: `modules/sign-off.md` 5.4; the 0.5 re-entry and 2.5 task briefs after a loop-back
- Spec: .workflow/specs/done/008-pr-description-template
- Prevented by: none yet

## Fill a brief's path placeholders with what the launch really gives the agent
- What happened: `tests/hooks/worktree-guard.sh` filled every `worktree`, `checkout` and `launched` placeholder in the result-file command it extracts from the agent docs with the agent worktree. So the integration and Phase 1 briefs passed while their "checkout you were launched in" meant the main checkout under the no-isolation launch; review pass 1 caught it (F1, high).
- Where: `tests/hooks/worktree-guard.sh` placeholder filler; command templates in `.agents/agents/*.md`
- Spec: .workflow/specs/done/006-result-file-guard
- Prevented by: the guard suite fills a `launched` placeholder with the main checkout and checks the filled command starts with `cd <agent worktree> &&`

## Flip a Phase 1 placeholder's PROVENANCE row when the task that implements it lands
- What happened: Phase 1 added `lib/test-paths.sh` as a stub with a `placeholder` PROVENANCE row; T1 and T2 made it real and sourced it, no task brief named the row, and both review-standards and review-end-state flagged it (F2, medium), costing a rework.
- Where: `PROVENANCE.md`; task briefs at 2.5 for tasks that replace a Phase 1 stub
- Spec: .workflow/specs/done/005-cache-build-followups
- Prevented by: none yet

## Write a mini-review re-check to the plain mini-review.yaml
- What happened: at 3.7 the T9 re-check reviewer wrote `artifacts/T9/mini-review-r2.yaml` instead of `mini-review.yaml`, so the newest round was not under the plain name sign-off and the retrospective read; the orchestrator renamed it. The same reviewer reported the `tree` in `toolchain.json` as stale by comparing it with the git tree id, though `tree` is run-toolchain's own content hash (a `--reuse` run matched it).
- Where: `.agents/agents/profile-mini-review.md` (Re-check rule); `.workflow/specs/done/003-bash-cache-extractor/artifacts/T9/`
- Spec: .workflow/specs/done/003-bash-cache-extractor
- Prevented by: none yet (action item in the 003 retrospective); the orchestrator names the plain file in the re-check brief

## Fork a Phase 1 build's worktree from the spec branch
- What happened: the 1.2 harness agent's `isolation: "worktree"` worktree started at `main`, without the spec folder; the agent fast-forwarded it to the spec branch, and the worktree guard then refused its result-file write to the main checkout, so the orchestrator copied the file in by hand.
- Where: verification-setup 1.2 launch (`modules/verification-setup.md`)
- Spec: .workflow/specs/done/003-bash-cache-extractor; recurred in .workflow/specs/done/008-pr-description-template (the 1.2 result files stayed in the `isolation: "worktree"` worktree twice, and a stray `.claude/worktrees/` copy outlived Phase 4; the third 1.2 run, in a worktree under `.workflow/.worktrees/`, wrote its result file in place)
- Prevented by: none yet (needs `worktree.baseRef: head` in `.claude/settings.json`, or a wave-start-style worktree for Phase 1 builds)

## Never pipe a gate checker into head inside a && chain
- What happened: at 3.16 `check-task-result.sh ... | head -1 && git merge ...` merged T3 although the checker exited 1, because the pipeline returned head's exit status; the reviewer then rewrote the file and it passed.
- Where: implementation-orchestrator 3.16 merge (`modules/implementation-orchestrator.md`)
- Spec: .workflow/specs/done/003-bash-cache-extractor
- Prevented by: none yet

## Report a detected call as unresolved; never filter it out
- What happened: the bash graph extractor dropped script calls it had already detected (extensionless targets, cwd-relative paths, `bash --norc x`, `$(...)` calls, `bash -o pipefail x`) through filters and option scans, found by one review finding and three fix rounds.
- Where: `.agents/skills/regenerate-caches/scripts/extractors/bash.sh`
- Spec: .workflow/specs/done/003-bash-cache-extractor
- Prevented by: the call-form cases in `tests/scripts/extractor-bash.sh`

## Assign capability ids in the same step as re-reading capabilities.md
- What happened: at 5.3 the orchestrator assigned CAP-001 and CAP-002 to this spec's capabilities while CAP-001 already belonged to spec 004; the unguarded files were corrected by sed and `tasks.md` with `yq --front-matter=process -i`, because `set-task` rewrites only a provisional id.
- Where: sign-off 5.3, capability assignment (`modules/sign-off.md`)
- Spec: .workflow/specs/done/002-review-lessons
- Prevented by: none yet (the module says to re-read `capabilities.md` immediately before each assignment; the read and the assignment were batched)

## Keep a work type's lint key free of suites another task's Phase 1 pin can turn red
- What happened: an agent-docs task in the same wave as a step-list change could not pass its toolchain: the agent-docs `lint` key ran `lint/step-list` unscoped while that suite carried the sibling task's red Phase 1 pin, and the `&&` chain hid the later lint suites (T3, `profile-wrong` at 3.3).
- Where: `.workflow/profiles/agent-docs.md` § Toolchain, `lint`
- Spec: .workflow/specs/done/002-review-lessons
- Prevented by: the agent-docs `lint` key no longer runs `lint/step-list`; the scoped `test` key covers it (P3, 2026-10-22)

## Never overlap a 3.9 gate with an agent's full-harness run
- What happened: a 3.9 gate ran while an agent's toolchain was running the whole harness; the runner's wall-clock concurrency assertion failed on load and turned a green gate red (`gate-3.9-w1b`).
- Where: `tests/scripts/run-all-selection.sh` ("with no -j, suites run concurrently"); orchestrator gate timing
- Spec: .workflow/specs/done/002-review-lessons
- Prevented by: none yet for the assertion (shelved as `.workflow/deferred/concurrency-check-timing.md`); the orchestrator runs one harness at a time

## Match a review lesson on the mistake its symptom names, not its consequence clause
- What happened: the cheap-tier review-lessons lens read a lesson's "..., so <consequence>" clause as a matching condition and dropped a plain repeat of the mistake to confidence 60, reporting nothing (JRN-001 live run 2).
- Where: `.agents/agents/review-lessons.md` § Method and Scoring
- Spec: .workflow/specs/done/002-review-lessons
- Prevented by: the lens definition matches on the mistake and treats the consequence as context (T3 fix, 2026-10-22)

## Check the deferred shelf by concept before writing a backlog item
- What happened: two discovered-work backlog items were written at 00.26 without a shelf check and both duplicated shelved items (`002-review-lessons-disc-001` with `research-model-map.md`, `-002` with `concurrency-check-timing.md`); the review-lessons lens caught it from retrospective 004's lesson.
- Where: `.agents/skills/feature-workflow/modules/discovered-work.md` 00.26; `.workflow/specs/work-backlog/`
- Spec: .workflow/specs/done/002-review-lessons
- Prevented by: none yet; a shelf check at 00.26 is a candidate next feature

## Edit frontmatter with Edit or `yq --front-matter=process`, never `--front-matter=extract -i`
- What happened: `yq --front-matter=extract -i` rewrote two work-backlog items as their frontmatter alone, deleting the body; one was restored from git, the other from the session.
- Where: main-session status edits of `.workflow/specs/work-backlog/*.md` (00.26, 5.9)
- Spec: .workflow/specs/done/004-scoped-test-runs
- Prevented by: partly: four `permissions.deny` rules in the settings template and `.claude/settings.json` refuse `yq --front-matter=extract` with `-i` or `--inplace` (spec 00010, confirmed live); other spellings such as `-Pi` stay open (`.workflow/deferred/frontmatter-extract-write-guard.md`)

## Quote heredocs that write markdown (`<<'EOF'`), or use Write
- What happened: an unquoted `<<EOF` holding markdown ran its backticked code spans as shell commands and hung the shell, leaving an empty `.workflow/deferred/` file.
- Where: main-session Bash writes of `.workflow/` markdown (3.14)
- Spec: .workflow/specs/done/004-scoped-test-runs
- Prevented by: none yet

## Point at a folder instead of restating its tree in the README
- What happened: the README's hooks and helper-script lists drifted from the tree; `worktree-write-guard.sh` and five helper scripts are missing.
- Where: `README.md` (hooks and helper lists)
- Spec: none (found by project-standards discovery, 2026-10-21)
- Prevented by: `.workflow/rules.md` § Cross-cutting policy (the README never restates the tree)
