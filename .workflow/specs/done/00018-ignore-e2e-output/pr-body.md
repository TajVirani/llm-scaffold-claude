## Link to issue

No tracker issue yet: the workflow does not create one when a spec starts.

## What changed

- The evidence-capture hook writes a `.gitignore` into each evidence folder before it files anything. It names only the hook's own outputs (`.gitignore`, `e2e-results.json`, `evidence-index.json`, `JRN-*/`, `untagged/`), never `*`, so toolchain and audit records in the same folder stay committed.
- `install.sh` adds `test-results/` and `playwright-report/` to the `.gitignore` block it manages. This repo's own block carries the same two lines.
- The workflow docs now say the evidence stays on disk and out of git:
  - verification-setup 1.4 drops the hand copy of the browser report beside `harness.json`;
  - implementation-finish 3.10 has the hand-copy fallback write the same `.gitignore`;
  - the 5.4 report shows each journey's outcome and local path as text instead of a link;
  - the example e2e profile and the retrospective's evidence inventory say where the ignore lines come from.
- New and extended checks:
  - `hooks/evidence-capture`, `scripts/commit-workflow-data` and `scripts/install-payload` are extended.
  - `lint/browser-suite-evidence-docs` is new.

## Why the change

- In a target project, every browser-suite run's screenshots, traces, videos, logs and reports ended up committed with the workflow data. That cluttered the history and the diffs reviewers read.
- The example e2e profile claimed the runner's output was gitignored, but nothing wrote those lines.
- Only the tests themselves should be committed. The evidence still needs to stay on disk while the spec is built, reviewed and signed off.

## Why this approach

- The hook writes the ignore file itself, the same way the handoff folder keeps itself out of git. Doing it all in `install.sh` would have meant copying the hook's folder layout into ignore patterns, and existing projects would only get it after re-running the installer.
- The ignore file names the hook's own outputs instead of `*`, because run-toolchain and the stop audit write their records into the same folder, and those must stay committed.
- It is written right after the folder is created, so a run that fails partway still leaves only ignored files.
- The runner's own folders are project-level, so they go in the install block.
- Nothing new was created: the hook folder layout, the install block and five docs were extended.

## Special things to note

- Report: [report.md](report.md). Task PRs: none. The GitHub CLI is not installed here, so each task was merged locally.
- This repo has no browser suite. The change is proven on a Playwright-shaped fixture report, not a real Playwright run.
- Codex firing the hook after a live browser-suite run was not checked, only its template wiring.
- Spec 00026-evidence-tied-to-its-run also edits `evidence-capture.sh`. Whichever spec merges second adds the other's new hook output to the ignore list.
- Two low PR-quality notes are left as known gaps:
  - the hook's output list appears in three places in `evidence-capture.sh`;
  - the new lint suite brings its own section and sentence helpers.
- Evidence already committed by earlier specs stays tracked: [.workflow/deferred/tracked-evidence-cleanup.md](../../../deferred/tracked-evidence-cleanup.md).
- An interrupted run's leftovers are not cleared on re-run: [.workflow/deferred/evidence-rerun-leftovers.md](../../../deferred/evidence-rerun-leftovers.md).

## How to test

1. Run `tests/run-all.sh --suite hooks/evidence-capture --suite scripts/commit-workflow-data --suite scripts/install-payload --suite lint/browser-suite-evidence-docs`. Expected: every suite prints `PASS`, with 0 failed.
2. Run `tests/run-all.sh`. Expected: `TOTAL passed=4976 failed=0`.
3. In a target project, re-run `install.sh`, run the browser suite, then run `git status`. Expected: no `test-results/`, no `playwright-report/`, and no files under the spec's `artifacts/e2e-*/`.

## Blast radius

- `.agents/hooks/evidence-capture.sh`: one more file write per filed run. It reaches every target project where the hook is wired (Claude and Codex).
- `install.sh` and `.gitignore`: two more lines in the managed block on the next install or upgrade.
- Docs only: `feature-workflow` (`verification-setup.md`, `implementation-finish.md`, `sign-off.md`, `assets/report.md`), `project-setup` (example e2e profile) and `retrospective` (`modules/evidence.md`).
- Untouched: `commit-workflow-data.sh`, `check-merge-artifacts.sh` and `run-toolchain.sh`, which already skip ignored files. Result files and toolchain records are also unchanged.

## Risk and reversibility

Risk: Low - the hook only adds a small file in folders it creates; the worst case is an evidence file a future change adds but forgets to list, which would be committed as before.
Reversibility: Easy - revert the merge commit; already-filed evidence folders keep their `.gitignore` until deleted.

## Areas, concepts and seams changed

- The evidence-capture folder layout gains a `.gitignore` written before any evidence. Its outputs and the re-run cleanup are otherwise unchanged.
- The install `.gitignore` block (`GI_ENTRIES`) gains the browser-suite run output lines.
- Glossary concepts: **Browser-suite evidence** and **Browser-suite run output**.
- Modules: hooks (owner), installer, feature-workflow, project-setup, retrospective, tests.

## How to undo this PR

1. Revert the merge commit of `spec/00018-ignore-e2e-output` on the main branch.
2. In a target project, re-run `install.sh` to drop the two block lines. Delete any evidence folder `.gitignore` files if the evidence should be committed again.
