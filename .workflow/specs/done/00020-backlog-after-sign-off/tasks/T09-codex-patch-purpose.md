# T09: `_codex-patch.sh` Purpose names everything it does

Index: [../tasks.md](../tasks.md) · Blocked by: None · Parallel with: None

**What to build:** D15 item 3 (pr-quality finding `codex-patch-purpose`, [../artifacts/sign-off-5.4/pr-quality.md](../artifacts/sign-off-5.4/pr-quality.md)): the Purpose line of `.agents/hooks/_codex-patch.sh` (`:3-4`) says it only parses a patch into the list of paths it touches. It also returns a file section's body (`codex_patch_body`) and applies Update File hunks to a file (`codex_patch_apply`). Reword the Purpose so it names all three, in plain sentences that match the Usage block below it. Comment-only change.

**Seam:** none beyond the shell-scripts lint (`check-comments.sh` reads the header); `tests/hooks/codex-adapters.sh` must still pass.

**Acceptance criteria:**

- [ ] The Purpose names parsing the paths, reading a section's body and applying Update hunks.
- [ ] No code line changes (`git diff` touches comment lines only).
- [ ] The shell-scripts lint key passes on the file, and `tests/run-all.sh --suite hooks/codex-adapters` passes.

**Predicted files:** `.agents/hooks/_codex-patch.sh`

**Phase 1 tests:** none.

**Size:** S (1 file, about 3 changed lines).

**Mode:** afk.

**Notes:** keep the `Codex 0.155.1` verification note.
