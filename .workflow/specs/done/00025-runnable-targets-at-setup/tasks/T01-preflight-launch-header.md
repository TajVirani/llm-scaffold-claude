# T01: Preflight launch header

Index: [../tasks.md](../tasks.md) · Blocked by: None (can start immediately) · Parallel with: None

**What to build:** The main session can launch `review-targets` in preflight mode at 1.1. The launch header `task_type: review-targets`, `spec_dir`, `mode: preflight` is accepted on both hosts: `resolve-launch.sh` lists it as a second header shape for review-targets (beside the Phase 4 `{spec_dir}` shape) and checks it; `mode` is refused on every other task type; the Codex launch build takes the mode; `references/launching.md` names the Codex task name `s<NNN>_review_targets_preflight`.

**Seam:** `resolve-launch.sh`, driven through its `--requirements` output and the Agent-tool payload check, as `tests/scripts/resolve-launch.sh` does.

**Acceptance criteria:**

- [ ] `resolve-launch.sh --requirements --task-type review-targets` lists both shapes: the Phase 4 lens `{spec_dir}` and the 1.1 preflight `{spec_dir, mode}` with `mode: preflight` the only value.
- [ ] A review-targets launch with any other `mode` value, and any other task type with `mode`, is denied with a message naming the accepted shapes.
- [ ] The Codex build (`--spec-dir`, `--task-type review-targets`) can produce the preflight header, and `references/launching.md` § Task names has a row for the 1.1 preflight launch, `s<NNN>_review_targets_preflight`.
- [ ] JRN-002 (changed, harness): resolve-launch.sh with review-targets and `mode: preflight` is allowed; with implementation and `mode: preflight` it is denied.
- [ ] The rest of `tests/scripts/resolve-launch.sh` and `tests/hooks/pre-launch.sh` stay green.

**Predicted files:** `.agents/skills/feature-workflow/scripts/resolve-launch.sh`, `.agents/skills/feature-workflow/references/launching.md`

**Phase 1 tests:** `tests/scripts/resolve-launch.sh`

**Size:** S (2 files, about 60 changed lines).

**Mode:** afk.

**Notes:** `codex-pre-spawn.sh` already accepts any `s<NNN>_<name>` for a review lens, so no hook change is needed. `references/launching.md` is not counted by the workflow load budget.
