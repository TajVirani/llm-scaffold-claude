# T03: One goal, one question

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** In the questioning loop, when the first round's frontier holds no decision question (every answer assumable), the deeper prompt and the settled-design summary are asked as one question; the round's assumptions are shown with reasons rather than offered for veto.

**Seam:** modules/questioning-loop.md Entry and 0.3.19, driven by tests/lint/one-goal-docs.sh.

**Acceptance criteria:**

- [ ] JRN-004 (loop part): `tests/lint/one-goal-docs.sh` passes.
- [ ] The new-feature start load point stays within 45,000 bytes and the implementation resume within 55,000 (`tests/run-all.sh --suite lint/workflow-load-size`, JRN-007); agent-docs lints clean, and every other lint that names these files still passes.

**Predicted files:** `.agents/skills/feature-workflow/modules/questioning-loop.md`

**Phase 1 tests:** `tests/lint/one-goal-docs.sh` (red at 1.4).

**Size:** S (1 files, about 40 changed lines).

**Mode:** afk.

**Notes:** Design-log Assumed: one-goal merge.
