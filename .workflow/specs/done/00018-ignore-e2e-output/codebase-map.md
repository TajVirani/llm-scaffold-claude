# Codebase map: Keep raw run output out of git

Affected area: hooks: `.agents/hooks`; installer: `install.sh` (the managed gitignore block, `GI_ENTRIES` at `install.sh:138`, written at `:701-715`), `.agents/install-manifest.txt`; project-setup: `.agents/skills/project-setup`; feature-workflow: `.agents/skills/feature-workflow`, including `scripts/run-toolchain.sh` and `scripts/commit-workflow-data.sh`; retrospective: `.agents/skills/retrospective`; lib: `.agents/lib`; tests: `tests`.

## Relevant code

| Item | What it does today | Source |
| --- | --- | --- |
| evidence-capture hook: files the Playwright report and its attachments into the spec checkout | Copies `e2e-results.json`, each attachment (by journey id, `untagged/` otherwise) and writes `evidence-index.json` under `<spec>/artifacts/<task-id>/` (run-toolchain `--task-id`) or `<spec>/artifacts/e2e-<run-id>/`. Replaces its own earlier output in a reused dir only when that dir already holds `evidence-index.json` (`:214`). | `.agents/hooks/evidence-capture.sh:19-27`, `:212-218`, `:264-300` |
| Report location and matching | Reads the report at `<run dir>/<e2e_report>` (profile key; default `test-results/e2e-results.json`), stale after 15 min. Matches commands starting with the profile `e2e` value or `npx playwright test`, or `run-toolchain.sh ... --e2e`. Never runs the suite; always exits 0. | `.agents/hooks/evidence-capture.sh:36`, `:49-54`, `:155-176` |
| Spec checkout choice in the hook | `wf_project_root` gives the checkout; the in-flight spec is the one whose `.step` is newest. A scratch worktree under `.workflow/.worktrees/` files into the checkout it sits in. | `.agents/hooks/evidence-capture.sh:10-12`, `:72-76`, `:185-202` |
| Browser-suite run output (`test-results/e2e/`, `test-results/e2e-results.json`, `playwright-report/`) | Written by Playwright into the run directory (project root or worktree). The example profile says all three "are gitignored"; no workflow script writes or ignores them. | `.agents/skills/project-setup/assets/profiles/examples/e2e-browser.md:18`, `:44-50` |
| run-toolchain.sh evidence dir | Evidence dir is `<spec>/artifacts/<task-id>/` in the spec checkout. The output of each key, `e2e` included, is appended to `toolchain.txt`; `toolchain.json` is written beside it. | `.agents/skills/feature-workflow/scripts/run-toolchain.sh:89`, `:268`, `:417-418`, `:440-449`, `:525` |
| install.sh gitignore entries | `GI_ENTRIES` holds the seven local-state lines; no `artifacts`, `test-results` or `playwright-report` entry. Written as a marker block. | `install.sh:34-37`, `:138`, `:701-715`, `:1053-1056` |
| This repo's .gitignore block | Same seven lines as `GI_ENTRIES`, inside the workflow-2.0 marker. | `.gitignore:8-16` |
| Claude hook wiring | `evidence-capture.sh` under PostToolUse and PostToolUseFailure, matcher Bash, timeout 60. | `.agents/hooks/claude-settings.template.json:72-94` |
| Codex hook wiring | `evidence-capture.sh` under PostToolUse, matcher Bash. | `.agents/hooks/codex-hooks.template.json:52` |
| commit-workflow-data.sh staging | Stages the whole `<spec-dir>` (so `artifacts/` is included) with `git add -A`, which skips ignored files; then `work-backlog`, then `.workflow/` minus `specs/` and `initiatives/`. Pre-check refuses only when `.step`, `.worktrees/`, `.spec-worktrees/`, `.handoff/` or `.standards-staging/` is not ignored. | `.agents/skills/feature-workflow/scripts/commit-workflow-data.sh:3-10`, `:70-72`, `:79`, `:84-86` |
| check-merge-artifacts.sh | `git diff --name-only` (tracked files only) from merge-base to `--rev`, restricted to `<spec>/artifacts/`. Any change exits 1. | `.agents/skills/feature-workflow/scripts/check-merge-artifacts.sh:3-6`, `:62-67` |
| workflow-paths.sh | Has no artifacts or e2e variable. `wf_rewrite_spec_path` excludes worktree, spec-worktree, handoff and staging folders from rewrites. | `.agents/lib/workflow-paths.sh:91-119`, `:642-643` |
| Spec move at 5.8 | `wf_rewrite_move` is a plain `mv` of the whole spec folder; it queues only tracked paths for the commit, so ignored files move on disk too. | `.agents/lib/workflow-paths.sh:383-423`; `.agents/skills/feature-workflow/scripts/move-to-done.sh:144` |
| run-toolchain.sh reuse and `toolchain.txt` | A whole-record hit (`--reuse`, and `--reuse-check`, which uses the same match) needs `toolchain.txt` beside the candidate `toolchain.json`; on a hit both are copied into this run's dir. A per-key hit does not check that the file exists; it only names it in the new `toolchain.txt` section. | `.agents/skills/feature-workflow/scripts/run-toolchain.sh:59-67`, `:309-310`, `:319-323`, `:363-386`, `:465-466` |
| Post-merge harness check (5.8) | After a local merge, from the main checkout, after the spec worktree is removed: `run-toolchain.sh --spec-dir .workflow/specs/done/NNN-slug --task-id post-merge --work-type test-harness --cwd "$PWD" --reuse-check`; exit 1 runs the harness again. | `.agents/skills/feature-workflow/modules/sign-off.md:261-281` |
| Spec worktree removal | Sign-off removes the spec worktree once the spec branch is merged. `spec-worktree.sh remove` refuses on `git status --porcelain` output, which does not list ignored files, then `git worktree remove` deletes the folder with the ignored files in it. | `.agents/skills/feature-workflow/modules/sign-off.md:261`, `:267-271`; `.agents/skills/feature-workflow/scripts/spec-worktree.sh:170-173` |
| Readers of `toolchain.txt` | Implementation and integration results point to it; review-standards and review-combined read it as the 3.5 tool output; the audit hook's failure digest falls back to its path; the 5.4 report pastes the harness summary line from it and links it. | `.agents/agents/implementation.md:126`; `.agents/agents/integration.md:103`; `.agents/agents/review-standards.md:32`; `.agents/agents/review-combined.md:27`; `.agents/hooks/post-implementation-audit.sh:272`; `.agents/skills/feature-workflow/modules/sign-off.md:49`, `:65` |
| Harness report `harness.json` | 1.4 writes the known-bad harness run to `artifacts/phase-1-known-bad/harness.json` and copies the e2e JSON report beside it; 2.5 reads both to list the Phase 1 tests; the test-harness example profile writes `artifacts/<id>/harness.json`. | `.agents/skills/feature-workflow/modules/verification-setup.md:138-139`; `.agents/skills/feature-workflow/modules/task-breakdown.md:86`; `.agents/skills/project-setup/assets/profiles/examples/test-harness.md:18` |
| install.sh managed gitignore block | Every run replaces the block's content with `GI_ENTRIES` and keeps lines outside the markers; lines an earlier run wrote in the block that the payload no longer has are listed as retired. Lines added inside the block by hand are lost on the next run. | `install.sh:574-576`, `:592-598`, `:701-715` |

