# Report: Record leftovers found after sign-off in the work backlog

Spec: [spec.md](spec.md) · Verification plan: [verification-plan.md](verification-plan.md) · Baseline: `31f2f0b15e6e4c5914e1c3008fd5928ac3b88268` · Head: `3685836c0d0100c26fcaa1b0e4303b9b1bcf4ed2`

## Summary

A `done` spec can now gain one guarded backlog line (before or after the Done folder move) after the stakeholder rules keep in chat, and 5.4 pr-quality findings reach the 5.5 ruling list with a recommended disposition; every other backlog write keeps its old verdict. The whole harness passes (4961 passed, 0 failed). The most important gaps: the hooks are exercised only through fixtures, not live Claude or Codex runs, and pr-quality found eight small fix-recommended items waiting for a ruling.

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-NEW-late-backlog-writes Leftovers found at or after sign-off can be kept on the work backlog | PASS | [E1], [E2], [E3] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (3.9) | `tests/run-all.sh` | 4961 passed, 0 failed, 81 suites; exit 0 | [E1] |
| CI | none | not applicable: the repo has no CI | none |

Tool audit (3.5) per task:

| Task | Result | Output |
| --- | --- | --- |
| T1 | clean (one R2 comment patched at 3.8) | [artifacts/T1/](artifacts/T1/) |
| T2 | clean (rework 1 for F1, F2) | [artifacts/T2/](artifacts/T2/) |
| T3 | clean (R1, R2 and header patched at 3.8) | [artifacts/T3/](artifacts/T3/) |
| T4 | clean | [artifacts/T4/](artifacts/T4/) |

## Targets vs measured

| Target | Threshold | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- |
| Implementation resume load | at most 55,000 bytes | 54991 bytes | PASS | `bash tests/lint/workflow-load-size.sh \| grep '^implementation resume:'` | [E4] |
| New-feature start load | at most 45,000 bytes | 41390 bytes | PASS | `bash tests/lint/workflow-load-size.sh \| grep '^new-feature start:'` | [E4] |
| Errors | fails closed | not measured: asserted per case by JRN-003 and JRN-005 | not measured | none | [E4] |
| Coverage | none set | not measured: no bash line-coverage tool | not measured | none | [E4] |

## Journeys

| Journey | Result | Artifacts |
| --- | --- | --- |
| JRN-001 Keep a leftover between 5.7 and 5.8 | PASS | "00020 JRN-001" in `tests/scripts/check-write-paths.sh`, [E1]; red at baseline [E3] |
| JRN-002 Keep a leftover for a Done-folder spec | PASS | "00020 JRN-002" checks, [E1]; red at baseline [E3] |
| JRN-003 Anything else on a done spec's list is denied | PASS | "00020 JRN-003" checks (guards green before and after; message check red at baseline) [E1], [E3] |
| JRN-004 Existing verdicts hold | PASS | existing backlog cases in `check-write-paths`, `status-transition-tasks`, `write-guards` pass [E1] |
| JRN-005 Hooks pass proposed content | PASS | "00020 JRN-005" in `tests/hooks/write-guards.sh`, `tests/hooks/codex-adapters.sh` [E1]; red at baseline [E3] |
| JRN-006 Sign-off and discovered-work text | PASS | "00020 JRN-006" in `tests/lint/done-folder-docs.sh`, `tests/lint/pr-quality-docs.sh` [E1]; red at baseline [E3] |

Behaviour verification: the guard was exercised end to end through `check-write.sh` and both hooks fed fixture payloads; no live Claude Code or Codex session wrote a backlog line.

## Review outcome

