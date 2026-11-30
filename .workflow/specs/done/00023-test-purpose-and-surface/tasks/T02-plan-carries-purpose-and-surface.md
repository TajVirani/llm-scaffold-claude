# T02: Plan carries purpose and surface

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The verification-plan template's Journeys table gains Purpose (`changed`, `preserved`, `fault`) and Surface (`harness`, `cli`, `api`, `browser`, `existing`) columns; a fault row names the perturbed dependency and the expected outcome. Discovery 0.5.2 tells the author to pick the cheapest surface that crosses the boundary the journey is about, and to link an existing check (Surface `existing`, its name in Check) instead of writing a new test. Task-breakdown 2.5 and the task template carry each journey's purpose and surface into the acceptance criteria.

**Seam:** the verification-plan template, discovery-impact 0.5.2 and task-breakdown 2.5 text, driven by tests/lint/test-purpose-plan-docs.sh.

**Acceptance criteria:**

- [ ] JRN-001: `tests/lint/test-purpose-plan-docs.sh` passes.
- [ ] No journey is dropped: the existing-check link is the rule for a journey another check already proves.
- [ ] The new-feature start load point stays within 45,000 bytes (`tests/run-all.sh --suite lint/workflow-load-size`); agent-docs lints clean.

**Predicted files:** `.agents/skills/feature-workflow/assets/verification-plan.md`, `.agents/skills/feature-workflow/modules/discovery-impact.md`, `.agents/skills/feature-workflow/modules/task-breakdown.md`, `.agents/skills/feature-workflow/assets/task.md`

**Phase 1 tests:** `tests/lint/test-purpose-plan-docs.sh` (red at 1.4).

**Size:** S (4 files, about 60 changed lines).

**Mode:** afk.

**Notes:** Surface rule: design-log Assumed: surface choice.
