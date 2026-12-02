# T03: review-targets knows preflight

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The review-targets agent can run a preflight. Its definition gains a preflight section: launched with `mode: preflight` at 1.1 (or again at 3.16 for rows whose dependency now exists), it runs each Targets row's command once in the spec worktree to check its prerequisites, inputs, services and output format; reads a baseline value when it can; marks a row whose Depends on cell names something the feature has not built yet; and writes `artifacts/targets-preflight/review-targets.yaml` with one `measurements` entry per row, `result` one of `runnable`, `baseline`, `depends`, `not_runnable`, and a `reason` for the last two. It never fails the spec. In both modes the agent starts the services it needs itself, through `rules-setting.sh services_up`, before serving; the claim that the 3.9 gate already started them, and the rule to start no service, are gone.

**Seam:** A doc lint over `.agents/agents/review-targets.md`.

**Acceptance criteria:**

- [ ] The definition's inputs accept the preflight header and say what the preflight reads (the Targets table, with its Baseline and Depends on columns).
- [ ] The preflight writes no findings and fixes nothing; the 4.3 measurement procedure is unchanged apart from starting services itself.
- [ ] `tests/lint/review-escalation-docs.sh`'s check on the services wording, its header line and its `tests/README.md` row describe the new rule (the lens starts services through services_up itself).
- [ ] JRN-004 (changed, harness): review-targets.md has the preflight procedure, the services_up start and the output path, and no stale 3.9 claim.

**Predicted files:** `.agents/agents/review-targets.md`, `tests/lint/review-escalation-docs.sh`, `tests/README.md`

**Phase 1 tests:** `tests/lint/review-targets-preflight-docs.sh`

**Size:** S (3 files, about 80 changed lines).

**Mode:** afk.

**Notes:** Codex agent tomls are generated from this file at install; nothing in this repo needs regenerating. The strings the Phase 1 suite looks for are listed in `artifacts/phase-1-test-harness/implementation-r1.yaml`.
