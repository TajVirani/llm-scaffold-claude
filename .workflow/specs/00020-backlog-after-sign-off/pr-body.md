## Link to issue

No tracker issue yet: the workflow does not create one when a spec starts.

Source: GitHub issue https://github.com/TajVirani/llm-scaffold-claude/issues/6 (not closed by this merge; no tracker is set up).

## What changed

- The write guard (`check-write.sh`) lets the main session add one well-formed open line, with the next `B<n>`, to the backlog list of a spec whose status is `done`, before or after the Done folder move; a missing list may be created with that line as `B1`. Every other write to that list is denied, and the deny names this rule.
- Every backlog verdict the guard gave before is unchanged; sub-agents are still denied every backlog write.
- Both write-guard hooks pass the proposed list to the guard for a backlog path; the Codex hook gains a small hunk applier (`codex_patch_apply`) to build it.
- Sign-off 5.4 runs `pr-quality --out artifacts/sign-off-5.4/pr-quality.md` and records each finding as a waiting discovered-work item, so the 5.5 list question can keep it for later and 5.9 adds it to the backlog.
- 5.8 and discovered-work 00.26 say how a leftover found after sign-off is added: the stakeholder rules keep in chat first, the line carries origin node `5.8`, and after the move its Evidence ends `kept by the stakeholder at 5.8, <date>`.
- `pr-quality` takes `--out <path>` and gives each finding a `Recommended: fix | keep for later | drop` line.
- The backlog template numbers a line as the highest on the list plus one.

## Why the change

- Work found at the end of a spec had nowhere to go: the guard admitted backlog writes only at 00.26 and 5.9, a `done` spec's step cannot change, and the Done folder move deletes `.step` (issue #6, Commonplace spec 00046).
- pr-quality findings at 5.4 reached the stakeholder only as known gaps, so they could not be kept for later.
- The stakeholder wants no kept work lost or kept outside the workflow, without weakening the guard for any other write (CAP-NEW-late-backlog-writes).

## Why this approach

- The guard judges the change itself (one appended well-formed line, nothing else) because a `done` spec has no step marker to check, and setting one would reopen a closed status (D6).
- The new case sits last in the backlog rule, so no existing verdict can change.
- Placement was split (D1): feature-workflow owns the guard and the steps; pr-quality's change stays self-contained because `standalone-skills` may depend on no module.
- After the move the line itself records the ruling, keeping the Done folder closed (D8).

## Special things to note

- Report: [report.md](.workflow/specs/00020-backlog-after-sign-off/report.md). Task PRs: none (gh is not installed; all tasks merged locally).
- Browser gate skipped: no browser suite in this repo ([.workflow/deferred/browser-suite.md](.workflow/deferred/browser-suite.md)).
- Hooks are covered through fixtures only, not live Claude Code or Codex runs; a list with CRLF endings may be denied (fails closed).
- pr-quality at 5.4 found small fix-recommended items; how each was ruled is in the design log's Sign-off entry.
- The 3.9 gate after rework reused an earlier record although files changed; the whole harness was run by hand (4961 passed, 0 failed).

## How to test

1. Run `tests/run-all.sh --suite scripts/check-write-paths --suite hooks/write-guards --suite hooks/codex-adapters --suite lint/done-folder-docs --suite lint/pr-quality-docs`. Expected: all pass, including the checks named "00020 JRN-00n".
2. Run `tests/run-all.sh`. Expected: `TOTAL passed=4961 failed=0`.

## Blast radius

- `feature-workflow`: `scripts/check-write.sh` (every guarded write passes through it), `scripts/status-transition.sh` (header only), `modules/sign-off.md`, `modules/discovered-work.md`, `references/conventions.md`, `assets/work-backlog.md`, `assets/report.md`.
- `hooks`: `workflow-write-guard.sh` (header only), `codex-write-guard.sh`, `_codex-patch.sh`; every Codex apply_patch to a backlog path now builds proposed content.
- `standalone-skills`: `pr-quality/SKILL.md`.
- Untouched: `move-to-done.sh`, `commit-workflow-data.sh`, every other guard rule, the step ids.

## Risk and reversibility

Risk: Low - a new allow case in the write guard, checked last and fenced by a whole-list comparison; a mistake fails closed (a denied write), never open.
Reversibility: Easy - revert the merge commit; no data or settings change.

## Areas, concepts and seams changed

- Interfaces whose shape changed: `check-write.sh`'s backlog verdicts (a new allow case for `done` specs); the Codex guard now passes `--proposed` for backlog paths; `pr-quality --out <path>` and its `Recommended:` line.
- Concepts: Work backlog, Discovered work, Done folder.
- Modules: feature-workflow (write guard, sign-off 5.4/5.8, discovered-work 00.26), hooks (Codex guard and patch library), standalone-skills (pr-quality).

## How to undo this PR

1. `git revert -m 1 <merge commit>` on main.
2. Nothing else to restore: backlog lines already added stay valid lines.
