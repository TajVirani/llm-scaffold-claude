# T05: JUnit report folder

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** `tests/run-all.sh --junit <file>` creates the report's parent folder when it does not exist, then writes the report as before; a folder it cannot create is the same exit 2 as an unwritable report. This repo's profiles (applied at 5.3) write `test-results/harness.xml`, a folder that does not exist in a fresh checkout or worktree.

**Seam:** the `tests/run-all.sh` CLI and the JUnit file it writes, driven by `tests/scripts/run-all-selection.sh`.

**Acceptance criteria:**

- [ ] JRN-007 step 2: `--junit <tmp>/missing-dir/f.xml` creates `missing-dir` and writes a report that parses with yq, with the same testcases as step 1 (a new case titled JRN-007 in `tests/scripts/run-all-selection.sh`, written test-first).
- [ ] A parent path that cannot be created (for example under a regular file) still exits 2 with the existing "cannot write the JUnit report" message.
- [ ] Every existing JRN-007 case still passes; bash 3.2; test-harness lint clean.

**Predicted files:** `tests/run-all.sh`, `tests/scripts/run-all-selection.sh`

**Phase 1 tests:** None.

**Size:** S (2 files, about 20 changed lines).

**Mode:** afk.

**Notes:** Change request D7 after sign-off 5.3.
