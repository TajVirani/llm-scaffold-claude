# Codebase map: Workflow audit fixes

Affected area: feature-workflow (`.agents/skills/feature-workflow`), hooks (`.agents/hooks`), standalone-skills (`.agents/skills/pr-quality`), deeper-prompt (`.agents/skills/deeper-prompt`), tests (`tests`).

## Relevant code

| Item | What it does today | Source |
| --- | --- | --- |
| run-toolchain.sh `tree_hash` | Hashes the checkout's content in a temp index, leaving out workflow data folders and Tier A files nothing reads. | `.agents/skills/feature-workflow/scripts/run-toolchain.sh:109-141` |
| run-toolchain.sh test scoping plan | `test` runs unchanged unless own, excluded or changed sets exist; then `test_scoped` replaces it. Excluded set without `test_scoped` marks a failure `unscoped`. | `run-toolchain.sh:237-247`, `:284-289` |
| Reuse identity, whole record (`reuse_match`) | Matches when status is pass, `tree` equals this checkout's, every planned key passed with the same command, and scoped results come only from this task id. Selectors are not part of it. | `run-toolchain.sh:307-315` |
| Reuse identity, per key (`reused_key`) | Reuses one key's pass by exact command and tree. | `run-toolchain.sh:319-324` |
| No-code reuse (`reused_test_no_code`, `no_code_diff`) | A `test`/`e2e` pass is reused when the tree differs only by docs or whole-line comments. | `run-toolchain.sh:326-359` |
| Reuse hit and `--reuse-check` | A whole-record hit copies toolchain.txt/json, stamps `reused_from`, runs nothing, exits 0. `--reuse-check` prints the hit's task id or exits 1. | `run-toolchain.sh:363-389` |
| Failure handling | `add_failure` adds exit code and log tail. `unscoped` is a warning, not a failure; other non-zero is `fail`; exit 1 on any failure. | `run-toolchain.sh:453-456`, `:492-499`, `:508-532` |
| services_up | Runs once before the first test or e2e key that runs; on failure test and e2e are skipped. | `run-toolchain.sh:405-415`, `:473-486` |
| Browser evidence freshness | Report must exist, be under 15 minutes old (`STALE_MINUTES`) and parse as Playwright JSON; else a systemMessage and nothing filed. | `.agents/hooks/evidence-capture.sh:49`, `:172-177` |
| Browser evidence destination | Replaces earlier output in `artifacts/<task-id>/` (toolchain.* kept); without a task id `artifacts/e2e-<run-id>/`. | `evidence-capture.sh:208-217` |
| Browser evidence match | Matches `run-toolchain.sh --e2e`, the profile e2e prefix or `npx playwright test`; never `--list`. | `evidence-capture.sh:108-128`, `:166-168` |
| Evidence-capture test fixture | Writes `.git/info/exclude` through a relative common-dir path from the caller's directory. | `tests/hooks/evidence-capture.sh:195` |
| pr-quality Step 0 | Finds the spec from a `spec/*` branch or the diff's spec paths; skips agents 1, 4, 5 when status is `done`, or `in-review` with outcome ending "to sign-off". Diff against `origin/main` with an `ACMR` filter. | `.agents/skills/pr-quality/SKILL.md:87-105` |
| 1.1 Targets rule | Each target needs threshold, command (or reason) and source; nothing runs the command at 1.1. | `.agents/skills/feature-workflow/modules/verification-setup.md:34` |
| Tests in tasks | With no new capability or suite, Phase 1 builds nothing; 1.4 runs once after the last wave. | `verification-setup.md:38-47` |
| 1.4 known-bad runs | Baseline at HEAD is the first known-bad build; every new test must fail on an assertion; fault switch `E2E_INJECT_FAULT=1`; tests-in-tasks variant restores non-test files in a scratch worktree. | `verification-setup.md:129-166` |
| Asking the stakeholder | Blocking = changes scope or intent, or hard to reverse; others assumed and logged; next blocking ask offers each for veto. | `.agents/skills/feature-workflow/references/conventions.md:37-43` |
| Frontier and round | Frontier is open decisions with settled prerequisites; one round asks it all; deep dives follow. | `.agents/skills/feature-workflow/modules/questioning-loop.md:27`, `:52-72` |
| Settle the goal | "Last round" summary rides on the last question; "One feature?" check. | `questioning-loop.md:79-106` |
| Deeper prompt inside the workflow | Its questions and agreement ride on the loop's first ask. | `.agents/skills/deeper-prompt/SKILL.md:33`, `:48`, `:79` |
| Pass numbering | Pass n = "Triage, review pass" entries since the last `Outcome: loop back`, plus one; lens output at `pass-<n>/<lens>.yaml`. | `.agents/skills/feature-workflow/modules/review-triage.md:11-13` |
| Triage outcomes | Rework ceiling at 4.7 blocks, else `open items, to sign-off`; 6.5 sets `open items` or `clean, to sign-off`. | `review-triage.md:170-194` |
| Sign-off close (5.8) | Commits what is left, runs fill and check-pr-body, then move-to-done; status is `done` before publication. | `.agents/skills/feature-workflow/modules/sign-off.md:210-234` |
| Resume routing | `done` row is context only. | `.agents/skills/feature-workflow/SKILL.md:61-78` |
| 3.13 and 3.9 suite assumption | Harness from `## Suites` on the full path; browser from a non-empty e2e key; 3.9 runs with `--exclude-unfinished --reuse`. | `.agents/skills/feature-workflow/modules/implementation-waves.md:154-169` |
| Stakeholder-asks doc lint | ~100 phrase assertions over the asking rules. | `tests/lint/stakeholder-asks-docs.sh:79` |

