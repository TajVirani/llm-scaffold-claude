## PR Quality Review

Review phase settled: spec 00018-ignore-e2e-output is in-review (last outcome "clean, to sign-off"); skipped Duplicate Code, Seam Conformance, Documentation Conformance and Commit hygiene.

Diff: `spec/00018-ignore-e2e-output` against `main` (`git diff main...HEAD`), `.workflow/` excluded.

### Duplicate Code
Skipped: spec 00018-ignore-e2e-output is in-review; the Phase 4 review settled this.

### Orphaned Code
No issues found.
- The renamed suite `lint/browser-suite-evidence-docs` has no stale references outside the spec folder, because `tests/run-all.sh` globs `tests/lint/*.sh`.
- Every new helper and variable in the four touched test files is used.

### Complexity Issues
- **PQ1 (low), helpers that should move:** `tests/lint/browser-suite-evidence-docs.sh:35-49` defines its own `passage()` and `sentences()`, while other lint suites already carry their own versions:
  - a heading-bounded `section()` in `size-budget-docs.sh:25`, `stakeholder-asks-docs.sh:48`, `review-escalation-docs.sh:44`, `install-matcher-docs.sh:24` and `light-path-defaults.sh:32`;
  - inline sentence splitting in `worktree-setup-docs.sh:40` and `agent-worktree-docs.sh:173`.

  Suggestion: one `section` and one `sentences` helper in `tests/lib/common.sh`. Migrating the older suites is a separate cleanup.
- **PQ2 (low), one list in three places:** `.agents/hooks/evidence-capture.sh` names its own outputs three times:
  - `:218`, the new `.gitignore` write;
  - `:221`, the re-run `rm -rf`;
  - `:28-29`, the header comment.

  An output added to only one list would be removed on re-run but not ignored, or the reverse. Suggestion: define the names once and build both lines from them, or add a comment by the `rm` saying the lists must match.
- No size issue: `evidence-capture.sh` stays under 300 code lines (230), and `install.sh`, already over, gains no code.

### Seam Conformance
Skipped: spec 00018-ignore-e2e-output is in-review; the Phase 4 review settled this.

### Documentation Conformance
Skipped: spec 00018-ignore-e2e-output is in-review; the Phase 4 review settled this.

### Commit hygiene
Skipped: spec 00018-ignore-e2e-output is in-review; the Phase 4 review settled this (`covered_by_review: true`).

### Payload bookkeeping
No findings.
- Only check C (lineage) applied: no file under `.agents/` was added, renamed or removed.
- `evidence-capture.sh:39` `Sources: first-party` is unchanged and matches `PROVENANCE.md:23`.
- `tests/lint/upstream-lineage.sh` passed 13, failed 0.
- Skipped A (PROVENANCE) and B (manifest): no asset was added or removed.

### Summary
- 0 duplicate patterns (skipped)
- 0 orphaned exports
- 2 complexity issues (PQ1, PQ2, both low)
- 0 seam violations (skipped)
- 0 doc mismatches (skipped)
- Commit hygiene: skipped (covered by review)
- Payload bookkeeping: 0 findings
