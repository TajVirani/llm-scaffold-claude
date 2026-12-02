# T08: Preflight named in project-setup docs and README

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** A project author setting up profiles and settings knows the target preflight runs their `serve` command and `services_up` setting too, at verification setup, before any feature code exists. The `serve` lines in `project-setup/modules/profiles.md`, `assets/profiles/TEMPLATE.md` and `assets/profiles/examples/e2e-browser.md` name the preflight beside review-targets at 4.3; the `services_up` lines in `project-setup/modules/files.md` and `assets/docs/rules.md` say review-targets runs it too; the README's agent index lists review-targets as also running the target preflight, and its `services_up` line names review-targets as a runner.

**Seam:** A doc lint over those docs (`tests/lint/setup-preflight-docs.sh`).

**Acceptance criteria:**

- [ ] JRN-009 (changed, harness), project-setup and README part: each line above names what it must.
- [ ] The agent-docs lint (frontmatter, step-list, symlinks, upstream-lineage) passes.

**Predicted files:** `.agents/skills/project-setup/modules/profiles.md`, `.agents/skills/project-setup/assets/profiles/TEMPLATE.md`, `.agents/skills/project-setup/assets/profiles/examples/e2e-browser.md`, `.agents/skills/project-setup/modules/files.md`, `.agents/skills/project-setup/assets/docs/rules.md`, `README.md`

**Phase 1 tests:** `tests/lint/setup-preflight-docs.sh`

**Size:** M (6 files, about 15 mechanical lines).

**Mode:** afk.

**Notes:** README has no owning module in `.workflow/rules.md`; it goes with the setup docs it describes. The exact phrases each check looks for are in the `summary` of `artifacts/phase-1-test-harness/implementation.yaml`.