## Seams and interfaces

| Interface | Shape (signature, type, contract) | Callers | Source |
| --- | --- | --- | --- |
| run-toolchain.sh CLI | `--spec-dir --task-id [--cwd] [--work-type\|--profile] [--e2e] [--skip key] [--exclude-unfinished] [--reuse\|--reuse-check] [--tail N]`; stdout one JSON object; exit 0 pass, 1 fail, 2 usage or config. | post-implementation-audit.sh:34; sign-off.md:46, :279; implementation-waves.md:166; verification-setup.md:86, :133 | `run-toolchain.sh:11-30`, `:93-98` |
| run-toolchain.sh `--tree-hash` | Prints the 40-hex tree hash of `--cwd`. | none in `.agents/` | `run-toolchain.sh:13`, `:29`, `:160` |
| evidence-capture.sh | PostToolUse / PostToolUseFailure JSON on stdin; stdout hookSpecificOutput or systemMessage; always exit 0. | `.claude/settings.json:77`, `:89`; `.codex/README.md:29` | `evidence-capture.sh:6-7`, `:29-32` |
| Playwright JSON report | Path from the profile's `e2e_report`, default `test-results/e2e-results.json`. | evidence-capture.sh | `evidence-capture.sh:51`, `:156-157`, `:174-175` |

## Prior decisions

| Decision or item | What it says | Source |
| --- | --- | --- |
| ADR-0004 (accepted) | New-feature start may load at most 45,000 bytes, enforced by lint; sat at 44,733. | `.workflow/decisions/adr/0004-workflow-load-budget.md` § Decision |
| ADR-0001 (accepted) | CI deferred; `tests/run-all.sh` by hand is the gate. | `.workflow/decisions/adr/0001-project-baseline.md` |
| Pitfall | Never overlap a 3.9 gate with a full-harness run. | `.workflow/decisions/pitfalls.md` § Never overlap a 3.9 gate |
| Pitfall | Grep the modules for old behaviour when a decision changes a script. | `.workflow/decisions/pitfalls.md` § Grep the modules |
| Retrospective 004 | `test_scoped` success observable only on a spec with unfinished tasks. | `.workflow/decisions/retrospectives/004-scoped-test-runs.md` § Acceptance verdict |
| Retrospective 00019 L2 | Summary question not added while a module audit is still out (not yet applied). | `.workflow/decisions/retrospectives/00019-deep-dive-discussion.md` § Action items |
| rules.md Ownership | feature-workflow, hooks (may depend on feature-workflow), deeper-prompt, standalone-skills, tests own their paths. | `.workflow/rules.md` § Ownership |
| rules.md Shared core | Only `.agents/lib/**` is shared core. | `.workflow/rules.md` § Shared core |
| rules.md Cross-cutting policy | Bash scripts; body comments give reasons, no decision ids; Conventional Commits; `.agents/` never depends on `tests/`. | `.workflow/rules.md` § Cross-cutting policy |
| known-bad-evidence-path.md | 1.4 evidence placement; may be stale. | `.workflow/deferred/known-bad-evidence-path.md` |
| per-task-scoped-runs.md | Profile side of `test_scoped`; HITL. | `.workflow/deferred/per-task-scoped-runs.md` |
| sign-off-scoped-commit.md | The 5.8 commit of what is left; AFK. | `.workflow/deferred/sign-off-scoped-commit.md` |
| harness-run-lint-target.md | Targets lens reports a harness-run lint `not_measurable`. | `.workflow/deferred/harness-run-lint-target.md` |
| browser-suite.md | This repo has no browser suite; HITL. | `.workflow/deferred/browser-suite.md` |

## Library options

Not evaluated: no new library named; shell-scripts approves bash, jq and yq.

## Not found

- "test purpose" and "reuse identity" as defined terms: `.workflow/` and `.agents/skills/feature-workflow`. Reported by retrieval.
- Profiles, `model-map.yaml` and other specs not read by rule; current `test_scoped` values unverified. Reported by retrieval.
- `tests/lint/stakeholder-asks-docs.sh` has no check for the 0.3.19 "Last round" text. Reported by retrieval.
