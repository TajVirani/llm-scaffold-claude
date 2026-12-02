## PR Quality Review

Branch `spec/00025-runnable-targets-at-setup` against `main` (`eeba3ad`). `origin/main` (`f9d4695`) is behind local `main` because 00022-00024 were merged locally and not pushed, so `main` is the base. Step 0 skipped nothing: the design log's last outcome is `rework 1 of 5`, not `to sign-off`.

### Duplicate Code
- `.agents/agents/review-targets.md:46` — the new services_up start rebuilds what `run-toolchain.sh` (`:399-402`, `:717-721`) and `spec-worktree.sh:87` (`stop_services`) already do: read the setting, load the isolation values, run it with `bash -c`; the copies already differ (this one runs from `$PWD` with the saved isolation.env) — one shared services entry point both callers use.
  Recommended: keep for later (touches three callers; the snippet works and logs to services-up.log)
- `.agents/skills/feature-workflow/scripts/check-review-findings.sh:97` — `has_words` nearly repeats `filled` (:96) — fold into one predicate.
  Recommended: drop (the split is deliberate, as the comment at :170 says)

### Orphaned Code
- `.agents/skills/feature-workflow/assets/verification-plan.md:46` (with `review-targets.md:28,235`) — the Baseline column is written at 1.1 and read by nothing: the preflight's step 1 names it but no later step uses it, 4.3 ignores it, and report.md "Targets vs measured" has no baseline column — drop the read, or give it a reader in the 5.4 report.
  Recommended: fix (as written the read does nothing)
- `.agents/skills/feature-workflow/modules/task-breakdown.md:82` — the criterion "run the preflight for target <row>" names a review-targets launch an implementer cannot make — word it as "run target <row>'s command against what this task builds".
  Recommended: fix (wording; stops an implementer looking for a launch it cannot make)
- `.agents/skills/feature-workflow/references/launching.md:68` — the preflight task-name row names only 1.1, not the 3.16 relaunch.
  Recommended: keep for later (the name still passes codex-pre-spawn.sh)

### Complexity Issues
- `.agents/agents/review-targets.md:229-244` (with `:49`, `:76`, `:90`) — the Preflight steps are numbered 1-6 like the Method steps they borrow, so "go to step 6" on a blocked path is ambiguous between Method 6 (pass file with findings) and Preflight 6 (the preflight file) — refer to Method steps by heading or number the preflight P1-P6.
  Recommended: fix
- `.agents/agents/review-targets.md:47` (with `rules-setting.sh:43`) — services start logic now lives in two places (same root as the duplicate finding above).
  Recommended: keep for later
- `.agents/agents/review-targets.md:1-286` — the largest agent definition (next is 197 lines); every lens run loads ~60 lines of preflight it never uses — move `## Preflight` to its own file read only with `mode: preflight`.
  Recommended: keep for later (under 300 lines; load lint passes)
- `.agents/skills/feature-workflow/scripts/resolve-launch.sh:117,129,154,156,257-259` — each header flag is handled by hand in five places — build the header from one flag/field table.
  Recommended: keep for later (pre-existing pattern; this diff adds a fourth field)
- `.agents/skills/feature-workflow/scripts/check-review-findings.sh:97,105` — `has_words` and `or_list` sit in `JQ_DEFS` ("definitions both programs share") but only the check program uses them.
  Recommended: drop (no real cost)

### Seam Conformance
No violation: review-targets reaches feature-workflow only through `rules-setting.sh services_up` and `worktree-setup.sh env`, which other modules already use; the `mode` field earns its place.
- `.agents/skills/feature-workflow/scripts/resolve-launch.sh:87` — the new per-shape `values` key is a one-row concept visible in `--requirements`; a `FORMATS` entry `"mode": "^preflight$"` does the same.
  Recommended: keep for later (small, tested, works)
- `.agents/skills/feature-workflow/scripts/resolve-launch.sh:14,129,154` — `--mode` clashes with the script's own "modes" and with tasks.md `mode` — rename the field and flag, or say in the usage text what it sets.
  Recommended: keep for later (renaming means launching.md, tests and the agent together)
- `.agents/skills/feature-workflow/scripts/rules-setting.sh:29-30,43-44` — the services_up caller list credits run-toolchain.sh with the review-targets lens and preflight; review-targets.md:46 calls rules-setting.sh itself — list the agent as its own caller.
  Recommended: fix
