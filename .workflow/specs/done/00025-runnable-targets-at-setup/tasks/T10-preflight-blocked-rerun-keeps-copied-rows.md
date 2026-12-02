# T10: Blocked rerun keeps copied rows

Index: [../tasks.md](../tasks.md) · Blocked by: T9 (Preflight services failure has one route, done) · Parallel with: None

**What to build:** A blocked preflight rerun no longer wipes the rows it did not check. In `.agents/agents/review-targets.md`, Preflight P3 marks `not_runnable` only the rows this run checks that are not yet `depends`; rows P1 copied unchanged from the existing result file keep their entries. Decision D8 in `design-log.md`.

**Seam:** A doc lint over the Preflight section (`tests/lint/preflight-blocked-rerun-docs.sh`).

**Acceptance criteria:**

- [ ] JRN-011 (changed, harness): P3 marks only the rows this run checks `not_runnable`; copied rows keep their entries.
- [ ] `lint/review-targets-preflight-docs` (P3 keeps "services_up", "not ready" and "not_runnable" on one line), `lint/review-targets-preflight-steps-docs`, `lint/preflight-services-route-docs` and `lint/review-escalation-docs` keep passing.

**Predicted files:** `.agents/agents/review-targets.md`

**Phase 1 tests:** `tests/lint/preflight-blocked-rerun-docs.sh`

**Size:** S (1 file, about 2 changed lines).

**Mode:** afk.

**Notes:** Leave the Phase 1 cases unchanged; add your own negative or edge case beside them, or give the reason none applies in your result's summary.
