# Design log: Keep e2e test output out of git

Spec: [spec.md](spec.md)

## 2026-11-17 Assumed: terms for the two kinds of e2e output

- Step: 0.2.2
- Question: what to call (a) the files evidence-capture files under `artifacts/` and (b) the raw Playwright folders `test-results/` and `playwright-report/`. Options: "browser evidence" or "browser-suite evidence" for (a); "e2e run output" or "browser-suite run output" for (b).
- Answer taken: **Browser-suite evidence** and **Browser-suite run output**, written to `.workflow/GLOSSARY.md` at 0.2.3.
- Why safe to assume: the glossary held no competing entry; "browser-suite evidence" is already the wording in `evidence-capture.sh:2`, `:172` and `claude-settings.template.md:15`, and "Run output" heads the e2e-browser example profile's line. A veto renames the two glossary entries; nothing else uses them yet.

## 2026-11-17 Placement: hooks

- Owning module: hooks (`.agents/hooks/evidence-capture.sh`): it writes a `.gitignore` holding `*` into each folder of browser-suite evidence it files, as the handoff folder keeps itself out of git (CAP-015). Installer (`install.sh` `GI_ENTRIES`) adds the browser-suite run output lines `test-results/` and `playwright-report/`; feature-workflow, project-setup and retrospective docs change only to match.
- Alternatives considered: installer alone: its block would have to copy the hook's folder layout as patterns, and existing projects would get it only after re-running `install.sh`.
- Conflict with an ADR or rule: none. The artifacts gate (CAP-007) diffs tracked files only, so ignored evidence never trips it; `.workflow/rules.md` § Cross-cutting policy keeps this repo's `.gitignore` block in step with `GI_ENTRIES`, so the two new lines go in both.
- Offered for veto: Assumed: terms for the two kinds of e2e output; vetoed: none
- Answer: "Hook, plus 2 install lines (Recommended)"
- Decision: **D1** hooks owns the change; installer adds the two run-output lines. No ADR: the choice is cheap to reverse (a written `.gitignore` file and two block lines), so it fails the three-part test.

## 2026-11-17 Deeper prompt

**What this changes:** After a browser-suite run in a target project, nothing it produced reaches git: the evidence-capture hook marks each evidence folder it files as ignored, and `install.sh` ignores the runner's own output folders. The files stay on disk in the spec checkout for the steps that read them.

**Why:** Traces, videos and screenshots from every run were being committed with the workflow data, cluttering history and diffs.

**Ask:** Keep the history of a target project limited to code and tests: no browser-suite output of any kind is committed, while each spec still has its evidence on disk while it is being built, reviewed and signed off.

**Goals:**
- After a browser-suite run and a workflow-data commit, `git status` and the commit hold no screenshot, trace, video, log, JSON report or evidence index.
- `test-results/` and `playwright-report/` are ignored in a freshly installed project and in one upgraded by re-running `install.sh`.
- 3.11, 4.2 review-end-state and the 5.4 report still find the evidence on disk in the spec checkout.
- The example profile, step files and retrospective no longer claim evidence is committed or linked after the merge.

**Downstream:** asked in the first questioning ask

**Tools and technologies:** asked in the first questioning ask

**Gotchas:** asked in the first questioning ask

**Not asked for:** removing evidence already committed in a project's history; changing what the hook captures; ignoring the toolchain records (`toolchain.json`, `toolchain.txt`) or result files.

**Original request:** "We have a small issue. Currently the e2e tests results are saved up to the repo. I don't think the results need to be saved, just the actual tests themselves. I think this is cluttering things up."

Revisions: first restatement.

Agreement: pending, asked in the first questioning ask

## 2026-11-17 Assumed: Phase 1 known-bad e2e results

- Step: 0.3.8
- Question: the 1.4 known-bad run copies the browser suite's JSON report into `artifacts/phase-1-known-bad/` by hand (`verification-setup.md:131-164`); keep it out of git too, or keep committing it?
- Answer taken: keep it out of git: 1.4 writes it as ignored, the harness record (`harness.json`) stays committed.
- Why safe to assume: the stakeholder chose "All e2e output" before the spec opened; 2.x reads the file on disk in the spec checkout, which it still is. A veto keeps it committed.

## 2026-11-17 Assumed: run-output lines in the install block

- Step: 0.3.8
- Question: which run-output folders does `install.sh` ignore: only the two the example profile names (`test-results/`, `playwright-report/`), or also Playwright's `blob-report/` and `playwright/.cache/`?
- Answer taken: only `test-results/` and `playwright-report/`, the folders the example profile and the `e2e_report` default use.
- Why safe to assume: they cover the shipped layout; a project with another layout already owns its own `.gitignore` lines. A veto adds lines to `GI_ENTRIES`.

## 2026-11-17 Assumed: sign-off report and retrospective after the merge

