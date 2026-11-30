# T02: Sign-off and discovered-work docs for late backlog lines

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The step files tell the orchestrator how leftovers found at or after sign-off reach the backlog. 5.4 runs `pr-quality` with `--out artifacts/sign-off-5.4/pr-quality.md` and records each finding as a `to ask` Discovered work entry, class from its kind, recommendation mapped from pr-quality's `Recommended:` (fix → fold in, keep for later → keep, drop → drop), so the 5.5 list question carries it and 5.9 applies the ruling; it no longer lists each finding under Known gaps. 5.8 says a leftover kept while writing the merge request or merging is added, after the stakeholder rules keep in chat, as one well-formed `- [open]` line (origin node `5.8`) through the guard's done-spec rule; after the Done folder move its Evidence ends `kept by the stakeholder at 5.8, <date>`. 00.26 gains a done spec variant: skip both step calls, keep the concept match, write the line through the done-spec rule, and commit after the merge with `git commit -m "chore(workflow): keep B<n> for later from <NNN-slug>" -- .workflow/specs/work-backlog/<NNN-slug>.md`. The guarded-writes table and the template name the done-spec case; the template says `B<n>` is the highest number on the list plus one.

**Seam:** the step-file text read by `tests/lint/done-folder-docs.sh` ("00020 JRN-006" checks for 5.8, 00.26, conventions and the template).

**Acceptance criteria:**

- [ ] `modules/sign-off.md` § 5.4 PR quality bullet: "to ask", "--out", the recommendation mapping; "list each finding under Known gaps" is gone; 5.4's done-when line and `assets/report.md:63` stay consistent with it.
- [ ] `modules/sign-off.md` § 5.8: "one well-formed" line, "kept by the stakeholder at", the ruling in chat first (D8), the commit route before and after the move.
- [ ] `modules/discovered-work.md` § 00.26: a "done spec" variant with the `git commit` command above.
- [ ] `references/conventions.md`: the `.workflow/specs/work-backlog/**` row names the done case, and the file is no larger than before (the implementation resume load is 54,993 of 55,000 bytes; trim elsewhere in the file if needed). `tests/lint/workflow-load-size.sh` passes.
- [ ] `assets/work-backlog.md`: "highest" plus one; no "never reused"; names the done-spec case beside 00.26 and 5.9.
- [ ] `tests/lint/pr-quality-docs.sh:102-103`, which asserts "under Known gaps" in 5.4, is updated to the new routing in the same change (design-log "Discovered work: Phase 1 build notes", item 2); the "00020 JRN-006" checks in that suite for 5.4 then pass.
- [ ] `tests/run-all.sh --suite lint/done-folder-docs --suite lint/workflow-load-size --suite lint/stakeholder-asks-docs --suite lint/md-links` passes.

**Predicted files:** `.agents/skills/feature-workflow/modules/sign-off.md`, `.agents/skills/feature-workflow/modules/discovered-work.md`, `.agents/skills/feature-workflow/references/conventions.md`, `.agents/skills/feature-workflow/assets/work-backlog.md`, `.agents/skills/feature-workflow/assets/report.md`, `tests/lint/pr-quality-docs.sh`

**Phase 1 tests:** `tests/lint/done-folder-docs.sh`

**Size:** M (6 files, about 90 changed lines).

**Mode:** afk.

**Notes:** Plain voice; glossary terms (Work backlog, Discovered work, Done folder). Follow `.workflow/profiles/agent-docs.md`. The pr-quality SKILL.md change is T4's.
