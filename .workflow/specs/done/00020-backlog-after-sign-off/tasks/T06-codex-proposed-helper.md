# T06: One error-checked Codex helper for proposed content

Index: [../tasks.md](../tasks.md) · Blocked by: None · Parallel with: None

**What to build:** in `.agents/hooks/codex-write-guard.sh`, one helper builds the proposed content for a spec.md Add and for a work-backlog add, replacing the two copies (`:142-144` in `backlog_proposed`, `:157-161` in the spec.md Add branch). It checks its own errors: a spec.md Add whose content cannot be built denies with a reason saying it fails closed, and a backlog add treats a failure as "no proposed content" as today. Today the spec.md Add relies on `set -e`; under bash 3.2 the EXIT trap runs while the `>"$TMP/body"` redirect is open, so the deny JSON lands in `$TMP/body` and the hook allows (JRN-008, `artifacts/phase-1-known-bad/record.md`). The deny must be written outside any stdout redirect. The spec.md Update path still finds the section body it reads through `status_keys` (`:120-122,158,162`). Also fix the `tests/hooks/codex-adapters.sh:2` header: `_codex-patch.sh` lists paths and applies hunks, not only parses.

**Seam:** the Codex hook fed apply_patch payloads by `tests/hooks/codex-adapters.sh` (00020 JRN-005, JRN-008).

**Acceptance criteria:**

- [ ] JRN-008's "spec.md Add whose content cannot be built -> deny (fail closed)" and "the deny comes from the content build, not the patch parse" pass.
- [ ] Every other check in `tests/hooks/codex-adapters.sh` and `tests/hooks/write-guards.sh` passes unchanged.
- [ ] shellcheck and the comment check from the shell-scripts profile pass.

**Predicted files:** `.agents/hooks/codex-write-guard.sh`, `tests/hooks/codex-adapters.sh`

**Phase 1 tests:** `tests/hooks/codex-adapters.sh`

**Size:** S (2 files, about 40 changed lines).

**Mode:** afk.

**Notes:** bash 3.2. A helper called from `if` or `&&` runs with `set -e` off, so every step in it needs its own `|| return 1`. The JRN-008 check makes `codex_patch_body` fail with an `awk` stub on PATH; read it before changing the helper. Module audit rows in `codebase-map.md` § "Module audit (5.6 change request)".
