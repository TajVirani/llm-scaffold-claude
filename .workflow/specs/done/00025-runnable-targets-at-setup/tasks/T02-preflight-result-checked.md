# T02: Preflight result file checked

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The main session can check the preflight result with the same checker it uses for lens pass files. `check-review-findings.sh` recognises a file at `<spec>/artifacts/targets-preflight/review-targets.yaml` as a preflight file: it needs no `pass` field or `pass-<n>` directory there, it accepts `result` values `runnable`, `baseline`, `depends` and `not_runnable` in `measurements`, and it requires a non-empty `reason` for `depends` and `not_runnable`. A review pass file keeps its current rules and still refuses the preflight values. The `services_up` description in `rules-setting.sh` names the review-targets lens and its preflight as callers beside the toolchain.

**Seam:** `check-review-findings.sh <file>`, driven on inline YAML fixtures, as `tests/scripts/check-review-findings.sh` does.

**Acceptance criteria:**

- [ ] A valid preflight file (status, `findings: []`, no `pass`, one measurement per result value) exits 0 and prints its measured table.
- [ ] Each invalid preflight file exits 1 and prints exactly one error line: `measurements[<i>].reason: ...` for a `depends` or `not_runnable` row without a reason; `measurements[<i>].result: ...` naming the value for an unknown result.
- [ ] A review pass file (`pass-<n>`) still refuses `result: runnable` with today's message (preserved).
- [ ] `rules-setting.sh`'s `services_up` description names the review-targets lens and the 1.1 preflight.
- [ ] JRN-003 (changed, harness): check-review-findings.sh on valid and invalid preflight files: valid exits 0; missing reason or unknown result exits 1.

**Predicted files:** `.agents/skills/feature-workflow/scripts/check-review-findings.sh`, `.agents/skills/feature-workflow/scripts/rules-setting.sh`

**Phase 1 tests:** `tests/scripts/check-review-findings.sh`

**Size:** S (2 files, about 70 changed lines).

**Mode:** afk.

**Notes:** The preflight file has the shape of a review-targets pass file's `measurements` (data-model.md, Preflight result). Review triage and sign-off 5.4 read only `review/pass-<n>/` files, so a preflight file never counts as a review pass.
