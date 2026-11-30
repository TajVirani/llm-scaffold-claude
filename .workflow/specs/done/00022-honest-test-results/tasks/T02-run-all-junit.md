# T02: run-all --junit

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** `tests/run-all.sh --junit <file>` writes a JUnit XML report of the run: one testcase per suite run, named by the suite's repo-relative path (the form tasks.md selectors use), with a failure element for each failing suite (a suite with no RESULT line counts as failing). The run's exit code and console output stay as they are. The usage header documents the option.

**Seam:** the `tests/run-all.sh` CLI and the JUnit file it writes, driven by `tests/scripts/run-all-selection.sh` with fixture suites.

**Acceptance criteria:**

- [ ] Every JRN-007 case in `tests/scripts/run-all-selection.sh` passes.
- [ ] Without `--junit`, output and exit code are unchanged.
- [ ] The file parses with mikefarah yq; bash 3.2; test-harness lint clean.

**Predicted files:** `tests/run-all.sh`

**Phase 1 tests:** `tests/scripts/run-all-selection.sh`

**Size:** S (1 file, about 60 changed lines).

**Mode:** afk.

**Notes:** None.
