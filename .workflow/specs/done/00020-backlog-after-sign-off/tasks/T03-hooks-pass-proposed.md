# T03: Write-guard hooks pass proposed content for backlog paths

Index: [../tasks.md](../tasks.md) · Blocked by: T1 (Done-spec append rule in the write guard) · Parallel with: None

**What to build:** `workflow-write-guard.sh` (Claude Write/Edit) and `codex-write-guard.sh` (Codex apply_patch) pass `--proposed <file holding the new content>` to `check-write.sh` for a path under `.workflow/specs/work-backlog/`, as they already do for spec.md, so the done-spec append rule can judge the change. A backlog write that cannot build the proposed content still reaches the guard without it, which denies a done-spec case.

**Seam:** the hooks fed Edit and apply_patch payloads by `tests/hooks/write-guards.sh` and `tests/hooks/codex-adapters.sh` ("00020 JRN-005").

**Acceptance criteria:**

- [ ] An Edit (Claude) and an apply_patch (Codex) that append one well-formed line to a done spec's list are allowed; one that edits a line is denied.
- [ ] Every other case in both suites still passes.
- [ ] shellcheck and the comment check from the shell-scripts profile pass.

**Predicted files:** `.agents/hooks/workflow-write-guard.sh`, `.agents/hooks/codex-write-guard.sh`

**Phase 1 tests:** `tests/hooks/write-guards.sh`, `tests/hooks/codex-adapters.sh`

**Size:** S (2 files, about 20 changed lines).

**Mode:** afk.

**Notes:** bash 3.2. Depends on T1's rule for the allow cases.
