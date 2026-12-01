# T01: Assumptions shown and standing

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** Rewrite § Asking the stakeholder in conventions.md: an answer blocks only when it changes observable behaviour, acceptance criteria, scope or publication, or gates a hard-to-reverse action; every other choice is assumed, logged as an Assumed entry with its reason, and shown with that reason in the next update to the stakeholder, where it stands unless they object. No "Keep these assumptions?" question remains. In assets/design-log.md the Assumed shape gains a `Shown:` line (where and when it was shown), and the Breakdown and Sign-off shapes lose their `Offered for veto` lines.

**Seam:** references/conventions.md and assets/design-log.md, driven by tests/lint/assumptions-rule-docs.sh.

**Acceptance criteria:**

- [ ] JRN-001 and JRN-002: `tests/lint/assumptions-rule-docs.sh` passes.
- [ ] Every assumption stays logged in design-log.md with its reason (spec.md constraint).
- [ ] The new-feature start load point stays within 45,000 bytes and the implementation resume within 55,000 (`tests/run-all.sh --suite lint/workflow-load-size`, JRN-007); agent-docs lints clean, and every other lint that names these files still passes.

**Predicted files:** `.agents/skills/feature-workflow/references/conventions.md`, `.agents/skills/feature-workflow/assets/design-log.md`

**Phase 1 tests:** `tests/lint/assumptions-rule-docs.sh` (red at 1.4).

**Size:** S (2 files, about 60 changed lines).

**Mode:** afk.

**Notes:** Design-log Assumed: blocking test wording.
