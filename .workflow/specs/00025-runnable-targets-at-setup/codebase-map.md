# Codebase map: Runnable targets at verification setup

Affected area: feature-workflow (`.agents/skills/feature-workflow`: verification-setup 1.1, assets/verification-plan.md, review-triage step 2, implementation-waves, run-toolchain services), agents (`.agents/agents/review-targets.md`), profiles' serve keys (read only), tests.

## Relevant code

| Item | What it does today | Source |
| --- | --- | --- |
| `spec-worktree.sh create` | Branches `spec/NNN-slug`, adds the worktree, moves `.step`, runs `worktree-setup.sh setup`; runs no services. | `.agents/skills/feature-workflow/scripts/spec-worktree.sh:107-149`; `verification-setup.md:17-30` |
| `services_down` | Run only at spec worktree removal (5.8); failure reported, removal goes on. | `spec-worktree.sh:85-104`, `:172` |
| `services_up` in run-toolchain | Read via `rules-setting.sh services_up --cwd <spec worktree>` only when test or e2e really runs; once before the first such key; failure skips test and e2e; not run on a reuse hit. | `run-toolchain.sh:80-84`, `:405-415`, `:472-486`; `tests/scripts/run-toolchain.sh:430` |
| `serve`, `serve_ready` | Non-command profile keys, never run by the toolchain; read by review-targets. | `run-toolchain.sh:88`, `:270` |
| Workflow settings | `services_up`, `services_down`, `worktree_setup` known keys, default empty, in rules.md `## Workflow settings`. | `.agents/skills/feature-workflow/scripts/rules-setting.sh:28-29`, `:53`, `:64` |
| `worktree-setup.sh env` | Prints `WF_SLOT`, `WF_INSTANCE`, `WF_PORT_OFFSET`, `WF_MAIN_ROOT`, `WF_SPEC_ROOT`. | `worktree-setup.sh:30-31`, `:118`, `:351` |
| review-targets start procedure | Reads serve/serve_ready per profile, expands isolation values, refuses if the URL already answers, starts in its own process group, polls 120 s, measures, always stops. | `.agents/agents/review-targets.md:28-81`, `:110-118` |
| review-targets measurement | One row per Targets row; `not_measurable` when no command, tool missing or no value read; `fail` makes one high finding. | `review-targets.md:44-48`, `:87-105`, `:120-124` |
| Triage on targets | Measurements count must equal Targets rows; every `not_measurable` row is a gap. | `review-triage.md:36`, `:54`, `:59`, `:191-192` |
| Targets table | Columns Target, Kind, Threshold, How measured (exact command), Source, Baseline, Depends on; filled at 1.1 (as built by this spec's first pass). | `.agents/skills/feature-workflow/assets/verification-plan.md:9`, `:40-46` |
| 1.1 Targets rule | Threshold, command or reason, source; missing threshold assumed and logged; harness never a row; step 3 launches the target preflight (as built by this spec's first pass). | `verification-setup.md:34`, `:36` |
| 3.9 gate | Harness run on the merged spec branch with `--reuse`; no target check in the wave loop. | `implementation-waves.md:161-184` (3.13 is 154-160) |
| Tests | Lint over review-targets services wording; 1.1 threshold wording; run-toolchain services suite; spec-worktree services_down; check-review-findings measurements shape. | `tests/lint/review-escalation-docs.sh:64-68`; `tests/lint/stakeholder-asks-docs.sh:185-190`; `tests/scripts/run-toolchain.sh:385-459`; `tests/scripts/spec-worktree.sh:234-299`; `tests/scripts/check-review-findings.sh:88-228` |

## Seams and interfaces

| Interface | Shape (signature, type, contract) | Callers | Source |
| --- | --- | --- | --- |
| `rules-setting.sh services_up [--cwd <dir>]` | Prints one shell command (empty when unset); exit 1 on error. | `run-toolchain.sh:411` | `rules-setting.sh:28`, `:64` |
| Profile keys `serve`, `serve_ready` | Strings in the Toolchain block; never run by scripts. | review-targets step 2 | `review-targets.md:28`, `:52` |
| `worktree-setup.sh env <dir>` | Isolation exports. | review-targets, run-toolchain, spec-worktree | `worktree-setup.sh:351` |
| Targets table row | Seven cells; row count read by awk at triage. | review-targets, review-triage | `verification-plan.md:44-46` |
| review-targets `measurements` entry | target, kind, threshold, command, measured, result, exit_code, raw_output, reason. | check-review-findings.sh, review-triage step 3 | `review-targets.md:148-158`; `check-review-findings.sh:154-157` |

## Prior decisions

| Decision or item | What it says | Source |
| --- | --- | --- |
| session-start-timing-target | A row with no performance target is not_measurable and a gap; stakeholder chose no target. | `.workflow/deferred/session-start-timing-target.md` § Background |
| harness-run-lint-target | A lint run through the test runner is reported not_measurable because a target never names the harness. | `.workflow/deferred/harness-run-lint-target.md` § Background |
| bash-line-coverage | Bash line coverage is always not_measurable (no tool, no new dependencies). | `.workflow/deferred/bash-line-coverage.md` § Background |
| workflow-settings-home | Settings including services_up live in rules.md; central home shelved. | `.workflow/deferred/workflow-settings-home.md` |
| Rule | A target that cannot be measured stays with its reason; `not_measurable` is a gap, never a pass. | `verification-setup.md` § 1.1; `review-triage.md` § 3 |
| Retrospectives 008, 00016, 002 | Precedents of rows the lens could not run, accepted or deferred. | `.workflow/decisions/retrospectives/` |
| rules.md Workflow settings | This repo sets only task_review and main_branch. | `.workflow/rules.md` § Workflow settings |

## Library options

Not evaluated: no new library named; shell-scripts approves bash, jq and yq.

## Module audit

Owning module: feature-workflow

| Kind | Finding | Source |
| --- | --- | --- |
| reuse | Triage's row-count check (measurements vs `## Targets` rows) works for a preflight file; new columns do not change the count. | `modules/review-triage.md:54` |
| reuse | check-review-findings.sh already validates review-targets measurements and prints the measured table. | `scripts/check-review-findings.sh:78`, `:149-164`, `:188-191` |
| reuse | `rules-setting.sh services_up` + `worktree-setup.sh env` + `bash -c`, as run-toolchain and stop_services do. | `scripts/run-toolchain.sh:405-415`; `scripts/spec-worktree.sh:87-104` |
| reuse | resolve-launch requirements already hold several header shapes per type (implementation task and Phase 1); a preflight shape follows the pattern. | `scripts/resolve-launch.sh:57-63`, `:210` |
| reuse | 1.1's assumed-threshold rule already names a baseline measurement as evidence. | `modules/verification-setup.md:34` |
| gap | A preflight file needs a `pass` field or a `pass-<n>` dir; results accept only pass, fail, not_measurable; `status` and `findings` required. | `scripts/check-review-findings.sh:63-70`, `:100-108`, `:154-159` |
| gap (closed by the first pass) | review-targets had one header shape and denied `mode`; it now has the `{spec_dir, mode: preflight}` shape. | `scripts/resolve-launch.sh:82`, `:96`, `:210-215` |
| gap | Codex launch builds headers from `--spec-dir/--task-id/--work-type` only; no task-name row for a 1.1 review-targets launch. | `scripts/resolve-launch.sh:112-115`, `:242-244`; `references/launching.md:40-43`, `:68` |
| gap | Task ids exist only from 2.5, so a 1.1 Depends on cell cannot name one; tasks.md forbids new keys; some Targets commands are built at 1.2. | `modules/task-breakdown.md:84`; `assets/tasks.md:49`; `modules/verification-setup.md:115` |
| gap (closed by the first pass) | 3.16 checked nothing about targets, 1.1 had no launch and rules-setting's services_up doc named only the toolchain; all three changed in the first pass (see the 5.6 audit below for what is left). | `modules/implementation-waves.md:97-137`; `modules/verification-setup.md:17-36`; `scripts/rules-setting.sh:28`, `:39-41` |
| constraint | services_down runs only at 5.8, so services started at 1.1 stay up; a reused 3.9 starts none; triage tells the main session to start nothing for the lens. | `scripts/spec-worktree.sh:85-104`; `scripts/run-toolchain.sh:405-409`; `modules/review-triage.md:36` |
| constraint | "baseline" already names baseline_revision and the 1.4 known-bad baseline. | `modules/verification-setup.md:17-32`, `:135` |
| constraint | Light path has no targets; 5.4 copies Targets vs measured only from the newest review-targets pass file. | `modules/review-triage.md:21`; `modules/sign-off.md:50` |
| constraint | Gate exit codes are never piped. | `modules/implementation-waves.md:114` |

## Not found

- services_up in any profile: it is a rules.md setting. Reported by retrieval.
- A check before 4.3 that a target's dependency exists: searched `modules/`. Reported by retrieval.
- A test of the Targets table columns or row shape. Reported by retrieval.
- Doc disagrees with code: `review-targets.md:40` says 3.9 has run services_up before 4.3, but a reused 3.9 run starts no services (`run-toolchain.sh:405-409`). Reported by retrieval.
- Module audit: no command runs at 1.1 today; no read of `## Targets` between 1.1 and 4.3; no header field beyond spec_dir, task_id, work_type. Codebase-map line range for 3.9 is `implementation-waves.md:161-184` (154-160 is 3.13). Reported by module-audit.

## Module audit (5.6 change request)

Second audit, for D4 and D5 and the folded-in doc fixes; full return summarised. Code is the spec branch after the first build.

| Kind | Finding | Source |
| --- | --- | --- |
| gap | 1.1 step 2 never asks for Depends on; step 3's `depends` bullet fills it from the agent's reason, but the agent returns `depends` only when the cell already names something missing, so an unbuilt script is `not_runnable` and "fixed" | `modules/verification-setup.md:34`, `:58`, `:59`; `.agents/agents/review-targets.md:236`, `:239` |
| gap | A Depends on supplied by 1.2 (the harness builds coverage commands after the preflight) is never rechecked before 4.3; 3.16 rechecks only what a wave supplied | `modules/implementation-waves.md:127`; `modules/verification-setup.md:144` |
| gap | The agent checks Depends on by file existence and `command -v`; nothing checks a service | `.agents/agents/review-targets.md:236` |
| constraint | 3.16 step 4 (372 B) does not name the `mode: preflight` header; the resume load has ~116 B left (54,057 B before hook output, limit 55,000); linking to the 1.1 launch block is cheaper than repeating it | `modules/implementation-waves.md:127`; `modules/verification-setup.md:36-46`; `tests/lint/workflow-load-size.sh:19` |
| constraint | A row filled at 3.16 "as 1.1 says" takes a value measured after feature code merged into Baseline, replacing `n/a (depends)` | `modules/verification-setup.md:56`, `:58` |
| constraint | 3.16 step 4 stays before step 5 (the workflow-data save); 3.16 relies on 1.1's copy-before-rerun rule | `modules/implementation-waves.md:127-129`; `modules/verification-setup.md:63` |
| constraint | Three Depends on lists: "a command, script or service" (1.1, template) vs "a command, script, file or service" (agent) | `modules/verification-setup.md:58`; `assets/verification-plan.md:48`; `.agents/agents/review-targets.md:235` |
| constraint | Template rule line (`:11`) does not mention Baseline or Depends on; header comment (`:44`) says both come from the preflight | `assets/verification-plan.md:11`, `:44` |
| constraint | 4.3 never reads the preflight file, so the 5.4 Baseline column comes from `verification-plan.md` rows in table order; light path "no targets", a failed lens "not measured" | `.agents/agents/review-targets.md:231`; `modules/review-triage.md:54`; `modules/sign-off.md:50` |
| constraint | 5.4's copy list omits Command, which the report table has | `modules/sign-off.md:50`; `assets/report.md:43-47` |
| constraint | 2.5 says "run the preflight for target <row>" for rows whose Depends on is not `none`; `tests/lint/target-preflight-docs.sh:50-51` pins that text, so the new criterion changes that test | `modules/task-breakdown.md:82` |
| constraint | Script header comments name no decision or task ids | `scripts/check-comments.sh:2-16` |
| constraint | 1.1-only mentions: `scripts/rules-setting.sh:28-30,41-44`, `scripts/resolve-launch.sh:87` (its `when` is printed in the deny message, `:231`), `scripts/check-review-findings.sh:11-12,43`, `references/launching.md:40,68`; 4.3-only: `scripts/run-toolchain.sh:127`; outside the module: `project-setup/modules/profiles.md:25`, `project-setup/assets/profiles/TEMPLATE.md:34`, `project-setup/assets/profiles/examples/e2e-browser.md:103`, `project-setup/modules/files.md:44`, `project-setup/assets/docs/rules.md:80-82`, `README.md:39,121` | as listed |
| constraint | Agent Preflight: `:28` "also Baseline and Depends on, which only the preflight reads"; `:235` reads Baseline but no step uses it; Preflight "step 5/6" and Method "steps 2 and 3", "step 4.1" share digits (`:237`, `:239`) | `.agents/agents/review-targets.md` |
| constraint | Tests pinning wording: `tests/lint/target-preflight-docs.sh:29-51`, `tests/lint/stakeholder-asks-docs.sh:166`, `tests/lint/test-purpose-plan-docs.sh:43-46`, `tests/lint/workflow-load-size.sh:129`, `tests/lint/review-targets-preflight-docs.sh:19-48`, `tests/lint/review-escalation-docs.sh:63-64`; none pins the template `:11`/`:44`, sign-off `:50`, report `:41-47`, the script headers, launching.md, run-toolchain.sh `:127`, project-setup or README lines | the paths given |
| reuse | Baseline values already in use: `n/a (pass condition)`, `n/a (depends)`, `n/a (cannot run)`, `n/a (preflight failed)` | `modules/verification-setup.md:56-63` |
