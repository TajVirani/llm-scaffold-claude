# T03: Workflow steps treat browser-suite evidence as kept out of git

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The feature-workflow step files and the report template describe browser-suite evidence as kept on disk in the spec checkout and out of git.
- **1.4 known-bad run** (`modules/verification-setup.md`): the evidence hook files the browser run's report as `e2e-results.json`, ignored, in `artifacts/phase-1-known-bad/`. Drop the instruction to copy the report beside `harness.json` by hand. `harness.json` and the run record stay committed.
- **3.10 hand copy where the hook is not wired** (`modules/implementation-finish.md`): the hand copy also writes the evidence folder's `.gitignore`, naming the same files the hook names.
- **5.4 report** (`modules/sign-off.md` Journeys line, `assets/report.md` `## Journeys`): each journey row shows its outcome (from the evidence index) and the local evidence path as text. It says the evidence is kept in the spec checkout only, with no markdown link.

**Seam:** the doc lint `tests/lint/e2e-evidence-docs.sh` over the named passages.

**Acceptance criteria:**

- [ ] The 1.4, 3.10-3.11 and report `## Journeys` passages each have a sentence saying the evidence stays out of git (JRN-006).
- [ ] No instruction to copy the browser report by hand beside `harness.json`, and no link to a journey evidence folder (JRN-006).
- [ ] The agent-docs lint suites pass, including `lint/workflow-load-size`. The implementation resume load is a few bytes under its limit (backlog 00015 B1), so keep `implementation-finish.md` net-neutral in size or smaller.

**Predicted files:** `.agents/skills/feature-workflow/modules/verification-setup.md`, `.agents/skills/feature-workflow/modules/implementation-finish.md`, `.agents/skills/feature-workflow/modules/sign-off.md`, `.agents/skills/feature-workflow/assets/report.md`

**Phase 1 tests:** `tests/lint/e2e-evidence-docs.sh`

**Size:** S (4 files, about 30 changed lines).

**Mode:** afk.

**Notes:** `lint/e2e-evidence-docs` also checks T04's and T05's passages, which those tasks fix. Judge this task by the checks on its own four passages. The whole suite goes green at the 3.9 gate once all three tasks are merged.
