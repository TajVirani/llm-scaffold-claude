# Verification plan: Keep e2e test output out of git

Spec: [spec.md](spec.md)

## End state

- [ ] CAP-NEW-untracked-e2e-output: after evidence-capture files a run into `artifacts/e2e-<run-id>/` or `artifacts/<task-id>/`, `git status --porcelain` in the fixture project lists none of `e2e-results.json`, `evidence-index.json`, `JRN-*/`, `untagged/`, and the files are on disk.
- [ ] CAP-NEW-untracked-e2e-output: in a shared `artifacts/<task-id>/` folder, `toolchain.json` and `toolchain.txt` stay visible to git (untracked-but-not-ignored, or tracked), and the hook's `.gitignore` never holds `*`.
- [ ] CAP-NEW-untracked-e2e-output: the `.gitignore` is written before the first evidence file, so a run that fails after filing the report copy leaves no unignored evidence.
- [ ] CAP-NEW-untracked-e2e-output: a fresh install and an upgrade re-run of `install.sh` both write `test-results/` and `playwright-report/` in the managed block, and this repo's block equals `GI_ENTRIES`.
- [ ] CAP-NEW-untracked-e2e-output: `commit-workflow-data.sh` on a spec holding filed evidence commits the toolchain record and none of the hook's files.
- [ ] CAP-NEW-untracked-e2e-output: the e2e-browser example profile, verification-setup 1.4, implementation-finish 3.10, the 5.4 report template and the retrospective evidence source say the evidence is kept out of git on disk, and none tells the reader to copy the browser report by hand into a tracked path or to link journey evidence.

## Journeys

| Id | Journey | Proves | Steps | Expected outcome | Check |
| --- | --- | --- | --- | --- | --- |
| JRN-001 | Direct run filed and ignored | CAP-NEW-untracked-e2e-output | 1. Fixture project with an in-flight spec. 2. Write a report with journey attachments. 3. PostToolUse payload for `npx playwright test`. 4. `git status --porcelain`. | Evidence on disk under `artifacts/e2e-*/`; none of it in `git status`. | `hooks/evidence-capture`: "JRN-001 direct run: git status lists none of the filed evidence" |
| JRN-002 | Toolchain run keeps its records | CAP-NEW-untracked-e2e-output | 1. Seed `artifacts/<task-id>/toolchain.txt` and `toolchain.json`. 2. Hook payload for `run-toolchain.sh --task-id <id> --e2e`. 3. `git status --porcelain`, `git check-ignore`. | Toolchain files listed by git; evidence ignored; `.gitignore` has no `*` line. | `hooks/evidence-capture`: "JRN-002 toolchain run: the evidence beside them is ignored" |
| JRN-003 | Ignore file comes first | CAP-NEW-untracked-e2e-output | 1. Run the hook with an attachment path that fails to copy. 2. `git status --porcelain`. | Partial evidence present and ignored. | `hooks/evidence-capture`: "JRN-003 a run stopped partway leaves only ignored evidence" |
| JRN-004 | Workflow-data commit skips evidence | CAP-NEW-untracked-e2e-output | 1. Spec with filed evidence and a toolchain record on its spec branch. 2. `commit-workflow-data.sh`. 3. `git show --name-only HEAD`. | Commit holds the toolchain record, no evidence file. | `scripts/commit-workflow-data`: "JRN-004 the commit holds no evidence file" |
| JRN-005 | Install writes the run-output lines | CAP-NEW-untracked-e2e-output | 1. Fresh install into a fixture. 2. Upgrade install into a fixture with an older block. 3. Compare this repo's block with `GI_ENTRIES`. | Both lines in both blocks; this repo's block matches. | `scripts/install-payload`: the JRN-005 block checks |
| JRN-006 | Docs describe ignored evidence | CAP-NEW-untracked-e2e-output | 1. Search the named docs for the out-of-git wording and for a hand copy into `phase-1-known-bad/` or a journey evidence link. | Wording present; no hand copy or link instruction. | `lint/browser-suite-evidence-docs` |

## Fixtures and oracles

