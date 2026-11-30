# T01: Done-spec append rule in the write guard

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** For a work-backlog list whose origin spec is `done` (still in `.workflow/specs/<name>/` with `.step` 5.7, or moved to `.workflow/specs/done/<name>/` with no `.step`), `check-write.sh` allows one main-session write: the proposed list equals the current list plus exactly one appended line that matches the template's line pattern with `B<n>` one above the highest on the list; or, when no list exists, the proposed content is the template's first line with `<NNN-slug>` filled in, a blank line, then one `- [open] B1 ...` line. Anything else for a done spec denies, and the final deny message for a done spec names this append rule instead of telling the caller to set 00.26 or 5.9. Every verdict the guard gives today is unchanged.

**Seam:** `check-write.sh --cwd <repo> --path <list> [--agent <id>] [--proposed <file>]`, driven by `tests/scripts/check-write-paths.sh` ("00020 JRN-001" to "JRN-003").

**Acceptance criteria:**

- [ ] The new case is checked last in the backlog branch: after the sub-agent deny, the list-name check, the 00.26/5.9 origin-step rule and the 0.1.4 seed rule (data-model.md § Backlog write rule, rows 1-6).
- [ ] The origin spec's `status:` is read from `spec.md` frontmatter with sed or awk (no yq; the branch keeps running before `require_yq`), at `$WF_SPECS/<name>/spec.md` then `$WF_SPECS_DONE/<name>/spec.md`, in the checkout that holds the path.
- [ ] With no `--proposed`, a done-spec write denies (fails closed).
- [ ] The line pattern is the one in `assets/work-backlog.md:15` (read it or share one copy; do not write a third diverging copy). Origin node `5.8` passes it.
- [ ] The `check-write.sh` header and constants comment and the `status-transition.sh` header comment that name the allowed backlog steps also name the done-spec append case.
- [ ] "00020 JRN-001", "JRN-002", "JRN-003" (all, guards included) pass, and every other case in `tests/scripts/check-write-paths.sh`, `tests/scripts/status-transition-tasks.sh` and `tests/scripts/tracker-adoption.sh` still passes.
- [ ] shellcheck and the comment check from the shell-scripts profile pass.

**Predicted files:** `.agents/skills/feature-workflow/scripts/check-write.sh`, `.agents/skills/feature-workflow/scripts/status-transition.sh`

**Phase 1 tests:** `tests/scripts/check-write-paths.sh`

**Size:** M (2 files, about 80 changed lines).

**Mode:** afk.

**Notes:** bash 3.2. A created list is what 00.26 creates (design-log "Discovered work: Phase 1 build notes", item 3).
