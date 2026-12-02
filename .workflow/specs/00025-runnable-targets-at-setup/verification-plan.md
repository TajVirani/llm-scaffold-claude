# Verification plan: Runnable targets at verification setup

Spec: [spec.md](spec.md)

## End state

- [ ] CAP-NEW-target-preflight: 1.1 launches review-targets with `mode: preflight` after filling Targets, fixes and reruns failing rows, and records a reason for a row that still cannot run, all before 1.2.
- [ ] CAP-NEW-target-preflight: resolve-launch.sh accepts `mode: preflight` for review-targets only and refuses it for other task types.
- [ ] CAP-NEW-target-preflight: the review-targets definition describes preflight: check prerequisites, inputs, services (via services_up) and output format, read a baseline, mark a row that depends on feature work, write artifacts/targets-preflight/review-targets.yaml.
- [ ] CAP-NEW-target-preflight: check-review-findings.sh validates the preflight file (result runnable, baseline, depends, not_runnable; reason required for the last two).
- [ ] CAP-NEW-target-preflight: the Targets template has Baseline and Depends on columns, and 3.16 runs the first check of a row whose dependency task just merged.
- [ ] CAP-NEW-target-preflight: review-targets starts services through services_up itself; the claim that 3.9 already started them is gone.
- [ ] CAP-NEW-target-preflight (D4): 1.1 writes each Targets row with its Depends on (or `none`) before the preflight; a `depends` row keeps its command; only Baseline comes from the preflight; 1.2 reruns the preflight for rows its harness supplies; every doc gives one Depends on list (command, script, file or service).
- [ ] CAP-NEW-target-preflight (D5): sign-off 5.4 copies each row's Baseline into a Baseline column of report.md "Targets vs measured", and its copy list names every column of that table.
- [ ] CAP-NEW-target-preflight: the Preflight section refers to its own steps and the Method steps unambiguously and reads no Baseline; the 3.16 relaunch names the `mode: preflight` header; the 2.5 criterion is to run the row's command against what the task builds.
- [ ] CAP-NEW-target-preflight: every doc that names the preflight or `services_up`'s callers names 3.16 beside 1.1 and review-targets as a direct `services_up` caller, and the `serve` descriptions name the preflight.
- [ ] CAP-NEW-target-preflight (D7): in a preflight, a `services_up` failure during the setup runs P1 and P2, then is handled at P3; it never jumps straight to P6.
- [ ] CAP-NEW-target-preflight (D8): on a blocked start, P3 marks `not_runnable` only the rows this run checks; rows P1 copied from the existing result file keep their entries.

## Journeys

