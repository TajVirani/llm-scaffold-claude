# T02: Breakdown shown, not quizzed

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** Task breakdown 2.1-2.3 presents the breakdown (slices, edges, seams, predicted files, waves) with its reasons as a Breakdown entry shown in the next update, instead of a quiz; only an over-budget split and a hitl task are asked. The agent decides parallel_with from predicted-file overlap and shows it. 2.5 states that test-to-task assignment, test file placement and shared test files are the agent's call. Verification setup 1.2 still drafts the breakdown while the build runs but asks no quiz. `tests/lint/size-budget-docs.sh` pins the old "Breakdown quiz" and "2.1 quiz" wording (lines 32-53): update those checks to the new wording, keeping what each proves.

**Seam:** modules/task-breakdown.md 2.1-2.5 and modules/verification-setup.md 1.2, driven by tests/lint/breakdown-shown-docs.sh.

**Acceptance criteria:**

- [ ] JRN-003 and JRN-005: `tests/lint/breakdown-shown-docs.sh` passes.
- [ ] An over-budget split and a hitl task are still asked (spec.md constraint); 2.3 keeps "Do not ask: 2.1 picked the seams" and "only for a seam Phase 1 changed" (pinned by stakeholder-asks-docs).
- [ ] `tests/lint/size-budget-docs.sh` and `tests/lint/stakeholder-asks-docs.sh` pass.
- [ ] The new-feature start load point stays within 45,000 bytes and the implementation resume within 55,000 (`tests/run-all.sh --suite lint/workflow-load-size`, JRN-007); agent-docs lints clean, and every other lint that names these files still passes.

**Predicted files:** `.agents/skills/feature-workflow/modules/task-breakdown.md`, `.agents/skills/feature-workflow/modules/verification-setup.md`, `tests/lint/size-budget-docs.sh`

**Phase 1 tests:** `tests/lint/breakdown-shown-docs.sh` (red at 1.4).

**Size:** S (3 files, about 90 changed lines).

**Mode:** afk.

**Notes:** Design-log Assumed: test ownership rule, parallel_with approval.
