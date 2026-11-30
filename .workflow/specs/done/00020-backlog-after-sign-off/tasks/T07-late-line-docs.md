# T07: Late-line commit route and wording in the step files

Index: [../tasks.md](../tasks.md) · Blocked by: None · Parallel with: None

**What to build:** the docs side of D13 items 3, 6, 7 and 8:

- `modules/discovered-work.md` 00.26 done-spec variant (`:158-163`) and `modules/sign-off.md` 5.8 (`:288-289`): until the merge, a late line is committed in the spec checkout with `.agents/skills/feature-workflow/scripts/commit-workflow-data.sh <spec-dir> -m "Workflow data for NNN-slug: keep B<n> for later" --cwd <spec checkout>` (it accepts `.workflow/specs/done/NNN-slug`); after the merge, in the main checkout with `git commit`. Drop the claim that it "can no longer name the spec folder" and the `chore(workflow): keep B<n> for later` subject. Say "until the merge" means until the spec branch is merged (the script checks the branch name only).
- `sign-off.md:3` and `:92`: sign-off asks once at 5.5, and a late line found after it is ruled in chat (name "late line" and "chat" in both paragraphs).
- `PLAN/decision-flow-reference.md:42,117,489`: name the late-line ruling after 5.5 and the 5.8 / done-spec backlog writes beside 00.26, 5.9 and 0.1.4.
- `tests/README.md:58` (name the done-spec case beside "00.26 or 5.9 only") and `:102` (`_codex-patch.sh` lists paths and applies hunks, not only parses).

**Seam:** step-file text read by `tests/lint/done-folder-docs.sh` (00020 JRN-006, JRN-009).

**Acceptance criteria:**

- [ ] All seven JRN-009 checks in `tests/lint/done-folder-docs.sh` pass: in 00.26 (after the `**A done spec` paragraph) and in 5.8, one line holds `commit-workflow-data.sh`, `--cwd` and `keep B<n> for later`; both files hold `Workflow data for NNN-slug: keep B<n> for later` and neither holds `chore(workflow): keep B<n> for later`; 00.26 no longer says "can no longer name the spec folder"; sign-off.md's opening paragraph and 5.5's first paragraph each contain "late line" and "chat".
- [ ] The doc lints listed in `codebase-map.md` § "Module audit (5.6 change request)" still pass: `done-folder-docs`, `stakeholder-asks-docs`, `review-escalation-docs`, `step-list` (bold `**<id>` and every named path in `PLAN/decision-flow-reference.md`).
- [ ] The ADR-0004 load budgets in `verification-plan.md` § Targets still pass (`bash tests/lint/workflow-load-size.sh`).

**Predicted files:** `.agents/skills/feature-workflow/modules/discovered-work.md`, `.agents/skills/feature-workflow/modules/sign-off.md`, `PLAN/decision-flow-reference.md`, `tests/README.md`

**Phase 1 tests:** `tests/lint/done-folder-docs.sh`

**Size:** S (4 files, about 60 changed lines).

**Mode:** afk.

**Notes:** plain sentences, glossary terms (`.workflow/GLOSSARY.md`). The 5.8 text must not contain "AskUserQuestion", `ask the stakeholder` or `ask the 5.5`; steps 5.1-5.7 together keep exactly one "AskUserQuestion".