| Id | Journey | Proves | Purpose | Surface | Steps | Expected outcome | Check |
| --- | --- | --- | --- | --- | --- | --- | --- |
| JRN-001 | 1.1 runs the preflight | CAP-NEW-target-preflight | changed | harness | 1. Read verification-setup 1.1. | Preflight launch, fix loop and reason rule present before 1.2. | `tests/lint/target-preflight-docs.sh`, cases titled JRN-001 |
| JRN-002 | Launch header accepts preflight | CAP-NEW-target-preflight | changed | harness | 1. resolve-launch.sh with review-targets and mode preflight. 2. With implementation and mode preflight. | 1 allowed; 2 denied. | `tests/scripts/resolve-launch.sh`, cases titled JRN-002 |
| JRN-003 | Preflight result checked | CAP-NEW-target-preflight | changed | harness | 1. check-review-findings.sh on valid and invalid preflight files. | Valid exits 0; missing reason or unknown result exits 1. | `tests/scripts/check-review-findings.sh`, cases titled JRN-003 |
| JRN-004 | Agent knows preflight | CAP-NEW-target-preflight | changed | harness | 1. Read review-targets.md. | Preflight procedure, services_up start, output path; no stale 3.9 claim. | `tests/lint/review-targets-preflight-docs.sh`, cases titled JRN-004 |
| JRN-005 | Template and wave merge | CAP-NEW-target-preflight | changed | harness | 1. Read assets/verification-plan.md and implementation-waves 3.16. | Baseline and Depends on columns; dependent-target check at 3.16. | `tests/lint/target-preflight-docs.sh`, cases titled JRN-005 |
| JRN-006 | Depends on written with the row | CAP-NEW-target-preflight | changed | harness | 1. Read verification-setup 1.1 and 1.2, assets/verification-plan.md, review-targets.md Preflight. | 1.1 step 2 asks for Depends on (or `none`); the template says only Baseline comes from the preflight; `depends` keeps the command; 1.2 reruns the preflight for rows its harness supplies; one Depends on list with "file" in all three. | `tests/lint/preflight-depends-docs.sh` and `tests/lint/review-targets-preflight-steps-docs.sh`, cases titled JRN-006 |
| JRN-007 | Report shows Baseline | CAP-NEW-target-preflight | changed | harness | 1. Read sign-off 5.4 and assets/report.md. | "Targets vs measured" has a Baseline column; 5.4 copies Baseline and Command. | `tests/lint/preflight-depends-docs.sh`, cases titled JRN-007 |
| JRN-008 | Preflight doc gaps closed | CAP-NEW-target-preflight | changed | harness | 1. Read review-targets.md Preflight, implementation-waves 3.16, task-breakdown 2.5. | Preflight steps are not confused with Method steps and read no Baseline; 3.16 names `mode: preflight`; 2.5 says to run the row's command, not the preflight. | `tests/lint/preflight-depends-docs.sh` and `tests/lint/review-targets-preflight-steps-docs.sh`, cases titled JRN-008 |
| JRN-009 | Preflight named where it runs | CAP-NEW-target-preflight | changed | harness | 1. Read rules-setting.sh, resolve-launch.sh, check-review-findings.sh, launching.md, run-toolchain.sh, the project-setup serve and services_up lines, README. | 3.16 named beside 1.1; review-targets named as a direct services_up caller; serve described as used by the preflight too. | `tests/lint/preflight-mentions-docs.sh` and `tests/lint/setup-preflight-docs.sh`, cases titled JRN-009 |
| JRN-010 | Preflight services failure has one route | CAP-NEW-target-preflight | changed | harness | 1. Read review-targets.md Preflight intro and P3. | A setup `services_up` failure in a preflight runs P1 and P2, then P3; no line sends it straight to P6. | `tests/lint/preflight-services-route-docs.sh`, cases titled JRN-010 |
| JRN-011 | Blocked rerun keeps copied rows | CAP-NEW-target-preflight | changed | harness | 1. Read review-targets.md Preflight P1 and P3. | P3 marks only the rows this run checks `not_runnable`; copied rows keep their entries. | `tests/lint/preflight-blocked-rerun-docs.sh`, cases titled JRN-011 |

## Fixtures and oracles

| Fixture or oracle | What it provides | Source | Used by |
| --- | --- | --- | --- |
| Launch payloads | Agent tool payloads for resolve-launch | Existing pre-launch suite helpers | JRN-002 |
| Preflight files | Valid and invalid YAML | Inline | JRN-003 |
| Document search | Strings per file | A doc lint suite | JRN-001, JRN-004, JRN-005 |

## Targets

Run every command in bash from the spec checkout root.

| Target | Kind | Threshold | How measured (exact command) | Source of the threshold |
| --- | --- | --- | --- | --- |
| Script lint clean | errors | exit 0; 0 shellcheck and comment findings | the `lint` key of `.workflow/profiles/shell-scripts.md`, run as written there | `.workflow/profiles/shell-scripts.md` § Toolchain |
| Test lint clean | errors | exit 0 | the `lint` key of `.workflow/profiles/test-harness.md`, run as written there | `.workflow/profiles/test-harness.md` § Toolchain |
| Doc lints clean | errors | exit 0 | `tests/run-all.sh --suite lint/frontmatter --suite lint/step-list --suite lint/symlinks --suite lint/upstream-lineage` | `.workflow/profiles/agent-docs.md` § Toolchain |
| Load budget kept | performance | exit 0: new-feature start at most 45,000 bytes, implementation resume at most 55,000 | `tests/run-all.sh --suite lint/workflow-load-size` | `.workflow/decisions/adr/0004-workflow-load-budget.md` |

## Suites

| Suite | Profile key | Command (copied from the profile) | CI check | Known-bad-build evidence (1.4) |
| --- | --- | --- | --- | --- |
| Harness | `test` | `tests/run-all.sh --junit test-results/harness.xml` | none | `artifacts/phase-1-known-bad/harness.txt`, `harness.xml`, `harness-r2.txt`, `harness-r2.xml`, `harness-r3.txt`, `harness-r3.xml`, `harness-r4.txt`, `harness-r4.xml`, `harness-r5.txt`, `harness-r5.xml`, `record.md` |
| Browser | `e2e` | none: no e2e-browser profile and no journey with a browser surface | none | none (1.3 skipped) |
