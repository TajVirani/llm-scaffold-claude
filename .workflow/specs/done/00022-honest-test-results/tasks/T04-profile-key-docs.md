# T04: profile key docs

Index: [../tasks.md](../tasks.md) · Blocked by: T1 run-toolchain honest results, T3 step-file outcomes · Parallel with: None

**What to build:** project setup tells a new project about the two descriptive profile keys and the end of `unscoped`. The project-setup profile template (`assets/profiles/TEMPLATE.md`) gains commented `test_report` and `reuse_inert` lines and drops the "recorded `unscoped`" wording; `modules/profiles.md` says the same; the project-standards coverage list line that names `unscoped` is reworded to the new outcome rule.

**Seam:** template and module text, checked by grep in a negative test this task adds to `tests/lint/honest-results-docs.sh` (no file under project-setup or project-standards mentions `unscoped`).

**Acceptance criteria:**

- [ ] No file under `.agents/skills/project-setup/` or `.agents/skills/project-standards/` mentions `unscoped`.
- [ ] The template documents `test_report` (JUnit path relative to the run dir) and `reuse_inert` (globs whose changes cannot affect test or e2e).
- [ ] `lint/standards-coverage-docs` and `lint/frontmatter` still pass.

**Predicted files:** `.agents/skills/project-setup/assets/profiles/TEMPLATE.md`, `.agents/skills/project-setup/modules/profiles.md`, `.agents/skills/project-standards/assets/coverage.md`, `tests/lint/honest-results-docs.sh`

**Phase 1 tests:** None.

**Size:** S (4 files, about 25 changed lines).

**Mode:** afk.

**Notes:** Takes the project-standards line by the 1.2 discovered-work ruling (same concept, one line) though it sits in another module. `.workflow/profiles/TEMPLATE.md` is Tier A and goes to 5.3. Overlaps T3 on `tests/lint/honest-results-docs.sh`, settled by the edge after T3.
