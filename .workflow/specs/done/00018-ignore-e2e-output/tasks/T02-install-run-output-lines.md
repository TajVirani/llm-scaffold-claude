# T02: Install block ignores the browser-suite run output

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** A target project installed or upgraded with `install.sh` ignores the browser-suite run output. Add `test-results/` and `playwright-report/` to `GI_ENTRIES`, so the managed `.gitignore` block carries them on a fresh install, and an upgrade re-run adds them once. Add the same two lines to this repo's own `.gitignore` block, so the block stays identical to `GI_ENTRIES` (`.workflow/rules.md` § Cross-cutting policy). The upgrade summary names the new lines as it does for any added entry. Note that the two new entries are not paths under `.workflow/`, unlike the existing ones.

**Seam:** `install.sh` run against the fresh and upgrade fixture targets in `tests/scripts/install-payload.sh`, plus that suite's comparison of this repo's `.gitignore` block with `GI_ENTRIES`.

**Acceptance criteria:**

- [ ] A fresh install's block holds `test-results/` and `playwright-report/` (JRN-005).
- [ ] An upgrade install of a target with an older block holds each line exactly once (JRN-005).
- [ ] This repo's `.gitignore` block equals `GI_ENTRIES` (JRN-005).
- [ ] `install.sh` stays shellcheck-clean and passes `check-comments.sh`.

**Predicted files:** `install.sh`, `.gitignore`

**Phase 1 tests:** `tests/scripts/install-payload.sh`

**Size:** S (2 files, about 10 changed lines).

**Mode:** afk.

**Notes:** `.gitignore` is not under any module's `owns`. The rules line ties its marker block to `GI_ENTRIES`, so this installer task carries it. Ignore only these two folders (the 2026-11-17 Assumed entry, run-output lines in the install block).
