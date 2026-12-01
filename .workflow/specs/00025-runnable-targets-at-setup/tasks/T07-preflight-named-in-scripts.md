# T07: Preflight named in scripts and references

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** A reader of the feature-workflow scripts and launch reference finds every place the preflight runs and every direct `services_up` caller. `scripts/rules-setting.sh` names review-targets (`agents/review-targets.md`) as a direct caller of `services_up`, at 4.3 and in the preflight at 1.1 and 3.16, and stops crediting `run-toolchain.sh` with it. The preflight descriptions in `scripts/resolve-launch.sh` (the shape's `when`, printed in the deny message), `scripts/check-review-findings.sh` and `references/launching.md` (the `--mode` note and the task-name row) name 3.16 beside 1.1. The `serve` comment in `scripts/run-toolchain.sh` names the preflight beside 4.3.

**Seam:** A doc lint over the script headers and the reference (`tests/lint/preflight-mentions-docs.sh`).

**Acceptance criteria:**

- [ ] JRN-009 (changed, harness), feature-workflow part: each line above names what it must.
- [ ] Script header comments name no decision or task ids (`check-comments.sh`); the shell-scripts lint passes.
- [ ] `scripts/resolve-launch` and `scripts/check-review-findings` keep passing (the deny-message regex ends before the `when` text).

**Predicted files:** `.agents/skills/feature-workflow/scripts/rules-setting.sh`, `.agents/skills/feature-workflow/scripts/resolve-launch.sh`, `.agents/skills/feature-workflow/scripts/check-review-findings.sh`, `.agents/skills/feature-workflow/scripts/run-toolchain.sh`, `.agents/skills/feature-workflow/references/launching.md`

**Phase 1 tests:** `tests/lint/preflight-mentions-docs.sh`

**Size:** S (5 files, about 20 changed lines).

**Mode:** afk.

**Notes:** Comment and text edits only; no script behaviour changes. The exact phrases each check looks for are in the `summary` of `artifacts/phase-1-test-harness/implementation.yaml`.