Where browser-suite evidence is written and read:

- Written to `artifacts/`: the hook (3.10/3.12, sign-off `run-toolchain`); 1.4, including a manual copy of the JSON report into `artifacts/phase-1-known-bad/` (`verification-setup.md:131-146`, `:157-164`).
- Committed: 1.5 `git add .workflow/specs/NNN-slug` (`verification-setup.md:172-177`); 3.2 and 3.16 workflow-data commits (`implementation-waves.md:69-72`, `:127-131`); hand-off (`implementation-finish.md:30`).
- Read during the run: 3.11 (`implementation-finish.md:9`); 3.16 gate (`implementation-waves.md:114-125`); 4.x review-end-state (`.agents/agents/review-end-state.md:27`, `:49`, `:52`).
- Read at sign-off: 5.4 links to `toolchain.txt` and per-journey folders (`sign-off.md:49-51`; `assets/report.md:51-55`).
- Read by the retrospective: `.agents/skills/retrospective/modules/evidence.md:15`, gathered at its SKILL.md step 2 (`:54-61`).

## Seams and interfaces

| Interface | Shape (signature, type, contract) | Callers | Source |
| --- | --- | --- | --- |
| evidence-capture hook | stdin: PostToolUse(Bash) or PostToolUseFailure JSON (`tool_input.command`, `cwd`). stdout: `hookSpecificOutput.additionalContext` or `systemMessage`. Exit 0 always. | Claude settings (PostToolUse, PostToolUseFailure); Codex hooks (PostToolUse) | `.agents/hooks/evidence-capture.sh:6-8`, `:29-32`; `claude-settings.template.json:72-94`; `codex-hooks.template.json:52` |
| Playwright JSON report contract | JSON reporter `outputFile` must equal profile key `e2e_report`, relative to the run dir (default `test-results/e2e-results.json`). | Profile `## Toolchain`; the example config | `.agents/hooks/evidence-capture.sh:49-51`, `:155-157`; `examples/e2e-browser.md:49`, `:104`; `project-setup/assets/profiles/TEMPLATE.md:36` |
| run-toolchain.sh | `--spec-dir --task-id --work-type --cwd [--e2e] [--reuse]`; stdout one JSON object; writes `artifacts/<task-id>/toolchain.{txt,json}`. | `implementation-finish.md:7` (3.10); `verification-setup.md:133` (1.4); `sign-off.md:46` (5.4) | `.agents/skills/feature-workflow/scripts/run-toolchain.sh:12-19`, `:89-91` |
| commit-workflow-data.sh | `<spec-dir> -m <msg> [--cwd]`; exit 0 committed or nothing, 1 wrong branch or merge in progress, 2 usage or not gitignored. | `implementation-waves.md:72` (3.2), `:130` (3.16); `implementation-finish.md:30`; `spec-worktree.sh:132` | `.agents/skills/feature-workflow/scripts/commit-workflow-data.sh:12-23` |
| check-merge-artifacts.sh | `--spec-dir --rev [--cwd]`; exit 0 clean, 1 refused (lists paths), 2 usage. | `verification-setup.md:105` (1.2/1.3); `implementation-shared-core.md:28` (3.2); `implementation-waves.md:117` (3.16) | `.agents/skills/feature-workflow/scripts/check-merge-artifacts.sh:8-17` |
| GI_ENTRIES | Bash array; written verbatim into the target `.gitignore` marker block and compared by tests. | `install.sh` only | `install.sh:138`, `:701-715` |
| evidence-capture folder layout | `<spec>/artifacts/<dest_name>/` holding `e2e-results.json`, `evidence-index.json`, `JRN-NNN/` and `untagged/` with `<name>[-retry<r>][-<k>].<ext>`. `dest_name` is the literal `--task-id`, else `e2e-<YYYYMMDDTHHMMSSZ>-<sha\|nogit>`. Index `files[]` paths are relative to `dest`. | 3.11, 4.x review-end-state, 5.4 | `.agents/hooks/evidence-capture.sh:206-212`, `:287`, `:291-300` |
| re-run cleanup | When `evidence-index.json` exists in `dest`, deletes only `JRN-*`, `untagged`, `evidence-index.json` and `e2e-results.json`; everything else in the folder stays. | the hook itself; pinned by the test at `:188-189` | `.agents/hooks/evidence-capture.sh:214-217` |
| post-implementation-audit evidence files | Writes `audit-loop.json` and `audit.json` into `<spec>/artifacts/<task-id>/` (task id, `phase-1-<wt>` or `integration-<wt>`); appends to `<spec>/artifacts/audit-warnings.jsonl`. | SubagentStop | `.agents/hooks/post-implementation-audit.sh:107-113`, `:258-289` |
| workflow-paths (sourced) | `wf_project_root`, `wf_marker_order_key`, `WF_SPECS`, `WF_PROFILES` | evidence-capture | `.agents/hooks/evidence-capture.sh:47`, `:76`, `:135`, `:194` |
| External dependencies | jq, mikefarah yq v4, git and base64; the Playwright JSON report is read from disk and replaced by a fixture (`write_report`) in the test; run-toolchain.sh is parsed, never called, and writes to the same folder. | evidence-capture | `.agents/hooks/evidence-capture.sh:42`, `:110-128`; `tests/hooks/evidence-capture.sh:44-79` |
| test harness helpers | `preflight`, `new_workdir`, `make_fixture_repo`, `git_commit_all`, `git_init_repo`, `copy_agents`, `check`, `eq`, `shellcheck_files`, `finish` from `tests/lib/common.sh` | `tests/hooks/evidence-capture.sh` | `tests/hooks/evidence-capture.sh:10-15`, `:30`, `:257-265` |

