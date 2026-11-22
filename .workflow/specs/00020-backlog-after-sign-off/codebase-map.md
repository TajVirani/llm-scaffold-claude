# Codebase map: Record leftovers found after sign-off in the work backlog

Affected area: feature-workflow (`.agents/skills/feature-workflow`: `scripts/check-write.sh`, `modules/sign-off.md`, `modules/discovered-work.md`, `references/conventions.md`, `scripts/move-to-done.sh`, `scripts/status-transition.sh`, `assets/work-backlog.md`); hooks (`.agents/hooks/workflow-write-guard.sh`, `codex-write-guard.sh`); standalone-skills (`.agents/skills/pr-quality/SKILL.md`); tests (`tests`)

## Relevant code

| Item | What it does today | Source |
| --- | --- | --- |
| `check-write.sh` classification | Done folder (`specs/done/**`) is classed first, then work-backlog, then spec files; the Done-folder deny runs before the sub-agent deny. | `.agents/skills/feature-workflow/scripts/check-write.sh:210-244` |
| Backlog step constants | `BACKLOG_STEPS="00.26 5.9"` (origin spec's `.step`), `BACKLOG_SEED_STEP="0.1.4"` (newest `.step` of any spec). | `check-write.sh:75-76` |
| Backlog write rule | Sub-agents denied. Main session allowed when origin `.step` is in `BACKLOG_STEPS`, or the newest non-backlog `.step` is `0.1.4`. Origin read from `$WF_SPECS/<NNN-slug>/.step`; only `old_` names read `$WF_SPECS_DONE`. Deny message names 00.26 or 5.9. | `check-write.sh:263-292` |
| Seed rule | Allows any valid backlog list name while the newest `.step` is 0.1.4; does not check the list belongs to the seeded spec. | `check-write.sh:279-290` |
| Done folder deny | Any Write/Edit under `specs/done/**` is denied, any writer, any file. | `check-write.sh:241-244` |
| Backlog path constant | `WF_WORK_BACKLOG="$WF_SPECS/work-backlog"`; `WF_SPECS_DONE` in the same library. | `.agents/lib/workflow-paths.sh:101` |
| Workflow write guard hook | Builds the payload and calls `check-write.sh` once per path; exit 2 denies; other non-zero fails closed. | `.agents/hooks/workflow-write-guard.sh:61,76-103` |
| Codex write guard | Same `check-write.sh` call per apply_patch path. | `.agents/hooks/codex-write-guard.sh` |
| `move-to-done.sh --check` | Refuses on task records not `done`/`split-out` and on malformed backlog lines; a well-formed `[open]` line does not block. | `.agents/skills/feature-workflow/scripts/move-to-done.sh:54-71` |
| `move-to-done.sh` move | Refuses unless `status: done`; moves the folder, sets `.step` aside out of tree, rewrites path refs, commits. | `move-to-done.sh:127-151,162-172` |
| `status-transition.sh` done is terminal | `step`, `set-task`, `set-spec` and `status` all refuse when `status` is `done` (exit 2). | `.agents/skills/feature-workflow/scripts/status-transition.sh:60,239,254,367` |
| Sign-off order | 5.1, 5.2, 5.4, 5.5, then 5.3, 5.9, 5.7, 5.8. 5.4 runs `pr-quality` before the ask; 5.9 after 5.3 and before 5.7; 5.8 deletes `.step` via the move. | `.agents/skills/feature-workflow/modules/sign-off.md:3,57,172-189,227-241` |
| 5.5 ruling list | Gathers only design-log entries marked `to ask` and open lines on the spec's backlog list. | `sign-off.md:101-105`; `modules/discovered-work.md:109-113` |
| Discovered work routing | Unproven, current work, blocker, then the three stakeholder classes; `to ask` entries are asked at the next blocking ask or at 5.5 at the latest. | `modules/discovered-work.md:24-43` |
| 00.26 add line | Writes `- [open] B<n> ...` with Edit after the origin step is set; matches shelf files by concept first. | `modules/discovered-work.md:126-158` |
| 5.9 backlog rulings | Keep = 00.26 steps 2-4; drop = delete the line; start = seed a new spec then set step 5.9 again; shelf = deferred-handoff write. | `sign-off.md:172-189` |
| pr-quality Step 0 | Finds the spec branch, reads its status from `specs/<slug>` or `specs/done/<slug>` and the last `Outcome:` line; skips checks Phase 4 settled when `done`, or `in-review` with outcome ending `to sign-off`. | `.agents/skills/pr-quality/SKILL.md:87-107` |
| pr-quality base and output | Diffs against `origin/main`; names no output file, returns the report to the caller. | `pr-quality/SKILL.md:31,37,94,113,119,121,193-236` |
| Work-backlog template | One line per item: `B<n>`, kind, origin node, `Evidence:`; written only by the main session. | `.agents/skills/feature-workflow/assets/work-backlog.md:3-17` |

## Seams and interfaces

| Interface | Shape (signature, type, contract) | Callers | Source |
| --- | --- | --- | --- |
| `check-write.sh --cwd <dir> --path <file> [--agent <id>] [--proposed <file>]` | exit 0 allow; exit 2 deny (reason on stderr); exit 1 usage or environment error (treated as deny) | `workflow-write-guard.sh`, `codex-write-guard.sh`, step files on hosts without write hooks | `check-write.sh:5-8,55-58`; `workflow-write-guard.sh:61,98` |
| `status-transition.sh step <spec-dir> <node-id>` | Sets `.step`; refused when the spec is `done`; required before every guarded write. | sign-off 5.x, discovered-work 00.21-00.28, discovery 0.1.4 | `status-transition.sh:21-26,239`; `modules/sign-off.md:95,177,184` |
| `move-to-done.sh --check <spec-dir>` / `move-to-done.sh <spec-dir>` | `--check` lists open task records and malformed backlog lines (exit 1); the move runs the check, moves, rewrites paths, commits. | sign-off 5.7, 5.8 | `move-to-done.sh:9-11,54-97` |
| `.step` marker (YAML: `step`, `updated_at`, `seq`, optional `blocked_from`) | Read by `check-write.sh` and `status-transition.sh`; gitignored; the move sets it aside. | `check-write.sh:161-165,280-287`; `move-to-done.sh:146-148` |
| `wf_rewrite_set_aside` / `wf_rewrite_*` | Move and path-rewrite library with rollback. | `move-to-done.sh:141-151` | `.agents/lib/workflow-paths.sh:425-437` |
| Backlog origin resolution | List name `(old_)?NNN-slug.md`; origin `$WF_SPECS/<name>`, or `$WF_SPECS_DONE/<name>` for `old_`; any other name exits 2 | `check-write.sh` backlog block | `check-write.sh:265-274` |
| `marker_get <file> <key>` | Prints the first value of the key; empty when the file is missing | every step rule in `check-write.sh` | `check-write.sh:161-165` |
| `status-transition.sh status <dir> done --step 5.7` | Writes `status: done` and `.step` 5.7; afterwards `step`, `set-task`, `set-spec` exit 2 | sign-off 5.7 | `status-transition.sh:239,254,367,495` |
| `commit-workflow-data.sh <spec-dir> -m <msg>` | Stages the spec folder, `work-backlog/` and the rest of `.workflow/`; exit 1 off the spec branch | implementation-waves, implementation-finish | `commit-workflow-data.sh:11-24,58-60` |
| Write-guard hooks | Call `check-write.sh` once per path and decide whether to pass `--proposed`; owned by the hooks module | n/a | `check-write.sh:57-58` |

## Prior decisions

| Decision or item | What it says | Source |
| --- | --- | --- |
| CAP-011 Done folder | 5.7 `move-to-done.sh --check` refuses `done` while a backlog item is open (code accepts well-formed `[open]` lines; see Not found). | `.workflow/capabilities.md:21` |
| Retrospective 007-done-folder | The Done folder shipped as CAP-011; shelf items `sign-off-scoped-commit.md`, `launch-against-done-spec.md` written at discovery. | `.workflow/decisions/retrospectives/007-done-folder.md` |
| Pitfall: check the shelf before writing a backlog item | Two 00.26 items duplicated shelved items; `discovered-work.md` step 2 now matches by concept. | `.workflow/decisions/pitfalls.md:125-129` |
| Pitfall: `yq --front-matter=extract -i` on backlog files | Deleted two backlog bodies; partly prevented by settings deny rules. | `.workflow/decisions/pitfalls.md:131-135` |
| Retrospective 00014 | `old_` prefix renames only the Done spec and its backlog list. | `.workflow/decisions/retrospectives/00014-tracker-issue-spec-ids.md` |
| Ownership | `feature-workflow` owns `.agents/skills/feature-workflow/**`; `pr-quality` is in `standalone-skills`. | `.workflow/rules.md` § Ownership |
| ADRs | None constrains backlog, Done folder, sign-off, pr-quality, check-write or discovered work. | `.workflow/decisions/adr/` |
| Shelf: `sign-off-scoped-commit.md` | The 5.8 "commit what is left" stages untracked folders; related, not this item. | `.workflow/deferred/sign-off-scoped-commit.md` |
| Shelf: `launch-against-done-spec.md` | A launch against a Done-folder `spec_dir` is refused; related, not this item. | `.workflow/deferred/launch-against-done-spec.md` |
| Shelf: `done-spec-branch-fallback.md` | Fallback spec-branch name includes `done/`; related, not this item. | `.workflow/deferred/done-spec-branch-fallback.md` |

## Library options

Not evaluated: no external library or API involved; the change is to a bash guard, step files and their tests.

## Module audit

Owning module: feature-workflow

| Kind | Finding | Source |
| --- | --- | --- |
| reuse | The backlog block already resolves the list name to an origin folder (`old_` names to the Done folder, others denied); a done-spec case fits after the seed rule (:288-290) and before the final deny (:291). | `.agents/skills/feature-workflow/scripts/check-write.sh:264-292` |
| reuse | The well-formed line pattern exists twice, identical: the template's grep and `move-to-done.sh`'s awk. | `assets/work-backlog.md:15`; `scripts/move-to-done.sh:65` |
| reuse | Precedent for a content rule with `--proposed`: the profile rule compares old and proposed outside one section. | `check-write.sh:402-407` |
| reuse | `move-to-done.sh --check` accepts a Done-folder spec, and a well-formed `[open]` line does not block it. | `move-to-done.sh:11-17,62-69` |
| reuse | The 5.5 gather already collects every `to ask (` Discovered work entry; a 5.4 pr-quality finding logged in that shape reaches the 5.5 list unchanged; `design-log.md` is unguarded. | `modules/sign-off.md:101-106`; `references/conventions.md:32` |
| reuse | 5.4 Open items already lists waiting items with class and recommendation; "fold in" already becomes a 5.6 change request. | `sign-off.md:55,57,127` |
| reuse | The Discovered work entry shape and `Ruling:` line fit a 5.4 pr-quality finding. | `assets/design-log.md:204-213` |
| reuse | 5.9 "keep for later" already runs 00.26 steps 2-4 at step 5.9; pr-quality items need no new 5.9 route. | `sign-off.md:182`; `modules/discovered-work.md:128-155` |
| gap | For a name without `old_`, the rule reads only `$WF_SPECS/<name>/.step`; after 5.8 the spec is in `$WF_SPECS_DONE/<name>` with `.step` set aside, so it denies. The backlog branch reads no `status`. | `check-write.sh:270-276`; `move-to-done.sh:146-148` |
| gap | Between 5.7 and 5.8 the spec is in `specs/` with `status: done` and `.step` 5.7, which is not in `BACKLOG_STEPS`. | `status-transition.sh:495`; `check-write.sh:75,276` |
| gap | For a done spec the deny message says to set step 00.26 or 5.9, which `status-transition.sh` refuses. | `check-write.sh:291`; `status-transition.sh:239` |
| gap | An exactly-one-line check needs old and proposed content; `--proposed` is documented only for spec.md and profiles and the Codex note passes it only for spec.md; whether the hooks pass it for a backlog path is decided in the hooks module. | `check-write.sh:9-11,315,404`; `conventions.md:60` |
| gap | The backlog branch runs before `require_yq`; reading a done spec's `status` needs yq or a sed/awk read. | `check-write.sh:54,104-107,347` |
| gap | 00.26 cannot run for a done spec: its step calls exit 2. | `discovered-work.md:130-134,156`; `status-transition.sh:239` |
| gap | When a done spec has no list, 00.26 creates it from the template, heading included: more than one appended line. | `discovered-work.md:148` |
| gap | Discovered-work routing has no 5.x route for "current work"; 5.4's rule is "fix nothing". | `discovered-work.md:29`; `sign-off.md:57` |
| gap | No scripted commit after the merge: `commit-workflow-data.sh` refuses off the spec branch, and 5.8 deletes that branch; before the merge, an append after the move commit is not committed again. | `scripts/commit-workflow-data.sh:58-60,78-79`; `sign-off.md:217,233,274` |
| constraint | Sub-agent writes are denied before the backlog block; the new case is main session only. | `check-write.sh:256-258` |
| constraint | The guard reads `.step` and `spec.md` from the checkout holding the path; the same list can be on the spec branch (spec under `done/`) or on main before the merge (spec not under `done/`). | `check-write.sh:52-54,260-261` |
| constraint | After the move nothing writes into the spec folder, `design-log.md` included, so a leftover found at 5.8 cannot get a Discovered work entry or `Ruling:` line there. | `sign-off.md:225,241`; `discovered-work.md:3,173` |
| constraint | Line format `- [open] B<n> <kind> (<origin node>): <problem>. Evidence: <...>`; `B<n>` is the highest plus one; dropped lines are deleted. | `discovered-work.md:148-151`; `assets/work-backlog.md:8-12` |
| constraint | The allowed backlog steps are named in seven places that must stay in step. | `check-write.sh:16-21,75-76`; `conventions.md:22`; `status-transition.sh:23`; `assets/work-backlog.md:5`; `discovered-work.md:130`; `sign-off.md:180` |
| constraint | The seed rule and the 0.1.4 promotion edit must keep working; the new case comes after them. | `check-write.sh:279-290`; `modules/discovery.md:42-44` |
| constraint | The 5.4 done-when line and the report template expect the pr-quality Summary lines and a link to `artifacts/sign-off-5.4/pr-quality.md`. | `sign-off.md:67,88`; `assets/report.md:63` |

## Not found

- Backlog writes after the 5.8 move: `check-write.sh:270` reads the origin `.step` from `specs/NNN-slug`; after the move `.step` is set aside (`move-to-done.sh:146-148`) and `step` on a done spec is refused (`status-transition.sh:239`). No guarded route writes a new line to a finished spec's list, except the seed rule. Reported by retrieval.
- extract disagrees with code: CAP-011 (`.workflow/capabilities.md:21`) says 5.7 refuses `done` while a backlog item is open; `move-to-done.sh:65-68` accepts `[open]` and `[promoted]` lines; `tests/scripts/move-to-done.sh:181` asserts `--check` passes with items open; `sign-off.md:200` matches the code. Reported by retrieval.
- doc disagrees with doc: `pr-quality/SKILL.md:94-121` diffs against `origin/main`; `sign-off.md:57,247` say the main branch from `rules-setting.sh main_branch`. Reported by retrieval.
- doc disagrees with doc: `discovered-work.md` is titled 00.21–00.28 but has no 00.27 section; `references/steps.tsv:151` lists `00.27 Discovered work: backlog list`; `check-write-paths.sh:153` uses 00.27 as a deny case. Reported by retrieval.
- A guarded destination for pr-quality findings: `sign-off.md:57` says save to `artifacts/sign-off-5.4/pr-quality.md`; `pr-quality/SKILL.md` names no output file; any file under `specs/done/**` is denied. Reported by retrieval.
- Path from a 5.4 pr-quality finding to the 5.5 ruling list: `sign-off.md:57` routes findings to Known gaps and Open items; the 5.5 list reads only `to ask` entries and open backlog lines; nothing creates a `to ask` entry from a pr-quality finding. Reported by retrieval.
- Seed-rule scope: `check-write.sh:288-290` allows a write to any valid list name while the newest `.step` is 0.1.4 (tested at `tests/scripts/status-transition-tasks.sh:187`). Reported by retrieval.
- Suites covering this area: `tests/scripts/check-write-paths.sh` (backlog 143-196; Done folder 199+), `tests/scripts/status-transition-tasks.sh` (156-192), `tests/hooks/write-guards.sh` (98-102), `tests/scripts/move-to-done.sh` (156-181, 230-231), `tests/scripts/tracker-adoption.sh` (179-192), `tests/lint/stakeholder-asks-docs.sh` (140, 148-150), `tests/lint/pr-quality-docs.sh` (96-107), `tests/lint/done-folder-docs.sh`, `tests/scripts/sign-off-pr.sh`. Reported by retrieval.
