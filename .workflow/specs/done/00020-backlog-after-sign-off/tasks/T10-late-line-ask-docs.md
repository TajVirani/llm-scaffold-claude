# T10: Late-line ask wording and the journey rows

Index: [../tasks.md](../tasks.md) · Blocked by: T7 (done) · Parallel with: None

**What to build:** D15 items 2 and 5 (pr-quality findings `late-line-ask-wording` and `tests-readme-journeys`, [../artifacts/sign-off-5.4/pr-quality.md](../artifacts/sign-off-5.4/pr-quality.md)):

- `.agents/skills/feature-workflow/modules/discovered-work.md:43` (the "For the stakeholder" row) and `:107` (the 00.25 paragraph): a `to ask` item is asked at the next blocking ask, or at the sign-off ask (5.5) at the latest; add that an item found after 5.5 is ruled in chat at 5.8 (a late line, as the 00.26 done spec variant and `sign-off.md` 5.8 already say).
- `PLAN/decision-flow-reference.md:278` ("sign-off asks once, at 5.5") and `:293` (the `to ask` path): say the same, short.
- `tests/README.md`: the rows for `scripts/commit-workflow-data`, `hooks/codex-adapters` and `lint/done-folder-docs` name 00020 JRN-007, JRN-008 and JRN-009 respectively, as each suite's own header lists them (read the headers for the wording).

**Seam:** step-file text read by `tests/lint/done-folder-docs.sh` (00020 JRN-006, JRN-009).

**Acceptance criteria:**

- [ ] `discovered-work.md:43,107` and `PLAN/decision-flow-reference.md:278,293` each say a `to ask` item found after 5.5 is ruled in chat at 5.8.
- [ ] The three `tests/README.md` rows name 00020 JRN-007, JRN-008 and JRN-009.
- [ ] The doc lints still pass: `done-folder-docs`, `stakeholder-asks-docs`, `review-escalation-docs`, `step-list`; and the ADR-0004 load budgets (`bash tests/lint/workflow-load-size.sh`).

**Predicted files:** `.agents/skills/feature-workflow/modules/discovered-work.md`, `PLAN/decision-flow-reference.md`, `tests/README.md`

**Phase 1 tests:** none.

**Size:** S (3 files, about 10 changed lines).

**Mode:** afk.

**Notes:** plain sentences, glossary terms (`.workflow/GLOSSARY.md`). Do not add "AskUserQuestion" anywhere; 5.8 rules a late line in chat, not through a sign-off ask.
