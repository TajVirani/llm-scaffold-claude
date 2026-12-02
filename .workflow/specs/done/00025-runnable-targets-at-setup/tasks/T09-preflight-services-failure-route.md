# T09: Preflight services failure has one route

Index: [../tasks.md](../tasks.md) · Blocked by: T6 (review-targets Preflight steps, done) · Parallel with: None

**What to build:** In a preflight, a `services_up` failure during the setup has one route. The Preflight intro in `.agents/agents/review-targets.md` (the sentence that maps Method steps 5 and 6 to P5 and P6) says that a setup `services_up` failure in a preflight does not jump to P6: the agent runs P1 and P2 (reads the targets, marks `depends` rows), then handles the failure at P3 (every row not yet `depends` is `not_runnable` with the reason), then P5 and P6. Decision D7 in `design-log.md`.

**Seam:** A doc lint over the Preflight section (`tests/lint/preflight-services-route-docs.sh`).

**Acceptance criteria:**

- [ ] JRN-010 (changed, harness): a setup `services_up` failure in a preflight runs P1 and P2, then P3; no line sends it straight to P6.
- [ ] `lint/review-targets-preflight-docs`, `lint/review-targets-preflight-steps-docs` and `lint/review-escalation-docs` keep passing (P3 keeps "services_up", "not ready" and "not_runnable" on one line).

**Predicted files:** `.agents/agents/review-targets.md`

**Phase 1 tests:** `tests/lint/preflight-services-route-docs.sh`

**Size:** S (1 file, about 3 changed lines).

**Mode:** afk.

**Notes:** Leave the Phase 1 cases unchanged; add your own negative or edge case beside them, or give the reason none apply in your result's summary.