## Prior decisions

| Decision or item | What it says | Source |
| --- | --- | --- |
| rules: gitignore block | Keep the `.gitignore` workflow marker block in step with `GI_ENTRIES`; this repo's install is refused, so nothing refreshes it here. | `.workflow/rules.md` § Cross-cutting policy (line 147) |
| CAP-007 | Sub-agents write result files under `artifacts/`; an artifacts gate refuses any merge that changes `artifacts/`. | `.workflow/capabilities.md` (CAP-007 row) |
| CAP-015 | Handoff folder `.workflow/.handoff/` is kept out of git by its own `.gitignore`, not by the root block alone: a precedent for a self-ignored folder. | `.workflow/capabilities.md` (CAP-015 row) |
| Retrospective 004, Findings | "Workflow-data commits carry other specs' files": accepted by the stakeholder. | `.workflow/decisions/retrospectives/004-scoped-test-runs.md` § Findings |
| Deferred: known-bad-evidence-path.md (partial match) | Shelved (AFK, from spec 006): 1.4 evidence landed in the throwaway worktree, not the main checkout's spec folder. Today 1.4 names `<spec checkout>` at `verification-setup.md:131`, `:146`. | `.workflow/deferred/known-bad-evidence-path.md` § Summary, § Evidence |
| Deferred: browser-suite.md (adjacent) | This repo has no e2e-browser profile, so the light-path browser gate is skipped as a 3.14 gap. Concerns this repo, not target projects. | `.workflow/deferred/browser-suite.md` § Summary |
| Deferred: sign-off-scoped-commit.md (adjacent) | The sign-off commit of what is left on the spec branch stages too much (an untracked draft folder). | `.workflow/deferred/sign-off-scoped-commit.md` § Summary |
| Deferred: in-review-hand-off.md (adjacent) | Every route to `in-review` must run the hand-off, including the last workflow-data commit. | `.workflow/deferred/in-review-hand-off.md` § Summary |
| Doc disagrees with code | The example profile says the run output "All three are gitignored"; install.sh writes no such entry, and project-setup must leave `.gitignore` untouched. | `examples/e2e-browser.md:18` vs `install.sh:138` and `.agents/skills/project-setup/SKILL.md:16` |

