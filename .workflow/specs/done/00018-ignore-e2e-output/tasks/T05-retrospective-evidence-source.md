# T05: Retrospective reads browser-suite evidence on disk

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The retrospective's evidence inventory says browser-suite evidence per journey sits in the spec checkout only, kept out of git. It is read on disk before the spec checkout is removed, and when it is gone, the journey outcomes come from `report.md`.

**Seam:** the doc lint `tests/lint/e2e-evidence-docs.sh`, the retrospective evidence passage.

**Acceptance criteria:**

- [ ] The evidence inventory has a sentence saying the browser-suite evidence stays out of git (JRN-006, retrospective passage).
- [ ] It names `report.md` as the source of journey outcomes once the evidence is gone.
- [ ] The agent-docs lint suites pass, and `tests/scripts/retrospective-evidence.sh` still passes.

**Predicted files:** `.agents/skills/retrospective/modules/evidence.md`

**Phase 1 tests:** None. The JRN-006 suite belongs to T03; run `tests/run-all.sh --suite lint/e2e-evidence-docs` and judge only the retrospective passage's checks.

**Size:** S (1 file, about 4 changed lines).

**Mode:** afk.

**Notes:** None.