- Review passes: 1 (rework used 1 of 5) · Findings: 2 patched through rework (F1 low, F2 medium), 0 left open, 0 dismissed (design-log.md "Triage, review pass 1"); failed lenses: none
- Follow-up review recommended: no; no verified high patch
- Size budget: 4 of 10 tasks, 12 of 30 changed files (budget-check.sh at 5.4) · within
- PR quality (5.4): [artifacts/sign-off-5.4/pr-quality.md](artifacts/sign-off-5.4/pr-quality.md). 3 duplicate patterns, 3 orphaned items, 1 complexity issue, 3 seam findings, 3 doc mismatches + 6 drift notes, 1 commit-hygiene medium (already backlog `00014` B2), payload bookkeeping clean. Its findings wait under Open items.

## Known gaps

- Gate skipped (3.10 browser suite): no browser suite in this repo. Handoff: [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md)
- Live Codex `apply_patch` and live Claude Edit/Write payloads to a work-backlog path are exercised only through fixtures (review-end-state, review-standards).
- A post-merge commit of a late line in a target project with its own host guards or branch rules is untried (review-end-state).
- A done spec's list with CRLF endings or a trailing blank line may be denied by the exact comparison; it fails closed (review-end-state).
- `PROVENANCE.md`'s pr-quality row still says 1.4.0; SKILL.md is 1.5.0 (review-standards).
- The 3.9 gate after rework and the 5.4 harness record reused the wave-2 run although tracked files changed; the whole harness was run by hand instead (design-log.md, rework close note).
- Errors and coverage targets not measured.

## Deferred

- [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md): no browser suite; a Later requests line was added at 3.14.

## Open items

Waiting for the 5.5 ruling (design-log.md "Discovered work: pr-quality findings at sign-off (5.4)"):

- `check-write-size` (convoluted): check-write.sh over 300 code lines. Recommended: fold in
- `codex-add-helper` (convoluted): duplicate Add branch in the Codex guard. Recommended: fold in
- `late-line-commit-route` (convoluted): 00.26 bypasses commit-workflow-data.sh with a wrong claim. Recommended: fold in
- `data-model-origin-node` (convoluted): data-model.md still allows origin node `done`. Recommended: fold in
- `commit-route-assumption` (convoluted): design-log Assumed entry names the wrong checkout. Recommended: fold in
- `asks-nothing-drift` (convoluted): sign-off.md:92 and PLAN docs not updated for the 5.8 ask and the done-spec append. Recommended: fold in
- `tests-readme-drift` (convoluted): tests/README.md and a suite header say "00.26 or 5.9 only". Recommended: fold in
- `late-line-subject` (convoluted): two commit-subject templates disagree. Recommended: fold in
- `shared-status-reader` (out of scope): duplicate frontmatter status reader. Recommended: keep for later
- `backlog-regex-copies` (out of scope): line regex hand-typed in move-to-done.sh and a test. Recommended: keep for later
- `codex-profile-proposed` (scope-expanding): profile Toolchain rule unchecked on Codex. Recommended: keep for later
- `sign-off-blocking-wording` (out of scope): sign-off.md:108 wording. Recommended: keep for later
- `pr-quality-drops` (out of scope): the low, pre-existing or historical items. Recommended: drop

## How to verify

1. Run `tests/run-all.sh --suite scripts/check-write-paths --suite hooks/write-guards --suite hooks/codex-adapters --suite lint/done-folder-docs --suite lint/pr-quality-docs`.
2. Every suite passes, including the checks named "00020 JRN-00n". Then read `.agents/skills/feature-workflow/modules/discovered-work.md` § 00.26 "A done spec."

## Evidence

- [E1] Whole harness by hand on the spec branch after rework 1: `TOTAL passed=4961 failed=0 skipped=0 xfail=0 (81 suites)` (design-log.md rework close note); also `artifacts/gate-3.9-w2/toolchain.txt`.
- [E2] `artifacts/T1/`-`artifacts/T4/` implementation and mini-review files; `artifacts/review/pass-1/review-end-state.yaml`: 0 findings, 14 checked.
- [E3] `artifacts/phase-1-known-bad/record.md`: the 13 new checks failed on assertions at the baseline (passed=4944 failed=13).
- [E4] `artifacts/review/pass-1/review-targets.yaml` § measurements.