## Library options

Not evaluated: no new library named; the change is gitignore lines and shell edits to existing scripts.

## Module audit

Owning module: hooks (`.agents/hooks/**`)

| Kind | Finding | Source |
| --- | --- | --- |
| reuse | The folder name is chosen in one place: a literal run-toolchain `--task-id` gives `artifacts/<task-id>/`; an empty task id, one holding `/`, or one starting with `.` gives `artifacts/e2e-<UTC timestamp>-<short sha>/`. `mkdir -p "$dest"` is the single point where the folder is created, so an ignore file can be written right after it. | `.agents/hooks/evidence-capture.sh:206-213` |
| reuse | The hook's own names in a folder are a closed set: `e2e-results.json`, `evidence-index.json`, `JRN-<3+ digits>/` and `untagged/`. Attachments go only inside those group folders; nothing else is written into `$dest`. | `.agents/hooks/evidence-capture.sh:218`, `:224`, `:232`, `:264`, `:270-276`, `:300` |
| reuse | The re-run cleanup lists exactly the hook's own entries and removes no dotfile, so a `.gitignore` written there stays across re-runs; writing it again overwrites it. | `.agents/hooks/evidence-capture.sh:214-217` |
| reuse | The test fixture is a real git repo with a committed root `.gitignore` (`.workflow/specs/*/.step`, `test-results/`); artifacts folders are created after that commit, so `git status --porcelain` or `git check-ignore` assertions work directly. | `tests/hooks/evidence-capture.sh:13-30` |
| reuse | Test helpers `hook`, `art` (newest `e2e-*` dir, `-type d`), `clean_art`, `ctx`, `sysmsg`. The task-folder case seeds `artifacts/e2e-r1/toolchain.txt` holding `keep` and runs `hook "$RT"` twice; no `toolchain.json` is seeded. Count checks use plain `ls`, which hides dotfiles. | `tests/hooks/evidence-capture.sh:81-93`, `:125`, `:181-191`, `:189` |
| gap | No hook writes any `.gitignore`; the handoff folder's is only skipped by `session-start-resume.sh`. | `.agents/hooks/session-start-resume.sh:42`; `.agents/hooks/evidence-capture.sh:212-218` |
| gap | No test covers ignore status: nothing checks that filed evidence stays out of `git status`, or that `toolchain.txt` beside it is still visible. | `tests/hooks/evidence-capture.sh:181-191` |
| gap | The cleanup runs only when `evidence-index.json` exists, so leftovers of an interrupted run are not removed and the clash counter names new files `-2` beside them. | `.agents/hooks/evidence-capture.sh:53-54`, `:214-216`, `:276` |
| constraint | Order matters: the hook exits 0 silently on any error and leaves what it wrote; files written before the ignore file exists are not covered by it. Write the ignore file first, right after `mkdir`. | `.agents/hooks/evidence-capture.sh:53-54`, `:213-218` |
| constraint | `e2e-<run-id>/` is new on every direct run and only the hook writes there; `<task-id>/` is shared, run-toolchain writes `toolchain.txt`/`toolchain.json` there first, and the hook must leave them alone. | `.agents/hooks/evidence-capture.sh:23-24`, `:215` |
| constraint | `post-implementation-audit.sh` writes `audit-loop.json`, `audit.json` and `toolchain-digest.txt` into `artifacts/<task-id>/`, and `artifacts/audit-warnings.jsonl`. A blanket `*` in a task folder would hide these if an e2e `--task-id` matched one of those ids. | `.agents/hooks/post-implementation-audit.sh:107-113`, `:217-234`, `:258-289` |
| constraint | The hook always exits 0 and prints one JSON object or nothing; a note path exits before the folder exists. | `.agents/hooks/evidence-capture.sh:32`, `:70`, `:171-177`, `:203` |
| constraint | The header comment documents the folder contents and re-run rule; a layout change must update it. `check-comments.sh` flags a journey or task id or a `.workflow/` path in a body comment. | `.agents/hooks/evidence-capture.sh:15`, `:23-28`, `:215` |
| constraint | Files go into the spec checkout from `wf_project_root`, not the run directory; a scratch worktree under `.workflow/.worktrees/` files into the checkout it sits in. | `.agents/hooks/evidence-capture.sh:72-76`, `:212`; `tests/hooks/evidence-capture.sh:193-205` |

