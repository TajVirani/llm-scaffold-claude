## PR Quality Review

Branch `spec/00020-backlog-after-sign-off` against `origin/main` (a584f86), sign-off 5.4 after the 5.6 change request. Step 0 skipped nothing: the spec is `in-review` and its last triage outcome is `rework 2 of 5`, not `to sign-off`. The first sign-off's report is [pr-quality-r1.md](pr-quality-r1.md); items it ruled are reported here only as "still present (ruled earlier)".

### Duplicate Code

- **[MEDIUM] next-backlog-number-copies** `.agents/skills/feature-workflow/scripts/_done-backlog.sh:42` (`done_list_append_problem`, the highest `B<n>` lookup) repeats `install.sh:798-799` (`convert_backlog_items`): the same `sed ... | sort -n | tail -1` then +1. The copies have drifted: the status class is `[a-z]*` here and `[a-z-]*` there, only the new copy has the `10#` octal guard (so `install.sh:799` errors on a list whose highest line is `B08` or `B09`), and `install.sh:796` hand-types the heading the new code reads from `assets/work-backlog.md`. Suggestion: one `next_backlog_number LIST` helper with the `10#` guard used by both, the heading taken from the template. Recommended: keep for later (the fix reaches into `install.sh`, outside this change; it sits with the kept `backlog-regex-copies` item).
- **[LOW]** `tests/scripts/check-write-paths.sh:236,253` copies `backlog_line_pattern` and the heading lookup from `_done-backlog.sh`. Recommended: drop (test-side copy; the fixture check already proves the pattern).
- **[LOW]** `PLAN/decision-flow-reference.md:516` repeats the late-line commit route that now lives once in 00.26's done spec variant. Recommended: drop (the reference summarises every node by design; no check reads it).

### Orphaned Code

No new issues found. Still present (ruled earlier, dropped): unused `BC()` in `tests/scripts/check-write-paths.sh:31-32`; `abs_path` computed for every op in `backlog_proposed` (`.agents/hooks/codex-write-guard.sh:156-157`); two `local` lines in `is_spec_md` (`codex-write-guard.sh:98-102`).

### Complexity Issues

Code lines (blank and whole-line comments excluded): `check-write.sh` 294 (was 350; 6 below the 300 threshold), `_done-backlog.sh` 59, `codex-write-guard.sh` 144, `_codex-patch.sh` 109, `commit-workflow-data.sh` 54, `workflow-write-guard.sh` 59, `status-transition.sh` 359 (still over, ruled earlier, dropped; this branch adds one comment line).

- **[LOW] codex-spec-md-nesting** `.agents/hooks/codex-write-guard.sh:171-211`: the spec.md branch of the main loop now nests 4 levels (was 3). Suggestion: a `spec_md_check IDX OP PATH` helper like `backlog_proposed`, keeping `deny_json` outside any `>file` redirect. Recommended: keep for later (one level over, readable, no correctness impact).

### Seam Conformance

- **[MEDIUM] done-spec-check-args** `.agents/skills/feature-workflow/scripts/_done-backlog.sh:73` (`done_spec_list_verdict`): a shallow split, not a seam. It takes no arguments and reads eight `check-write.sh` globals (`ROOT`, `WF_SPECS`, `WF_SPECS_DONE`, `ORIGIN`, `PROPOSED`, `ABS`, `REL`, `BACKLOG_TEMPLATE`), and `check-write.sh:87-88` defines `BACKLOG_TEMPLATE` only for it. Suggestion: pass the values in (`done_spec_list_verdict "$ROOT" "$ORIGIN" "$ABS" "$REL" "$PROPOSED"`) and resolve the template path inside `_done-backlog.sh` from its own `BASH_SOURCE`, removing `check-write.sh:87-88`; the line count stays under 300. Recommended: fix.
- **[LOW]** `_done-backlog.sh:21` `frontmatter_status` is a third status reader beside the yq reads in `check-write.sh`. Recommended: drop (documented: the backlog rule runs before `require_yq`).
- **[LOW]** `_done-backlog.sh:30-31` `backlog_line_pattern` reads its regex from the template's comment line. Recommended: drop (one source of truth; fails closed).
- `codex-write-guard.sh:107,187` `is_backlog_path`: the Codex guard classifies a second path class itself. Same cause as `codex-profile-proposed`, kept for later at the first sign-off; not new.
- Checked clean: no hook reaches past the `check-write.sh` CLI; `pr-quality/SKILL.md` names nothing in feature-workflow; `codex_patch_apply` passes the deletion test; `_done-backlog.sh` sits under feature-workflow's owns glob.