| Fixture or oracle | What it provides | Source | Used by |
| --- | --- | --- | --- |
| Hook payloads, report writer and fixture repo | A git project with an in-flight spec and a Playwright-shaped report | `tests/hooks/evidence-capture.sh` (`write_report`, `hook`, `art`) | JRN-001 to JRN-003 |
| `git status --porcelain` and `git check-ignore -v` | Oracle for ignore state | git | JRN-001 to JRN-004 |
| Fixture spec branch | A spec checkout to commit from | `tests/scripts/commit-workflow-data.sh` setup | JRN-004 |
| Install fixtures | Fresh and upgrade targets | `tests/scripts/install-payload.sh` | JRN-005 |
| Document search | Required and forbidden strings per file | a doc lint under `tests/lint/` | JRN-006 |

## Targets

Run every command in bash from the project root on a clean checkout of the feature's HEAD.

| Target | Kind | Threshold | How measured (exact command) | Source of the threshold |
| --- | --- | --- | --- | --- |
| Hook time added by the ignore file | performance | not measured | Cannot be measured as a number: the change adds one small file write per filed run, inside the hook's 60 s timeout. JRN-001 proves the behaviour. | `.agents/hooks/claude-settings.template.json` (timeout 60) |
| Hook errors | error | exit 0 for every input | Not measurable as a number: asserted per case by `tests/hooks/evidence-capture.sh` | `.agents/hooks/evidence-capture.sh` header (exit 0 always); spec.md Constraints |
| Script lint clean | error | exit 0; 0 shellcheck findings | the `script-lint` command below | `.workflow/profiles/shell-scripts.md` § Toolchain |
| Harness lint clean | error | exit 0; 0 shellcheck findings | the `harness-lint` command below | `.workflow/profiles/test-harness.md` § Toolchain |
| Agent-docs lint clean | error | exit 0; each suite reports 0 failed | `tests/run-all.sh --suite lint/frontmatter && tests/run-all.sh --suite lint/step-list && tests/run-all.sh --suite lint/symlinks && tests/run-all.sh --suite lint/upstream-lineage` | `.workflow/profiles/agent-docs.md` § Toolchain |
| Line coverage of changed shell code | coverage | not measured | Cannot be measured: no bash line-coverage tool is installed ([.workflow/deferred/bash-line-coverage.md](../../deferred/bash-line-coverage.md)); JRN-001 to JRN-005 cover each changed path | `.workflow/rules.md` § Required versions (no coverage tool listed) |

Commands referenced above; each runs from the project root:

```bash
# script-lint
git ls-files -z -co --exclude-standard -- '.agents/hooks/*.sh' '.agents/lib/*.sh' '.agents/skills/*/scripts/*.sh' install.sh 'scripts/*.sh' | xargs -0 shellcheck -x -P SCRIPTDIR && git ls-files -z -co --exclude-standard -- '.agents/hooks/*.sh' '.agents/lib/*.sh' '.agents/skills/*/scripts/*.sh' install.sh 'scripts/*.sh' | xargs -0 .agents/skills/feature-workflow/scripts/check-comments.sh
# harness-lint
git ls-files -z -co --exclude-standard -- 'tests/*.sh' | xargs -0 shellcheck -x -P SCRIPTDIR && git ls-files -z -co --exclude-standard -- 'tests/*.sh' | xargs -0 .agents/skills/feature-workflow/scripts/check-comments.sh
```

## Suites

| Suite | Profile key | Command (copied from the profile) | CI check | Known-bad-build evidence (1.4) |
| --- | --- | --- | --- | --- |
| Harness | `test` in `.workflow/profiles/test-harness.md` | `tests/run-all.sh` | none (no CI; the run by hand is the whole gate) | [artifacts/phase-1-known-bad/record.md](artifacts/phase-1-known-bad/record.md), full log [harness.txt](artifacts/phase-1-known-bad/harness.txt): 20 failures, all new checks, all assertions |
| Browser | `e2e` | not applicable: this repo has no browser suite ([.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md)); every journey is a harness check | none | not applicable |
