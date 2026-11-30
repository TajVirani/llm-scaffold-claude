## Link to issue

No tracker issue yet: the workflow does not create one when a spec starts.

Source: GitHub issue https://github.com/TajVirani/llm-scaffold-claude/issues/6 (not closed by this merge; no tracker is set up).

## What changed

- The write guard (`check-write.sh`) lets the main session add one well-formed open line, with the next `B<n>`, to the backlog list of a spec whose status is `done`, before or after the Done folder move; a missing list may be created with that line as `B1`. Every other write to that list is denied, and the deny names this rule. The check lives in a new sourced file, `scripts/_done-backlog.sh`, and takes its inputs as arguments, so `check-write.sh` stays under 300 code lines.
- Every backlog verdict the guard gave before is unchanged; sub-agents are still denied every backlog write.
- Both write-guard hooks pass the proposed list to the guard for a backlog path; the Codex hook gains a small hunk applier (`codex_patch_apply`) and now builds the proposed content for a spec.md Add and a backlog add through one error-checked helper, so a spec.md Add or Update whose content cannot be built is denied instead of allowed.
- Sign-off 5.4 runs `pr-quality --out artifacts/sign-off-5.4/pr-quality.md` and records each finding as a waiting discovered-work item, so the 5.5 list question can keep it for later and 5.9 adds it to the backlog.
- A leftover found after sign-off (a late line) is ruled on in chat at 5.8, as `discovered-work.md` and `PLAN/decision-flow-reference.md` now say beside the 5.5 ask; 00.26's done spec variant is the one place that says how it is added, logged and committed: through `commit-workflow-data.sh --cwd <spec checkout>` until the spec branch is merged, then with `git commit` in the main checkout, under the subject `Workflow data for NNN-slug: keep B<n> for later`. 5.8 points to it.
- `pr-quality` takes `--out <path>` and gives each finding a `Recommended: fix | keep for later | drop` line.
- The backlog template numbers a line as the highest on the list plus one.

## Why the change

- Work found at the end of a spec had nowhere to go: the guard admitted backlog writes only at 00.26 and 5.9, a `done` spec's step cannot change, and the Done folder move deletes `.step` (issue #6, Commonplace spec 00046).
- pr-quality findings at 5.4 reached the stakeholder only as known gaps, so they could not be kept for later.
- The stakeholder wants no kept work lost or kept outside the workflow, without weakening the guard for any other write (CAP-NEW-late-backlog-writes).

## Why this approach

- The guard judges the change itself (one appended well-formed line, nothing else) because a `done` spec has no step marker to check, and setting one would reopen a closed status (D6).
- The new case sits last in the backlog rule, so no existing verdict can change.
- Placement was split (D1): feature-workflow owns the guard and the steps; pr-quality's change stays self-contained because `standalone-skills` may depend on no module. The done-spec check sits in feature-workflow's own `scripts/`, not in shared core, because only `check-write.sh` uses it (D12).
- After the move the line itself records the ruling, keeping the Done folder closed (D8).

## Special things to note

- Report: [report.md](.workflow/specs/00020-backlog-after-sign-off/report.md). Task PRs: none (gh is not installed; all tasks merged locally).
- This branch went through sign-off three times: the first 5.5 folded eight pr-quality fixes back in as a change request (D13), the second five more (D15).
- Main is merged into the branch twice: spec 00022 (honest test results; two append-only conflicts in `tests/README.md` and `.workflow/deferred/browser-suite.md` kept both sides) and `chore/trim-tests` (two header-text conflicts in `tests/README.md` and `tests/hooks/write-guards.sh`: main's text kept, the 00020 JRN-005 clause added).
- Single test checks timed out under machine load (load average about 15) and passed when their suites ran alone; the 5.4 run passed whole.
- Browser gate skipped: no browser suite in this repo ([.workflow/deferred/browser-suite.md](.workflow/deferred/browser-suite.md)).
- Hooks are covered through fixtures only, not live Claude Code or Codex runs.

## How to test

1. Run `tests/run-all.sh --suite scripts/check-write-paths --suite scripts/commit-workflow-data --suite hooks/write-guards --suite hooks/codex-adapters --suite lint/done-folder-docs --suite lint/pr-quality-docs`. Expected: all pass, including the checks named "00020 JRN-00n".
2. Run `tests/run-all.sh`. Expected: `TOTAL passed=5009 failed=0` (85 suites).

## Blast radius

- `feature-workflow`: `scripts/check-write.sh` and the new `scripts/_done-backlog.sh` (every guarded write passes through them), `scripts/commit-workflow-data.sh` and `scripts/status-transition.sh` (headers only), `modules/sign-off.md`, `modules/discovered-work.md`, `references/conventions.md`, `assets/work-backlog.md`, `assets/report.md`.
- `hooks`: `workflow-write-guard.sh` (header only), `codex-write-guard.sh`, `_codex-patch.sh`; every Codex apply_patch to spec.md or a backlog path now builds proposed content through one helper.
- `standalone-skills`: `pr-quality/SKILL.md`.
- Docs: `PLAN/decision-flow-reference.md`, `PROVENANCE.md`, `tests/README.md`.
- Untouched: `move-to-done.sh`, every other guard rule, the step ids.

## Risk and reversibility

Risk: Low - a new allow case in the write guard, checked last and fenced by a whole-list comparison; a mistake fails closed (a denied write), never open. The Codex helper change closes a fail-open path.
Reversibility: Easy - revert the merge commit; no data or settings change.

## Areas, concepts and seams changed

- Interfaces whose shape changed: `check-write.sh`'s backlog verdicts (a new allow case for `done` specs); the Codex guard passes `--proposed` for backlog paths and denies a spec.md Add or Update it cannot build; `pr-quality --out <path>` and its `Recommended:` line.
- Concepts: Work backlog, Discovered work, Done folder.
- Modules: feature-workflow (write guard and its sourced done-spec check, sign-off 5.4/5.8, discovered-work 00.26), hooks (Codex guard and patch library), standalone-skills (pr-quality).

## How to undo this PR

1. `git revert -m 1 <merge commit>` on main.
2. Nothing else to restore: backlog lines already added stay valid lines.
