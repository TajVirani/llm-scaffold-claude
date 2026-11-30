# T01: Evidence folder ignores the hook's own files

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** When the evidence-capture hook files a browser-suite run, the folder it files into keeps the hook's own outputs out of git. Right after the hook creates (or reuses) the destination folder, and before it writes any evidence, it writes a `.gitignore` there. That file names `e2e-results.json`, `evidence-index.json`, `JRN-*/`, `untagged/` and `.gitignore` itself, and never `*`. So `toolchain.json`, `toolchain.txt`, `audit.json` and result files in the same folder stay visible to git. A re-run into the same folder rewrites the file. The header comment documents the new file in the folder layout, and the comment lint rules apply (no journey or task ids, no `.workflow/` paths in body comments).

**Seam:** the hook's stdin payload (PostToolUse or PostToolUseFailure for a browser-suite command) against the fixture git repo in `tests/hooks/evidence-capture.sh`, read back with `git status --porcelain` and `git check-ignore`. `tests/scripts/commit-workflow-data.sh` runs the real hook to build its fixture.

**Acceptance criteria:**

- [ ] A direct `npx playwright test` run's evidence is on disk under `artifacts/e2e-*/`, and `git status --porcelain` lists none of it (JRN-001).
- [ ] In a run-toolchain `--task-id ... --e2e` folder, `toolchain.txt` and `toolchain.json` still show in git, the evidence is ignored, and the folder's `.gitignore` has no `*` line (JRN-002).
- [ ] A run that stops partway leaves only ignored files (JRN-003): the `.gitignore` is written before the first evidence file.
- [ ] `commit-workflow-data.sh` on a spec with filed evidence commits the toolchain record and no evidence file (JRN-004).
- [ ] The hook still exits 0 for every input, and its existing checks still pass.

**Predicted files:** `.agents/hooks/evidence-capture.sh`

**Phase 1 tests:** `tests/hooks/evidence-capture.sh`, `tests/scripts/commit-workflow-data.sh`

**Size:** S (1 file, about 25 changed lines).

**Mode:** afk.

**Notes:** Spec 00026-evidence-tied-to-its-run also edits this hook: it adds a start marker and a missing-report record. If 00026 has merged first, add its new hook output to the ignore list. Leftovers of an interrupted run are out of scope (`.workflow/deferred/evidence-rerun-leftovers.md`). The `.gitignore` self line is the 2026-11-30 Assumed entry in design-log.md.