- Step: 0.3.8
- Question: the 5.4 report and the retrospective link to evidence folders that will no longer be in git. Link them anyway, or show each journey's outcome as text with the local path?
- Answer taken: each journey row shows its outcome (from the evidence index) and the local path as text, saying the evidence is kept in the spec checkout only; no link.
- Why safe to assume: the stakeholder accepted that the links go after the merge; text keeps the outcome readable in the PR. A veto keeps the links.

## 2026-11-30 Questioning round 1

- Offered for veto: Assumed: Phase 1 known-bad e2e results; Assumed: run-output lines in the install block; Assumed: sign-off report and retrospective after the merge; vetoed: none

**Q1. Pass this deeper prompt on as written?**

- Why now: first ask after 0.3.22.
- Options: A: yes · B: change it
- Recommended: A
- Answer: "All recommended"
- Decision: **D2** deeper prompt agreed as written.

**Q2-Q4. Downstream, tools and technologies, gotchas?**

- Options: none · name them
- Recommended: none
- Answer: "All recommended"
- Decision: **D3** none known for all three.

**Q5. Keep committing the e2e run's toolchain records (`toolchain.json`, `toolchain.txt`) beside the evidence?**

- Why now: placement D1 put the ignore file in the folder the hook files into, which run-toolchain shares.
- Options: A: keep them committed; the hook's `.gitignore` names only its own files · B: ignore the whole folder
- Recommended: A, because the toolchain records are small text and the only committed proof the browser suite passed; the hook's own names are a closed set (codebase-map.md, Module audit, reuse row 2), and a blanket ignore would also hide `audit.json` and `audit-loop.json` (Module audit, constraint row 4).
- Answer: "All recommended"
- Decision: **D4** the hook's `.gitignore` names `e2e-results.json`, `evidence-index.json`, `JRN-*/` and `untagged/` only; toolchain and audit records stay committed. It is written right after the folder is created, before any evidence (Module audit, constraint row 1).

**Q6. Settled design: the hook makes its evidence ignore itself (D4); `install.sh` and this repo's block ignore `test-results/` and `playwright-report/`; 1.4 writes its e2e report as ignored; the 5.4 report and retrospective show journey outcomes as text with the local path; the example profile's "gitignored" claim becomes true. Right?**

- Answer: "All recommended"
- Decision: **D5** settled design confirmed.

Facts looked up instead of asked (0.3.10): None.

## 2026-11-30 Deeper prompt

Revision of the 2026-11-17 block with the first-ask answers filled in; every other line unchanged.

**Downstream:** none known

**Tools and technologies:** no preference

**Gotchas:** spec 00026-evidence-tied-to-its-run (ready-for-dev) also changes `evidence-capture.sh`: a PreToolUse start marker and a missing-report record. Whichever spec lands second adds the other's new hook output to the ignore list and rebases its hook edits.

Agreement: agreed in Questioning round 1

## 2026-11-30 Scope decision: tracked evidence cleanup

- Item: evidence committed by earlier specs stays tracked, since a `.gitignore` does not untrack files (module audit, Out of scope noticed, requirement).
- Ruling: deferred, because untracking touches each project's existing history and finished specs, a choice outside this spec's agreed scope of new runs.
- Handoff: [.workflow/deferred/tracked-evidence-cleanup.md](../../../deferred/tracked-evidence-cleanup.md) (HITL), also listed in spec.md `deferred`

## 2026-11-30 Scope decision: evidence re-run leftovers

- Item: an interrupted run's files are not cleared when a later run files into the same folder (module audit, Out of scope noticed, bug).
- Ruling: deferred, because it concerns which run's files share a folder, not whether they are committed.
- Handoff: [.workflow/deferred/evidence-rerun-leftovers.md](../../../deferred/evidence-rerun-leftovers.md) (AFK), also listed in spec.md `deferred`

## 2026-11-30 Impact classification

| Part | Classification | Note |
| --- | --- | --- |
| evidence-capture folder layout | extend | adds a `.gitignore` naming the hook's own outputs, written right after `mkdir`; see data-model.md § Evidence folder |
| `GI_ENTRIES` and this repo's `.gitignore` block | extend | two lines: `test-results/`, `playwright-report/`; see data-model.md § Install gitignore block |
| e2e-browser example profile, run output line | refactor | the "gitignored" claim names where the lines come from |
| verification-setup 1.4 known-bad browser report | refactor | the hook files it as `e2e-results.json`, ignored; no copy by hand beside `harness.json` |
| implementation-finish 3.10 manual copy (hook not wired) | extend | the hand copy also writes the evidence folder's `.gitignore` |
| sign-off 5.4 report Journeys rows, `assets/report.md` | refactor | outcome and local path as text, no link |
| retrospective evidence source | refactor | browser-suite evidence is read on disk in the spec checkout, not from git |
| commit-workflow-data.sh, check-merge-artifacts.sh, run-toolchain.sh | unchanged | `git add -A` and `git diff` skip ignored files |
| evidence-capture and install-payload suites | extend | assert ignore state and the two block lines |

