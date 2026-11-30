# T03: Purpose rules in the build steps

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** Verification setup 1.4 judges each new test by its purpose: a changed test must fail on the old code (else its task is reopened), a preserved test must pass on the old code and is never weakened to fail, and a fault test is not judged at 1.4. The blanket rule that every journey fails under `E2E_INJECT_FAULT`/500 goes, and the 1.4 record paths become absolute spec-checkout paths. 1.3 runs only when a journey's Surface is `browser`, and the tests-in-tasks rule stops assuming a browser suite for every journey. Implementation-finish 3.10-3.11 runs each fault journey twice on the green build: a control run that must pass, then a run with the named dependency perturbed that must show the declared outcome. Implementation-waves 3.13 reads the journeys' surfaces to decide whether a browser suite gap exists. `assets/spec.md`'s blocked wording describes the per-purpose rule.

**Seam:** verification-setup 1.3-1.4, implementation-finish 3.10-3.11 and implementation-waves 3.13 text, driven by tests/lint/test-purpose-rules-docs.sh.

**Acceptance criteria:**

- [ ] JRN-002, JRN-003 and JRN-004: `tests/lint/test-purpose-rules-docs.sh` passes.
- [ ] A changed-behaviour test still reopens its task when it passes on the old code (spec.md constraint).
- [ ] The implementation-resume load point stays within 55,000 bytes: it is at 54,985 before this task, so the implementation-waves 3.13 edit must not add bytes (trim in the same paragraph); new-feature start within 45,000. `tests/run-all.sh --suite lint/workflow-load-size` passes; agent-docs lints clean, and every other lint that pins these step files still passes.

**Predicted files:** `.agents/skills/feature-workflow/modules/verification-setup.md`, `.agents/skills/feature-workflow/modules/implementation-finish.md`, `.agents/skills/feature-workflow/modules/implementation-waves.md`, `.agents/skills/feature-workflow/assets/spec.md`

**Phase 1 tests:** `tests/lint/test-purpose-rules-docs.sh` (red at 1.4).

**Size:** M (4 files, about 160 changed lines).

**Mode:** afk.

**Notes:** D2 (fault tests at 3.11 from a green control); design-log Assumed: relative 1.4 record paths and the blocked wording.
