# T08: Done-spec check takes its inputs as arguments

Index: [../tasks.md](../tasks.md) · Blocked by: T5 (done) · Parallel with: None

**What to build:** D15 items 1 and 4 (pr-quality findings `done-spec-check-args` and `done-backlog-source-order`, [../artifacts/sign-off-5.4/pr-quality.md](../artifacts/sign-off-5.4/pr-quality.md)):

- `.agents/skills/feature-workflow/scripts/_done-backlog.sh`: `done_spec_list_verdict ROOT ORIGIN ABS REL PROPOSED` takes the five values as arguments instead of reading `check-write.sh`'s globals. It resolves `assets/work-backlog.md` itself from its own `BASH_SOURCE` (as `check-write.sh:88` does today), so no `BACKLOG_TEMPLATE` global is read. `backlog_line_pattern` and the error messages that name the template use that path (pass it in, or resolve it the same way). `WF_SPECS` and `WF_SPECS_DONE` still come from `.agents/lib/workflow-paths.sh`, which `check-write.sh` sources first; the Usage header says so.
- The Usage header (`:7-11`): replace "source it from check-write.sh after die, allow and deny exist" with: source it from `check-write.sh`; `die`, `allow` and `deny` must exist before `done_spec_list_verdict` runs. Update the globals list to the arguments and the two `WF_` paths.
- `.agents/skills/feature-workflow/scripts/check-write.sh`: call `done_spec_list_verdict "$ROOT" "$ORIGIN" "$ABS" "$REL" "$PROPOSED"` (`:303`); remove the `BACKLOG_TEMPLATE` comment and assignment (`:87-88`). Nothing else changes.

**Seam:** `check-write.sh --cwd --path --proposed`, driven by `tests/scripts/check-write-paths.sh` (00020 JRN-001 to JRN-004, unchanged).

**Acceptance criteria:**

- [ ] `tests/run-all.sh --suite scripts/check-write-paths` passes with every verdict as before, and the suite's shellcheck over `_done-backlog.sh` is clean.
- [ ] `grep -n BACKLOG_TEMPLATE .agents/skills/feature-workflow/scripts/` prints nothing; `done_spec_list_verdict` reads none of `ROOT`, `ORIGIN`, `ABS`, `REL`, `PROPOSED` as a global.
- [ ] `check-write.sh` stays under 300 code lines, counted as `.agents/skills/pr-quality/modules/complexity-analysis.md:12-13` says (blank and whole-line comment lines excluded).
- [ ] The shell-scripts lint key passes (shellcheck `-x -P SCRIPTDIR` and `check-comments.sh` on both files).

**Predicted files:** `.agents/skills/feature-workflow/scripts/_done-backlog.sh`, `.agents/skills/feature-workflow/scripts/check-write.sh`

**Phase 1 tests:** none (tests in the existing suite).

**Size:** S (2 files, about 30 changed lines).

**Mode:** afk.

**Notes:** a pure refactor: no verdict, message or exit code changes. Keep the helper in the current shell (it exits through `allow`, `deny`, `die`), never in `$(...)`.