- `.agents/skills/feature-workflow/modules/implementation-waves.md:127` — the 3.16 relaunch gives only the task line; it never says the header carries `mode: preflight`, which selects the preflight procedure — say "with the launch header of 1.1 step 3".
  Recommended: fix (cheap; without it the procedure switch is not set)

### Documentation Conformance
Tier 1
- `.agents/skills/feature-workflow/modules/verification-setup.md:34`, `:58`, `:59`; `assets/verification-plan.md:44`; `.agents/agents/review-targets.md:236`, `:239`; `spec.md` success line — Depends on is never filled before the preflight that reads it: 1.1 step 2 does not ask for it, the template says it comes from the preflight, and the agent marks `depends` only when the cell already names something missing; so a target whose script the feature supplies becomes `not_runnable`, is "fixed" once and loses its command, and never reaches 2.5 or 3.16 — 1.1 step 2 writes each row's Depends on (or `none`) with the row; the template says only Baseline comes from the preflight; the `depends` bullet keeps the cell.
  Recommended: fix (load-bearing: the capability's dependent-target path rests on it)
- `.workflow/specs/done/00025-runnable-targets-at-setup/data-model.md:20` — Depends on still allows `T<n>`; the design log and the shipped docs refuse task ids.
  Recommended: fix (spec-folder doc; corrected at 5.4)

Doc Drift
- `README.md:121` — names the toolchain run as the one runner of `services_up`; review-targets now runs it too.
  Recommended: fix
- `assets/verification-plan.md:3`, `:11` — the template header and Targets rule line do not mention the Baseline and Depends on columns or the preflight.
  Recommended: fix
- `modules/verification-setup.md:58`, `assets/verification-plan.md:48` vs `review-targets.md:235` — Depends on lists "a command, script or service" in two places and adds "file" in the third.
  Recommended: fix
- `references/launching.md:40,68`, `scripts/resolve-launch.sh:87`, `scripts/rules-setting.sh:29`, `scripts/check-review-findings.sh:11,43` — the preflight is described at 1.1 only, not also 3.16.
  Recommended: keep for later
- `project-setup/modules/profiles.md:25`, `assets/profiles/TEMPLATE.md:34`, `assets/profiles/examples/e2e-browser.md:103`, `run-toolchain.sh:127` — `serve` is said to be used by review-targets at 4.3 only; the preflight runs it at 1.1 on the baseline.
  Recommended: keep for later
- `project-setup/modules/files.md:44`, `assets/docs/rules.md:80-82` — `services_up` described as for test and e2e only.
  Recommended: keep for later
- `README.md:39` — review-targets listed only as a Phase 4 lens.
  Recommended: keep for later

Open tasks: 0 (T1-T4 done); P1-P4 proposed.

### Commit hygiene
- `cacc148`, `a4496fa`, `4f59391`, `91589a4`, `c61e04b`, `f6950fb`, `181eb64`, `ae1bb33`, `b833f5c`, `d2ade93` — workflow-data subjects ("Spec …", "Phase 1 for …", "Tasks for …", "Workflow data for …") are not Conventional Commits (`.workflow/rules.md:145`); the step files set these subjects and main holds 327 of them.
  Recommended: keep for later (already open as work-backlog 00014-tracker-issue-spec-ids.md#B2)
- `c750b10` — `test:` type on a commit that also changes check-review-findings.sh behaviour.
  Recommended: drop (the later `3a909cb fix:` narrows it; no history rewrite)
- `909f45f` — `test:` type on a commit that also changes 1.1 and 3.16 procedure text.
  Recommended: drop (valid type; no history rewrite)

### Payload bookkeeping
No issues found (checks A and B skipped: nothing added or removed under `.agents/`; check C ran, lint/upstream-lineage 13/13).
- `upstream-lineage.json:114` — the `not_taken` reason for tech-leads-club/agent-skills says it is named in review-targets.md; no file names it, on main or here.
  Recommended: keep for later (predates this PR)

### Summary
- 2 duplicate patterns found (1 keep, 1 drop)
- 3 orphan findings (2 fix, 1 keep)
- 5 complexity issues (1 fix, 3 keep, 1 drop)
- 0 seam violations; 4 seam findings (2 fix, 2 keep)
- 2 doc mismatches (Tier 1, both fix) + 7 drift notes (3 fix, 4 keep)
- 3 findings in Commit hygiene (1 keep, already on the backlog; 2 drop)
- 1 finding in Payload bookkeeping (keep)
