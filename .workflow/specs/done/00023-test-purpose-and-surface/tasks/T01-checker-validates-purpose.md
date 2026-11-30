# T01: Checker validates purpose

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** `check-task-result.sh` requires `purpose` on every `tests_added` entry of an implementation result, with a value of `changed`, `preserved` or `fault`, and names the entry when it is missing or unknown. It finds the spec's plan as `verification-plan.md` two folders above the result file (`<spec>/artifacts/<task_id>/implementation.yaml`); when that plan's Journeys header has no `Purpose` cell, or there is no plan, a missing purpose is accepted (data-model M1).

**Seam:** check-task-result.sh CLI on implementation.yaml result files.

**Acceptance criteria:**

- [ ] JRN-005: the four cases in `tests/scripts/check-task-result.sh` pass: every entry with a purpose passes; a missing purpose under a plan with a Purpose column exits 1 naming the entry; an unknown purpose (`compat`) exits 1 naming the entry; a missing purpose under an older plan passes.
- [ ] Every existing check-task-result case still passes; mini-review result files and other result kinds are unaffected.
- [ ] bash 3.2; shell-scripts lint clean.

**Predicted files:** `.agents/skills/feature-workflow/scripts/check-task-result.sh`

**Phase 1 tests:** `tests/scripts/check-task-result.sh` (red at 1.4).

**Size:** S (1 files, about 60 changed lines).

**Mode:** afk.

**Notes:** Purpose values and placement: design-log Assumed: purpose values, Assumed: where purpose and surface are declared.
