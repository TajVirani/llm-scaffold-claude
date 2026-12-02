# T05: Depends on with the row, Baseline in the report, 3.16 header and 2.5 wording

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The main session can no longer lose a dependent target's command. At 1.1 each Targets row is written with its Depends on (what the feature supplies that the command needs: a command, script, file or service; or `none`) before the preflight runs; a `depends` result keeps the command; only Baseline comes from the preflight; after the 1.2 merge, the preflight reruns for rows the harness now supplies. A Baseline read at 3.16 is labelled `(3.16)`. Sign-off 5.4 copies each row's Baseline (and its Command) into a Baseline column of report.md "Targets vs measured". The 3.16 relaunch names the `mode: preflight` header (or links the 1.1 launch block), and the 2.5 criterion tells the implementer to run the row's command against what the task builds, not to run the preflight. Decisions D4 and D5 and the Assumed entries after "Questioning round 2" in `design-log.md`.

**Seam:** A doc lint over the step files and templates (`tests/lint/preflight-depends-docs.sh`).

**Acceptance criteria:**

- [ ] JRN-006 (changed, harness), feature-workflow part: 1.1 step 2 asks for Depends on (or `none`); the `depends` bullet keeps the command; 1.2 reruns the preflight for rows its harness supplies; the template comment says only Baseline comes from the preflight and its `Targets:` rule line names both columns; 1.1 and the template list "command, script, file or service".
- [ ] JRN-007 (changed, harness): 5.4 copies Baseline and Command into "Targets vs measured"; `assets/report.md` has a Baseline column there.
- [ ] JRN-008 (changed, harness), 3.16 and 2.5 parts: 3.16 names `mode: preflight` or the 1.1 launch header; 2.5 says to run the row's command and never "run the preflight".
- [ ] `tests/run-all.sh --suite lint/workflow-load-size` passes: the implementation-resume load stays at most 55,000 bytes (about 116 bytes of headroom), so any growth in `modules/implementation-waves.md` is offset in that file.
- [ ] `lint/target-preflight-docs`, `lint/stakeholder-asks-docs` and `lint/test-purpose-plan-docs` keep passing.

**Predicted files:** `.agents/skills/feature-workflow/modules/verification-setup.md`, `.agents/skills/feature-workflow/assets/verification-plan.md`, `.agents/skills/feature-workflow/modules/implementation-waves.md`, `.agents/skills/feature-workflow/modules/task-breakdown.md`, `.agents/skills/feature-workflow/modules/sign-off.md`, `.agents/skills/feature-workflow/assets/report.md`

**Phase 1 tests:** `tests/lint/preflight-depends-docs.sh`

**Size:** M (6 files, about 80 changed lines).

**Mode:** afk.

**Notes:** The exact phrases each check looks for are in the `summary` of `artifacts/phase-1-test-harness/implementation.yaml`. Leave the Phase 1 cases unchanged; add your own negative and edge cases beside them in a test file you own only if you need one.
