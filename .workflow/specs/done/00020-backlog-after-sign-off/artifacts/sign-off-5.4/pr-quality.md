## PR Quality Review

Branch `spec/00020-backlog-after-sign-off`, sign-off 5.4 after the second 5.6 change request. Agents read the branch's own change against `7f8e3f8` (local main when it was merged in), since the diff against `origin/main` (`a584f86`) also carries spec 00022. Earlier reports: [pr-quality-r1.md](pr-quality-r1.md), [pr-quality-r2.md](pr-quality-r2.md); items they ruled are reported here only as "still present (ruled earlier)".

Review phase settled: spec 00020-backlog-after-sign-off is in-review, last triage outcome `clean, to sign-off`; skipped Duplicate Code, Seam Conformance, Documentation Conformance and Commit Hygiene.

### Duplicate Code

Skipped: spec 00020-backlog-after-sign-off is in-review; the Phase 4 review settled this.

### Orphaned Code

- `.agents/skills/feature-workflow/scripts/_done-backlog.sh:15-18` (functions at :24, :33, :40) — `frontmatter_status`, `backlog_line_pattern` and `done_list_append_problem` are listed in the Usage header as entry points, but only `done_spec_list_verdict` calls them and no test does — group them in the header as internal helpers, or leave them.
  Recommended: drop (shell has no private functions; each has one live caller and documenting them is harmless)

The T8 refactor left nothing behind: no `BACKLOG_TEMPLATE` reference remains, `check-write.sh:301` passes all five arguments, and every function in `_done-backlog.sh`, `_codex-patch.sh` and the new `codex-write-guard.sh` helpers has a caller. Still present (ruled earlier, dropped): unused `BC()` in `tests/scripts/check-write-paths.sh:31-32`; `abs_path` computed for every op in `backlog_proposed` (`codex-write-guard.sh:157`); two `local` lines in `is_spec_md` (`codex-write-guard.sh:98,100`).

### Complexity Issues

No new issues found. Code lines (blank and whole-line comments excluded): `check-write.sh` 293 (291 at `7f8e3f8`), `_done-backlog.sh` 62, `codex-write-guard.sh` 144, `_codex-patch.sh` 109, `workflow-write-guard.sh` 59, `commit-workflow-data.sh` 54. Still present (ruled earlier): `status-transition.sh` 359 code lines (dropped); `codex-write-guard.sh:174-189` spec.md branch nests 4 levels (`codex-spec-md-nesting`, kept for later).

### Seam Conformance

Skipped: spec 00020-backlog-after-sign-off is in-review; the Phase 4 review settled this.

### Documentation Conformance

Skipped: spec 00020-backlog-after-sign-off is in-review; the Phase 4 review settled this.

### Commit Hygiene

Skipped: spec 00020-backlog-after-sign-off is in-review; the Phase 4 review settled this.

### Payload Bookkeeping

No new issues found. Groups run: A (PROVENANCE), B (Manifest), C (Lineage); none skipped. `_done-backlog.sh` is in `PROVENANCE.md`, shipped through the manifest's `skills/feature-workflow` line, and cites `Sources: first-party`; `tests/lint/upstream-lineage.sh` passed 13/0. Still present (ruled earlier): PROVENANCE pr-quality row 1.4.0; `assetlist.md:162`; `checklist.md:236`; T3's unlisted `_codex-patch.sh`.

### Summary

- 0 duplicate patterns (skipped: settled by the review)
- 1 orphan note (drop), 0 new orphaned exports
- 0 complexity issues
- 0 seam violations (skipped: settled by the review)
- 0 doc mismatches (skipped: settled by the review)
- commit-hygiene: skipped (covered by the review)
- payload-bookkeeping: 0 new findings
- To ask at 5.5: drop → done-backlog-helper-usage.
