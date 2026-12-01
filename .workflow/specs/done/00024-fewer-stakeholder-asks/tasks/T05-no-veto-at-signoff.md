# T05: No veto at sign-off or discovered work

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** Sign-off 5.5 and the discovered-work presentation (00.22) and batched question (00.25) ask no veto question about assumptions. 5.4's report gains an Assumptions section built from every design-log Assumed entry, each with its reason, which the 5.5 summary points to; 00.25 no longer names the breakdown quiz.

**Seam:** modules/sign-off.md 5.4-5.5, modules/discovered-work.md 00.22-00.25 and assets/report.md, driven by tests/lint/signoff-assumptions-docs.sh.

**Acceptance criteria:**

- [ ] JRN-006: `tests/lint/signoff-assumptions-docs.sh` passes.
- [ ] The new-feature start load point stays within 45,000 bytes and the implementation resume within 55,000 (`tests/run-all.sh --suite lint/workflow-load-size`, JRN-007); agent-docs lints clean, and every other lint that names these files still passes.

**Predicted files:** `.agents/skills/feature-workflow/modules/sign-off.md`, `.agents/skills/feature-workflow/modules/discovered-work.md`, `.agents/skills/feature-workflow/assets/report.md`

**Phase 1 tests:** `tests/lint/signoff-assumptions-docs.sh` (red at 1.4).

**Size:** S (3 files, about 60 changed lines).

**Mode:** afk.

**Notes:** Design-log Assumed: one store for assumptions at sign-off.
