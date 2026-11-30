# T04: Example e2e profile says where the ignore lines come from

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The e2e-browser example profile's run-output line becomes true. `test-results/` and `playwright-report/` are ignored by the block `install.sh` writes. The evidence the hook files under the spec's `artifacts/` keeps itself out of git through its own `.gitignore`, and stays on disk in the spec checkout.

**Seam:** the doc lint `tests/lint/e2e-evidence-docs.sh`, the profile's run-output passage.

**Acceptance criteria:**

- [ ] The run-output line has a sentence saying the evidence stays out of git (JRN-006, profile passage).
- [ ] It names `install.sh` as the source of the two run-output ignore lines, and the line no longer claims "gitignored" without a source.
- [ ] The agent-docs lint suites pass.

**Predicted files:** `.agents/skills/project-setup/assets/profiles/examples/e2e-browser.md`

**Phase 1 tests:** None. The JRN-006 suite belongs to T03; run `tests/run-all.sh --suite lint/e2e-evidence-docs` and judge only the profile passage's checks.

**Size:** S (1 file, about 3 changed lines).

**Mode:** afk.

**Notes:** None.