## Not found

- An `.gitignore` entry for `artifacts/`, `test-results/` or `playwright-report/` in any installer, manifest or project-setup file: searched `install.sh`, `.agents/install-manifest.txt`, `.agents/skills/project-setup/**`, root `.gitignore`. Reported by retrieval.
- An ADR, pitfall or rule about evidence being committed or ignored: searched `.workflow/decisions/adr/`, `pitfalls.md`, `rules.md`, `capabilities.md`. Reported by retrieval.
- A test that asserts run output is not committed or that `test-results/` is ignored: searched `tests/**`; only the evidence-capture fixture (`tests/hooks/evidence-capture.sh:29`) mentions `test-results/`. Reported by retrieval.
- Whether `tests/scripts/run-toolchain.sh` and `tests/scripts/spec-worktree.sh` pin the e2e key's `toolchain.txt` or the commit calls: not opened. Reported by retrieval.
- Whether the retrospective runs before or after the 5.8 move: not verified. Reported by retrieval.
- Deferred shelf: all top-level files compared by concept; only `known-bad-evidence-path.md` is a partial match (not this request: it is about where 1.4 evidence lands, not whether it is committed). Reported by retrieval.
- Any hook that writes a `.gitignore` or a self-ignoring folder: searched `.agents/hooks/**`. Reported by module-audit.
- Where the 3.10 `--task-id` for an `--e2e` run comes from, and whether it can equal a Phase 3 task id, `phase-1-*` or `integration-*` folder: lives in `implementation-finish.md` and `run-toolchain.sh`; not read. Reported by module-audit.
- What `.workflow/.handoff/.gitignore` (the CAP-015 precedent) contains: its writer is not in hooks; not read. Reported by module-audit.
- A test assertion on git status or ignore state for filed evidence: searched `tests/hooks/evidence-capture.sh`. Reported by module-audit.
