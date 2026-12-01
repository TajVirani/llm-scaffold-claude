# T04: Deeper prompt rides the one question

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** Inside the workflow, when discovery produced one unambiguous goal, the deeper prompt's agreement rides in the single question the questioning loop asks (the merged deeper-prompt and settled-design question), not in a separate agreement step.

**Seam:** .agents/skills/deeper-prompt/SKILL.md, driven by tests/lint/deeper-prompt-goal-docs.sh.

**Acceptance criteria:**

- [ ] JRN-004 (skill part): `tests/lint/deeper-prompt-goal-docs.sh` passes.
- [ ] Standalone use of the skill is unchanged.
- [ ] The new-feature start load point stays within 45,000 bytes and the implementation resume within 55,000 (`tests/run-all.sh --suite lint/workflow-load-size`, JRN-007); agent-docs lints clean, and every other lint that names these files still passes.

**Predicted files:** `.agents/skills/deeper-prompt/SKILL.md`

**Phase 1 tests:** `tests/lint/deeper-prompt-goal-docs.sh` (red at 1.4).

**Size:** S (1 files, about 20 changed lines).

**Mode:** afk.

**Notes:** Module deeper-prompt; matches T3's merge condition.
