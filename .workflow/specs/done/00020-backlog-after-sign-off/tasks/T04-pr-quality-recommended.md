# T04: pr-quality report file and a recommended disposition per finding

Index: [../tasks.md](../tasks.md) · Blocked by: T2 (Sign-off and discovered-work docs for late backlog lines) · Parallel with: None

**What to build:** The `pr-quality` skill takes `--out <path>` and writes its consolidated report there (returning it as today when no path is given), and every finding in the report carries one line `Recommended: fix | keep for later | drop (<reason>)`. The skill names nothing in feature-workflow: `standalone-skills` may depend on no module.

**Seam:** `.agents/skills/pr-quality/SKILL.md` text read by `tests/lint/pr-quality-docs.sh` ("00020 JRN-006" check for SKILL.md).

**Acceptance criteria:**

- [ ] `SKILL.md` documents `--out <path>` and the `Recommended: fix | keep for later | drop` line in the consolidated report's finding format.
- [ ] `SKILL.md` contains no `.agents/skills/feature-workflow` path.
- [ ] `tests/run-all.sh --suite lint/pr-quality-docs` passes (T2's 5.4 checks in the same suite are already green after T2).

**Predicted files:** `.agents/skills/pr-quality/SKILL.md`

**Phase 1 tests:** `tests/lint/pr-quality-docs.sh`

**Size:** S (1 file, about 15 changed lines).

**Mode:** afk.

**Notes:** Follow `.workflow/profiles/agent-docs.md`. Runs after T2 because `tests/lint/pr-quality-docs.sh` holds both tasks' checks.
