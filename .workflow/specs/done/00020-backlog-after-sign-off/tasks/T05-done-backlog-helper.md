# T05: Done-spec backlog check in its own sourced file

Index: [../tasks.md](../tasks.md) · Blocked by: None · Parallel with: None

**What to build:** move the done-spec check out of `check-write.sh` into a new sibling file `.agents/skills/feature-workflow/scripts/_done-backlog.sh` that `check-write.sh` sources, so `check-write.sh` drops under 300 code lines (D12). The moved code is `frontmatter_status`, `backlog_line_pattern`, `done_list_append_problem` (`check-write.sh:176-225`) and the done-spec branch (`:351-370`), the branch as one function called in the current shell (it calls `allow`/`deny`, which exit) after the seed rule and before the final deny. Every verdict and deny message stays as it is. Also fix the `Called by` header of `commit-workflow-data.sh` (add sign-off 5.8 and `spec-worktree.sh`) and the `tests/scripts/check-write-paths.sh:5` header ("00.26 or 5.9 only": name the done-spec case).

**Seam:** `check-write.sh --cwd --path --proposed`, driven by `tests/scripts/check-write-paths.sh` (00020 JRN-001 to JRN-004, unchanged); `commit-workflow-data.sh <spec-dir> -m`, driven by `tests/scripts/commit-workflow-data.sh` (00020 JRN-007).

**Acceptance criteria:**

- [ ] `grep -v '^[[:space:]]*$' .agents/skills/feature-workflow/scripts/check-write.sh | grep -vc '^[[:space:]]*#'` prints a number under 300.
- [ ] Every check in `tests/scripts/check-write-paths.sh`, `tests/scripts/check-write-tier-a.sh`, `tests/scripts/status-transition-tasks.sh`, `tests/lint/step-list.sh` and `tests/lint/shared-rule-homes.sh` passes unchanged (the step constants stay in `check-write.sh`).
- [ ] JRN-007 in `tests/scripts/commit-workflow-data.sh` passes.
- [ ] shellcheck `-x -P SCRIPTDIR` and `check-comments.sh` pass on `check-write.sh` and `_done-backlog.sh`, the latter also as a standalone argument.

**Predicted files:** `.agents/skills/feature-workflow/scripts/check-write.sh`, `.agents/skills/feature-workflow/scripts/_done-backlog.sh`, `.agents/skills/feature-workflow/scripts/commit-workflow-data.sh`, `tests/scripts/check-write-paths.sh`

**Phase 1 tests:** `tests/scripts/commit-workflow-data.sh`

**Size:** S (4 files, about 130 changed lines, most of them moved).

**Mode:** afk.

**Notes:** bash 3.2, `set -euo pipefail` in the caller. Follow the module audit in `codebase-map.md` § "Module audit (5.6 change request)": source with `# shellcheck source=_done-backlog.sh` through the same `cd -P "$(dirname "${BASH_SOURCE[0]}")"` path the lib uses; the sourced file has a shebang, a `# File: Sourced helper ...` header, functions only, no top-level statements and no `set` line; `done_list_append_problem` stays inside `$(...) || die`; reads of the caller's globals (`ROOT`, `WF_SPECS`, `WF_SPECS_DONE`, `ORIGIN`, `PROPOSED`, `ABS`, `REL`, `BACKLOG_TEMPLATE`) need SC2154 handled, or pass them as arguments. No comment names a decision id or `.workflow/` path outside the header block. Precedent: `.agents/hooks/_codex-patch.sh`.
