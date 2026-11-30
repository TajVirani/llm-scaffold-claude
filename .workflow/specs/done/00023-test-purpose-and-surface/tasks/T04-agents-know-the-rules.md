# T04: Agents know the rules

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The implementation agent writes `purpose` (`changed`, `preserved` or `fault`) on every `tests_added` entry, from the journey or acceptance criterion the test proves, and never weakens a preserved test so that it fails on the old code. The review-end-state lens judges each new test by its declared purpose and surface and reports a test held to the wrong rule.

**Seam:** the implementation and review-end-state agent definitions, driven by tests/lint/test-purpose-agents-docs.sh.

**Acceptance criteria:**

- [ ] JRN-006: `tests/lint/test-purpose-agents-docs.sh` passes.
- [ ] The agent definitions keep their frontmatter valid (`tests/run-all.sh --suite lint/frontmatter`); agent-docs lints clean.

**Predicted files:** `.agents/agents/implementation.md`, `.agents/agents/review-end-state.md`

**Phase 1 tests:** `tests/lint/test-purpose-agents-docs.sh` (red at 1.4).

**Size:** S (2 files, about 30 changed lines).

**Mode:** afk.

**Notes:** Module agents; the result-file field T1 checks.