### Documentation Conformance

Spec and code agree on the guard order (D6), the yq-free backlog branch, D12, D13 items 1-8, D7 and D1; ADR-0004 targets pass.

Tier 1:

- **[LOW]** `tasks/T07-late-line-docs.md:7,16` and `tasks/T02-sign-off-backlog-docs.md:7,13` still describe 5.8 holding the commit command and the old `chore(workflow)` subject; F3 and D13 item 8 superseded both, and the design log records it. Recommended: drop.
- **[LOW]** `verification-plan.md:9,26` says every done-spec deny names the append rule; a sub-agent gets the generic sub-agent deny, as data-model row 1 intends. Recommended: drop.

Doc Drift:

- **[MEDIUM] late-line-ask-wording** `.agents/skills/feature-workflow/modules/discovered-work.md:43,107` and `PLAN/decision-flow-reference.md:278,293` still say a `to ask` item is asked "at the sign-off ask (5.5) at the latest" / sign-off "asks once, at 5.5"; a late line is now ruled in chat at 5.8 (`sign-off.md:3,92,286`, `discovered-work.md:158`). Recommended: fix (add "or, found after 5.5, in chat at 5.8").
- **[LOW] codex-patch-purpose** `.agents/hooks/_codex-patch.sh:3-4` Purpose says it only lists the paths a patch touches; it also reads section bodies and applies Update hunks (its Usage block and `tests/README.md` already say so). Recommended: fix.
- **[LOW] done-backlog-source-order** `_done-backlog.sh:7` says to source it "after die, allow and deny exist"; `check-write.sh:73-75` sources it before them and says so. Recommended: fix (say they must exist before `done_spec_list_verdict` runs).
- **[LOW] tests-readme-journeys** `tests/README.md:66,107,117`: the `scripts/commit-workflow-data`, `hooks/codex-adapters` and `lint/done-folder-docs` rows leave out 00020 JRN-007, JRN-008 and JRN-009, which each suite's header lists. Recommended: fix.
- **[LOW]** `tests/lint/done-folder-docs.sh:15,130` says 00.26's done spec variant is "committed with git commit"; still true after the merge. Recommended: drop.
- **[LOW]** `PLAN/decision-flow.mermaid:171,425` has no 5.8 → backlog edge for a late line; the reference prose is right. Recommended: drop.
- **[LOW]** `CHANGELOG.md:49` has no entry for late backlog lines or `--out`. Recommended: drop (no rule requires one).

Open-task inventory: 0 open; T1-T7 all `done`.

### Commit Hygiene

- **[MEDIUM]** 19 workflow-prescribed subjects (`Spec ...`, `Phase 1 for ...`, `Tasks for ...`, `Workflow data for ...`) are not Conventional Commits. Existing line `00014-tracker-issue-spec-ids` B2 stands.
- **[LOW]** `d88b3c9` "fix: record and shellcheck the done-backlog helper" changes no behaviour (`chore`); `a81d59c` "refactor: ..." only edits comments (`docs`). Recommended: drop (rewording means rewriting a reviewed branch).
- "Claude" and "Codex" in `73ec8c7`, `c09507a`, `f23c3c3`, `56301e0` name the host adapters being changed, not authorship. Recommended: drop. No `Co-Authored-By` trailers.

### Payload Bookkeeping

No new issues found: `_done-backlog.sh` is in PROVENANCE.md, covered by the manifest's `skills/feature-workflow` line, and cites `Sources: first-party`. Still present (ruled earlier, dropped): PROVENANCE pr-quality row 1.4.0; `assetlist.md:162`; `checklist.md:236`; T3's unlisted `_codex-patch.sh`.

### Summary

- 1 duplicate pattern to keep for later, 2 dropped
- 0 new orphaned exports
- 1 complexity issue (keep for later)
- 1 seam finding to fix, 2 dropped
- 0 doc mismatches to fix (2 dropped); 4 drift notes to fix, 3 dropped
- commit-hygiene: 3 findings, all dropped or covered by 00014 B2
- payload-bookkeeping: 0 new findings
- To ask at 5.5: fix → done-spec-check-args, late-line-ask-wording, codex-patch-purpose, done-backlog-source-order, tests-readme-journeys; keep for later → next-backlog-number-copies, codex-spec-md-nesting.
