## PR Quality Review

Spec 00020-backlog-after-sign-off is `in-review` with last outcome "rework 1 of 5", so Step 0 skipped nothing. Branch `spec/00020-backlog-after-sign-off` against `origin/main`.

### Duplicate Code

- [MEDIUM] `.agents/skills/feature-workflow/scripts/check-write.sh:176-183` `frontmatter_status` duplicates `.agents/hooks/session-start-resume.sh:130-136` `raw_status`; they differ on `status: done#x`. Move one `wf_frontmatter_status` into `.agents/lib/workflow-paths.sh`.
  Recommended: keep for later (touches the shared lib and a hook this diff does not change)
- [LOW] `.agents/hooks/codex-write-guard.sh:144` (backlog Add branch) repeats the spec.md Add branch at :157-161; only the new one checks errors. Add an `added_content IDX` helper used by both.
  Recommended: fix (small; one copy is code this diff adds)
- [LOW] The work-backlog line regex is still hand-typed in `.agents/skills/feature-workflow/scripts/move-to-done.sh:65` and `tests/scripts/install-workflow-data.sh:38` while `check-write.sh` now reads it from the template.
  Recommended: keep for later (pre-existing copies in files this diff does not touch)
- Test-side mirror at `tests/scripts/check-write-paths.sh:252`; `is_backlog_path` overlap with `check-write.sh:270`; shared done-spec test fixtures. Recommended: drop (intentional or test setup)

### Orphaned Code

- [LOW] `tests/scripts/check-write-paths.sh:30-31` `BC()` defined and exported, never called (pre-existing). Recommended: drop (shared preamble, harmless)
- [LOW] `.agents/hooks/codex-write-guard.sh:140-141` `abs_path` computed for every op, read only in the update branch. Recommended: drop (cheap, behaviour correct)
- [LOW] `.agents/hooks/codex-write-guard.sh:97-100` `is_spec_md` keeps two `local` lines and builds `specs_re` before the backlog early return. Recommended: drop (cosmetic)

### Complexity Issues

- [File Size] `.agents/skills/feature-workflow/scripts/check-write.sh` grew from 291 to 350 code lines (threshold 300): helpers at :176-225 and the done-spec branch at :351-371. Move the helpers to `.agents/lib/backlog-list.sh` and wrap the branch in one function.
  Recommended: fix (only moves code this diff adds; the file was under the threshold before)
- `status-transition.sh` at 359 code lines (the diff adds one comment). Recommended: drop (already over before this diff)
- `_codex-patch.sh:89-141` 50-line awk program, nesting under threshold. Recommended: drop

### Seam Conformance

- [SEAM] `check-write.sh:178` `frontmatter_status` repeats `session-start-resume.sh:132` `raw_status` (same as the duplicate finding). Recommended: keep for later
- [SEAM] `.agents/hooks/codex-write-guard.sh:105-119, 139-151, 166-167` classifies paths itself to decide which get `--proposed`; `check-write.sh:484` then allows any profile edit at 3.3-3.5 on Codex because no `--proposed` arrives, so the "only `## Toolchain` may change" rule is never checked on Codex (pre-existing gap). Build proposed content for every Add and unmoved Update with `codex_patch_apply` and let `check-write.sh` judge all paths.
  Recommended: keep for later (changes how spec.md and profile edits are judged on Codex; needs its own decision and tests)
- [SEAM] `.agents/skills/feature-workflow/modules/discovered-work.md:158-163` (cited at `sign-off.md:289`) commits the late line with plain `git add`/`git commit`, saying `commit-workflow-data.sh` "can no longer name the spec folder"; it accepts `.workflow/specs/done/NNN-slug` and works while the spec branch is unmerged. Use the script until the merge.
  Recommended: fix (doc text this diff adds; removes a seam bypass and a wrong claim)
- Template comment as hidden interface (`check-write.sh:186-189` reads the line check from `assets/work-backlog.md`'s comment): noted, not flagged (inside one module).

### Documentation Conformance

Tier 1:
- [DOC-MISMATCH] `.workflow/specs/done/00020-backlog-after-sign-off/data-model.md:52` (and :11) still allows origin node `done`; the shipped docs use `5.8` only (design-log "Phase 1 build notes"). Recommended: fix
- [DOC-MISMATCH] `design-log.md:74` "Assumed: committing a late line" says after the move the line is committed on the main checkout's branch; the module commits in the spec checkout until the merge, which is right. Recommended: fix (one superseding design-log line)
- [DOC-MISMATCH] T3's `predicted_files` and `data-model.md:10` omit `.agents/hooks/_codex-patch.sh` (`codex_patch_apply`). Recommended: drop (internal helper; recorded in artifacts and the review Gaps line)

Doc Drift:
- `sign-off.md:92` "Every step after this one applies the answers and asks nothing" (5.8 now asks about a late leftover). Recommended: fix
- `PLAN/decision-flow-reference.md:489` same claim; `:42` and `:117` list backlog writes at 00.26, 5.9 and 0.1.4 only. Recommended: fix
- `tests/README.md:58` and `tests/scripts/check-write-paths.sh:5` say "00.26 or 5.9 only"; `tests/README.md:98` calls `_codex-patch.sh` only a parser. Recommended: fix
- `sign-off.md:108` "the pr-quality result (its blocking findings ...)" matches no pr-quality field. Recommended: keep for later
- `assetlist.md:162`, `checklist.md:236`, `.workflow/GLOSSARY.md:202`, `check-write.sh:333` deny message. Recommended: drop (historical records, or still true in substance)

Open-task inventory: 0 open (T1-T4 done).

### Commit Hygiene

- [MEDIUM] Eleven workflow-prescribed subjects ("Spec …", "Phase 1 for …", "Tasks for …", "Workflow data for …") are not Conventional Commits; the templates live in `spec-worktree.sh:132`, `verification-setup.md:176`, `task-breakdown.md:127`, `implementation-waves.md:72,130`, `implementation-finish.md:30`. Recommended: keep for later (already on the work backlog as `00014-tracker-issue-spec-ids.md` B2)
- [LOW] `73ec8c7` body says "The Claude guard …" (names the Claude Code hook, not authorship). Recommended: drop
- `sign-off.md:288` prescribes `Workflow data for NNN-slug: keep B<n> for later` while `discovered-work.md:162` prescribes `chore(workflow): keep B<n> for later from <NNN-slug>`. Recommended: fix

### Payload Bookkeeping

No issues found (PROVENANCE and Manifest skipped: nothing added, vendored or removed under `.agents/`; Lineage: no new `Sources:` lines; `lint/upstream-lineage` 13/13).

### Summary

- 3 duplicate patterns found (1 fix, 2 keep for later)
- 3 orphaned items found (all drop)
- 1 complexity issue found (fix)
- 3 seam findings (1 fix, 2 keep for later; one shared with duplicates)
- 3 doc mismatches (+ 6 drift notes): 5 fix, 1 keep for later, rest drop
- commit hygiene: 1 medium (already on the backlog), 1 low drop, 1 fix
- payload bookkeeping: 0 findings
