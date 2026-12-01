# T04: 1.1 preflight step, Targets columns and 3.16 check

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The workflow runs the preflight. In `modules/verification-setup.md` 1.1, after the Targets table is filled, the main session launches review-targets with `mode: preflight`, checks the result with `check-review-findings.sh`, fixes each failing command and runs the preflight again, and gives a row that still cannot run its reason in place of the command, all before 1.2; it copies each baseline value into the Baseline column. The Targets table in `assets/verification-plan.md` gains Baseline and Depends on columns. Task breakdown 2.5 writes "run the preflight for target <row>" into the acceptance criteria of the task that supplies a row's Depends on. `modules/implementation-waves.md` 3.16, after the wave's merges, launches the preflight again for every row whose Depends on now exists.

**Seam:** A doc lint over the step files and the template.

**Acceptance criteria:**

- [ ] 1.1's done-when names the preflight result file, and a preflight never blocks the spec (spec.md constraint).
- [ ] The 1.1 threshold line still says "assume and log" (`tests/lint/stakeholder-asks-docs.sh` keeps passing).
- [ ] The implementation-resume load stays at most 55,000 bytes: the 3.16 addition is offset in `modules/implementation-waves.md` itself, by trimming or moving text to the step that uses it (ADR-0004). `tests/run-all.sh --suite lint/workflow-load-size` passes.
- [ ] JRN-001 (changed, harness): verification-setup 1.1 has the preflight launch, the fix loop and the reason rule before 1.2.
- [ ] JRN-005 (changed, harness): the Targets template has Baseline and Depends on columns; 3.16 runs the first check of a dependent target.

**Predicted files:** `.agents/skills/feature-workflow/modules/verification-setup.md`, `.agents/skills/feature-workflow/assets/verification-plan.md`, `.agents/skills/feature-workflow/modules/implementation-waves.md`, `.agents/skills/feature-workflow/modules/task-breakdown.md`

**Phase 1 tests:** `tests/lint/target-preflight-docs.sh`

**Size:** S (4 files, about 100 changed lines).

**Mode:** afk.

**Notes:** The implementation resume had 67 bytes of headroom at the baseline (54,933 of 55,000), so every byte added to implementation-waves.md must be removed from it. The strings the Phase 1 suite looks for are listed in `artifacts/phase-1-test-harness/implementation-r1.yaml`. Do not add a glossary term: a "Target preflight" entry is proposed for 5.3.
