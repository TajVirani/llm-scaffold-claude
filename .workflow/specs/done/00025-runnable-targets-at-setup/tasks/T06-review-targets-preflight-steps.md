# T06: review-targets Preflight steps

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The review-targets agent follows the right steps in a preflight. Its Preflight steps are told apart from the Method steps they borrow (number them `P1`..`P6`, or name each Method step by its heading), so a blocked run goes to the Preflight's own result-file step. The Preflight no longer reads Baseline, and the inputs table no longer says it does. A row whose Depends on names something not built yet is `depends` and keeps its command; a Depends on that names a service is `depends` until a rerun that names the row runs its command. The Depends on list reads "a command, script, file or service".

**Seam:** A doc lint over `.agents/agents/review-targets.md` (`tests/lint/review-targets-preflight-steps-docs.sh`).

**Acceptance criteria:**

- [ ] JRN-006 (changed, harness), agent part: a Preflight line says a `depends` row keeps its command.
- [ ] JRN-008 (changed, harness), agent part: no Preflight line says "step 5" or "step 6" bare; the Preflight reads no Baseline; the Receives `Targets` row does not say the preflight reads Baseline.
- [ ] `lint/review-targets-preflight-docs` (JRN-004) and `lint/review-escalation-docs` keep passing: keep "services_up", "not ready" and "not_runnable" on one line, and "task line names targets", "only those rows" and "unchanged" on one line.

**Predicted files:** `.agents/agents/review-targets.md`

**Phase 1 tests:** `tests/lint/review-targets-preflight-steps-docs.sh`

**Size:** S (1 file, about 30 changed lines).

**Mode:** afk.

**Notes:** The exact phrases each check looks for are in the `summary` of `artifacts/phase-1-test-harness/implementation.yaml`.