## 2026-11-30 Assumed: interfaces under test (2.3 seams)

- Step: 1.2 (breakdown drafted beside the harness build)
- Question: which public interface each slice's tests drive.
- Answer taken:
  - T1 hooks: the evidence-capture hook's stdin payload against a fixture git repo, read back with `git status --porcelain` and `git check-ignore`. Catches ignore state and file order; misses real Playwright output (a fixture report stands in).
  - T2 installer: `install.sh` run against fresh and upgrade fixture targets, plus this repo's `.gitignore` compared with `GI_ENTRIES`. Catches the managed block; misses projects that keep their own run-output lines.
  - T3 feature-workflow, T4 project-setup, T5 retrospective: the doc lint over the named files. Catches the required wording and the forbidden hand copy or link; misses whether an orchestrator follows the wording.
- Why safe to assume: each is the existing highest seam its suite already drives (codebase-map.md, Seams and interfaces); a veto names another seam before any test is written at it.

## 2026-11-30 Breakdown quiz

- Asked at: 1.2, beside the harness build
- Slices: approved as shown: T1 hooks (evidence-capture writes the evidence folder `.gitignore`, header comment), T2 installer (`GI_ENTRIES` and this repo's `.gitignore`), T3 feature-workflow (1.4, 3.10 hand copy, 5.4 report template), T4 project-setup (example e2e profile), T5 retrospective (evidence source)
- Edges, parallel_with and hitl modes: approved: no edges, no overlaps, all afk, all wave 1
- Offered for veto: Assumed: interfaces under test (2.3 seams); vetoed: none
- Size: within the project defaults: 5 tasks, about 8 predicted non-test files
- Decision: **D6** five S tasks in one wave, one per module, as approved ("Approve (Recommended)").

## 2026-11-30 Assumed: the evidence folder's .gitignore ignores itself

- Step: 1.4
- Question: D4 says the hook's `.gitignore` names its four outputs; `data-model.md` adds "and itself". Should the file also list `.gitignore`, so the folder adds nothing to git?
- Answer taken: yes: it lists `.gitignore` too, so a direct run's folder shows nothing in `git status` and the workflow-data commit gains no new file. It never holds `*`, so toolchain and audit records beside it stay tracked (D4 unchanged).
- Why safe to assume: it follows the stakeholder's goal that no run output is committed, and the Phase 1 checks accept both forms; a veto drops the self line.

## 2026-11-30 Assumed: T3 tool audit judged on its own passages

- Step: 3.6
- Question: T3's scoped toolchain fails only on two `lint/e2e-evidence-docs` checks for the T4 (profile) and T5 (retrospective) passages, which those tasks fix on their own branches (both passed 3.8). Block T3, or judge its audit on its own passages?
- Answer taken: judge it on its own passages: `artifacts/T3/toolchain.txt` shows 18 passed and the two failures named; every other suite passed, `lint/workflow-load-size` included. The whole suite is proven at the 3.9 gate once T3, T4 and T5 are merged.
- Why safe to assume: the T03 task file's Notes plan for exactly this; 3.9 runs the full harness, so nothing reaches review unproven. A veto relaunches T3 after T4 and T5 merge.

## 2026-11-30 Assumed: T3 patch toolchain judged with a flaky suite

- Step: 3.8
- Question: after the R4 wording patch, T3's toolchain also failed one `scripts/spec-worktree` check ("from the main checkout: 002 listed as running in its spec worktree"), a suite T3 does not touch, while other specs' harness runs loaded the machine. Fix round, or flaky?
- Answer taken: flaky: the same suite rerun alone in T3's worktree passed 81/81, it passed in T3's first run, and the patch changed one template comment. The two `lint/e2e-evidence-docs` failures are the T4/T5 passages, as before.
- Why safe to assume: the 3.9 gate runs the full harness on the merged branch; a real failure there reopens the owning task.

- 2026-11-30 3.16: task PRs skipped for T1-T5 (`open-task-pr.sh`: "skipped: gh not installed"); each task merged locally, `pr` left null.

## 2026-11-30 Assumed: flaky hook suite at the 3.9 gate

- Step: 3.9
- Question: the first 3.9 run (`artifacts/gate-3.9-w1/`) failed three `hooks/audit-sync-resume` checks (session-start listing), a suite this spec does not touch, after 540 s while other specs' harness runs loaded the machine. Reopen a task, or rerun?
- Answer taken: rerun: the suite alone passed 70/70 in 149 s, it passed in the 1.4 baseline run, and no task changed the session-start hook. The gate is rerun whole as `gate-3.9-w1-r2`, and only a clean whole run counts.
- Why safe to assume: no decision is skipped; the clean full run is still required.

- 2026-11-30 3.9 wave 1 (last): full harness `TOTAL passed=4976 failed=0 skipped=0 xfail=0 (82 suites)` (`artifacts/gate-3.9-w1-r2/`). Budget: 5 tasks, 9 of 30 changed files. No CI. 3.10-3.11: no browser suite (Suites, Browser row: not applicable), so no e2e run; in-review at 3.11.

## 2026-11-30 Triage, review pass 1

| Id | Source lens | Finding | Location | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- | --- |
| F1 (RS-1) | review-standards | The new lint suite is named with the glossary's avoided alias "e2e evidence" | `tests/lint/e2e-evidence-docs.sh` | low | `.workflow/GLOSSARY.md:161` lists "e2e evidence" under _Avoid_ for **Browser-suite evidence** | patch: renamed to `tests/lint/browser-suite-evidence-docs.sh`, `tests/README.md` row and `verification-plan.md` JRN-006 updated; done task records keep the old selector as history |
| F2 (RS-2) | review-standards | Single-letter fixture project name `E` in the JRN-004 block | `tests/scripts/commit-workflow-data.sh:113-146` | low | readable-code R1 ("or a single letter"); `E` used 20 times | patch: renamed to `EVIDENCE_PROJ` |
| F3 (RS-3) | review-standards | Generic loop names `text` and `said` | `tests/lint/e2e-evidence-docs.sh:52-58` | low | readable-code R1 (generic name when a telling one is available) | patch: renamed to `passage_text` and `out_of_git_sentences` |
| F4 (RS-4) | review-standards | The 3.10 hand-copy fallback restates the hook's ignore list | `.agents/skills/feature-workflow/modules/implementation-finish.md:7` | low | the five names appear in the module and in the hook's `printf` | none (dismissed: the fallback is for a host without the hook, so it must name the files to be followable without reading hook source; the one planned change to the list, spec 00026, is named in spec.md Assumptions) |

Failed lenses: none
| F5 (RT gap) | review-targets | "Agent-docs lint clean" left `not_measurable` | `verification-plan.md` Targets | false | settled at 4.8: `tests/run-all.sh --suite lint/frontmatter && ... --suite lint/step-list && ... --suite lint/symlinks && ... --suite lint/upstream-lineage` exit 0: 39, 36, 41 and 13 passed, 0 failed | none (target met) |

Gaps: hook time added by the ignore file, not measurable as a number (review-targets; JRN-001 proves behaviour); hook exit 0 on every input, asserted per case, not measured (review-targets); line coverage of changed shell code, no bash coverage tool (review-targets; `.workflow/deferred/bash-line-coverage.md`); a real Playwright run in a target project, since this repo has no browser suite (review-end-state; settled by the first target-project spec that runs its browser suite after install); Codex firing evidence-capture after a live browser-suite run, only the template wiring was checked (review-end-state; settled by a live Codex run).
Outcome: clean, to sign-off
Patched directly: F1, F2, F3 (a3da77a)

## 2026-11-30 Sign-off: stakeholder approval (5.5)

- Offered for veto: Assumed: the evidence folder's .gitignore ignores itself; Assumed: T3 tool audit judged on its own passages; Assumed: T3 patch toolchain judged with a flaky suite; Assumed: flaky hook suite at the 3.9 gate; vetoed: none ("Keep them all (Recommended)")
- Approval: yes ("Approve both (Recommended)")
- PR description: approved as shown; follow-up not needed
- Proposals: all approved ("Approve all (Recommended)")
- Ruling: Backlog: no items
- Retrospective lessons: recorded as drafted ("Record as drafted (Recommended)")
- Concerns for the retrospective: none
- Follow-up: none

## 2026-11-30 Retrospective notes

- The evidence folder's `.gitignore` lists itself, so a direct run's folder adds nothing to git; spec 00026-evidence-tied-to-its-run must add its new hook outputs to the same `printf` in `evidence-capture.sh` (and to the 3.10 hand-copy list in `implementation-finish.md`). See [.workflow/decisions/retrospectives/00018-ignore-e2e-output.md](../../../decisions/retrospectives/00018-ignore-e2e-output.md).

- 2026-11-30 5.8: merged main (spec 00022 and others) into the spec branch before publishing; conflicts in `capabilities.md` (CAP-018 kept before CAP-019), `pitfalls.md` (L3 already present as the 00022 load-flaky entry), `tests/README.md` (rows combined) and `tests/hooks/evidence-capture.sh` (main's `exclude_from_git` setup step kept). Full harness on the merged tree: `TOTAL passed=5003 failed=1 (86 suites)`, the one failure `scripts/initiative-conversion` passed 28/0 rerun alone (load-flaky).
