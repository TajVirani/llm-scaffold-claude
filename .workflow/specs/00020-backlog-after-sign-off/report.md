# Report: Record leftovers found after sign-off in the work backlog

Spec: [spec.md](spec.md) · Verification plan: [verification-plan.md](verification-plan.md) · Baseline: `31f2f0b15e6e4c5914e1c3008fd5928ac3b88268` · Head: `2d34d0d20a5c2090642d9f0a22b40d58faef1eb5`

## Summary

A `done` spec can gain one guarded backlog line, before or after the Done folder move, once the stakeholder rules keep in chat. 5.4 pr-quality findings reach the 5.5 ruling list with a recommended disposition, and every other backlog write keeps its old verdict. The 5.6 change request folded in the eight first-sign-off fixes: the done-spec check moved to `_done-backlog.sh` (`check-write.sh` now 294 code lines), one fail-closed Codex helper, and the late-line commit route documented once, in 00.26. The whole harness passes on the branch with main merged in (5065 passed, 0 failed). Most important gap: the hooks are exercised only through fixtures, and pr-quality left five small fix-recommended items for this ruling.

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-NEW-late-backlog-writes Leftovers found at or after sign-off can be kept on the work backlog | PASS | [E1], [E2], [E3] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (5.4, main merged in) | `tests/run-all.sh` | 5065 passed, 0 failed, 83 suites ran; 0 expected, 0 baseline; exit 0 | [E1] |
| CI | none | not applicable: the repo has no CI | none |

Tool audit (3.5) per task:

| Task | Result | Output |
| --- | --- | --- |
| T1 | clean (one R2 comment patched at 3.8) | [artifacts/T1/](artifacts/T1/) |
| T2 | clean (rework 1 for F1, F2) | [artifacts/T2/](artifacts/T2/) |
| T3 | clean (R1, R2 and header patched at 3.8) | [artifacts/T3/](artifacts/T3/) |
| T4 | clean | [artifacts/T4/](artifacts/T4/) |
| T5 | clean (R2, R3 patched at 3.8; rework 2 for F4, F5) | [artifacts/T5/](artifacts/T5/) |
| T6 | clean | [artifacts/T6/](artifacts/T6/) |
| T7 | clean (rework 2 for F3; R4 patched at 3.8) | [artifacts/T7/](artifacts/T7/) |

## Targets vs measured

| Target | Threshold | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- |
| Implementation resume load | at most 55,000 bytes | 54991 bytes | PASS | `bash tests/lint/workflow-load-size.sh \| grep '^implementation resume:'` | [E4] |
| New-feature start load | at most 45,000 bytes | 41390 bytes | PASS | `bash tests/lint/workflow-load-size.sh \| grep '^new-feature start:'` | [E4] |
| `check-write.sh` size | under 300 code lines | 294 code lines | PASS | `grep -v '^[[:space:]]*$' .agents/skills/feature-workflow/scripts/check-write.sh \| grep -vc '^[[:space:]]*#'` | [E4] |
| Errors | fails closed | not measured: asserted per case by JRN-003, JRN-005 and JRN-008 | not measured | none | [E4] |
| Coverage | none set | not measured: no bash line-coverage tool | not measured | none | [E4] |

## Journeys

| Journey | Result | Artifacts |
| --- | --- | --- |
| JRN-001 Keep a leftover between 5.7 and 5.8 | PASS | "00020 JRN-001" in `tests/scripts/check-write-paths.sh` [E1]; red at baseline [E3] |
| JRN-002 Keep a leftover for a Done-folder spec | PASS | "00020 JRN-002" checks [E1]; red at baseline [E3] |
| JRN-003 Anything else on a done spec's list is denied | PASS | "00020 JRN-003" checks [E1], [E3] |
| JRN-004 Existing verdicts hold | PASS | existing backlog cases in `check-write-paths`, `status-transition-tasks`, `write-guards` [E1] |
| JRN-005 Hooks pass proposed content | PASS | "00020 JRN-005" in `tests/hooks/write-guards.sh`, `tests/hooks/codex-adapters.sh` [E1]; red at baseline [E3] |
| JRN-006 Sign-off and discovered-work text | PASS | "00020 JRN-006" in `tests/lint/done-folder-docs.sh`, `tests/lint/pr-quality-docs.sh` [E1]; red at baseline [E3] |
| JRN-007 Commit a late line after the move | PASS | "00020 JRN-007" in `tests/scripts/commit-workflow-data.sh` [E1]; red under an injected fault [E3] |
| JRN-008 Codex spec.md Add fails closed | PASS | "00020 JRN-008" in `tests/hooks/codex-adapters.sh` [E1]; red at baseline (the hook allowed) [E3] |
| JRN-009 Change-request text and size | PASS | "00020 JRN-009" in `tests/lint/done-folder-docs.sh` [E1]; red at baseline [E3]; size [E4] |

Behaviour verification: the guard was exercised end to end through `check-write.sh`, both hooks fed fixture payloads, and `commit-workflow-data.sh` on a Done folder spec dir; no live Claude Code or Codex session wrote a backlog line.

## Review outcome

- Review passes: 2 cycles of 1 pass each (rework used 2 of 5) · Findings: 5 patched through rework (cycle 1: F1 low, F2 medium; cycle 2: F3 medium, F4 low, F5 low), 0 left open, 0 dismissed (design-log.md triage entries); failed lenses: none
- Follow-up review recommended: no; no verified high patch in either cycle
- PR quality (5.4): [pr-quality.md](artifacts/sign-off-5.4/pr-quality.md). Step 0 skipped nothing (last outcome `rework 2 of 5`). 1 duplicate pattern to keep for later (2 dropped); 0 new orphans; 1 complexity issue to keep for later; 1 seam finding to fix (2 dropped); 4 doc-drift notes to fix (5 doc notes dropped); commit hygiene and payload bookkeeping: nothing new. Each waits under Open items for the 5.5 ruling
- Size budget: 7 of 10 tasks, 16 of 30 changed files (budget-check.sh at 5.4) · within

## Known gaps

- Gate skipped (3.10 browser suite): no browser suite in this repo. Handoff: [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md)
- Tests already failing at the implementation base (`baseline` status): none
- The success signal's first half (a 5.4 finding kept at 5.5 becomes an open line after 5.9) is shown only once this spec's 5.9 runs (review-end-state)
- Live Codex `apply_patch` and live Claude Edit/Write payloads to a work-backlog path are exercised only through fixtures (review-end-state, review-standards)
- A post-merge commit of a late line in a target project with its own branch protections or host guards is untried (review-end-state)
- Below the lenses' reporting bar: `done_spec_list_verdict` reads eight `check-write.sh` globals (also a pr-quality fix item); the done-spec fixture copied into two hook suites; the `commit-workflow-data.sh` Usage header names only `.workflow/specs/NNN-slug` (review-standards)
- `PROVENANCE.md`'s pr-quality row still says 1.4.0 (review-standards; dropped at the first 5.5)
- The main-checkout late-line subject is not a Conventional Commit (review-standards; the class is backlog line `00014-tracker-issue-spec-ids` B2)
- Errors and coverage targets not measured

## Deferred

- [.workflow/deferred/browser-suite.md](../../deferred/browser-suite.md): no browser suite; Later requests lines added at 3.14 in both cycles.

## Open items

Waiting for the 5.5 ruling (design-log.md "Discovered work: pr-quality findings at sign-off (5.4, change request cycle)"):

- `done-spec-check-args` (convoluted): `done_spec_list_verdict` reads eight globals instead of taking arguments. Recommended: fold in
- `late-line-ask-wording` (convoluted): `discovered-work.md:43,107` and `PLAN/decision-flow-reference.md:278,293` still say 5.5 is the last ask. Recommended: fold in
- `codex-patch-purpose` (convoluted): `_codex-patch.sh` Purpose line says it only lists paths. Recommended: fold in
- `done-backlog-source-order` (convoluted): `_done-backlog.sh:7` header contradicts where `check-write.sh` sources it. Recommended: fold in
- `tests-readme-journeys` (convoluted): `tests/README.md` rows leave out JRN-007 to JRN-009. Recommended: fold in
- `next-backlog-number-copies` (out of scope): the `B<n>` lookup is repeated in `install.sh`, which errors on `B08`/`B09`. Recommended: keep for later
- `codex-spec-md-nesting` (out of scope): the Codex guard's spec.md branch nests 4 levels. Recommended: keep for later
- `pr-quality-drops-2` (out of scope): the low and historical items. Recommended: drop

Applied after this ask (5.3, 5.9, 5.7) unless folded in: P1 (`.workflow/capabilities.md`), and the first 5.5's four keep-for-later items (`shared-status-reader`, `backlog-regex-copies`, `codex-profile-proposed`, `sign-off-blocking-wording`).

## How to verify

1. Run `tests/run-all.sh --suite scripts/check-write-paths --suite scripts/commit-workflow-data --suite hooks/write-guards --suite hooks/codex-adapters --suite lint/done-folder-docs --suite lint/pr-quality-docs`.
2. Every suite passes, including the checks named "00020 JRN-00n". Then read `.agents/skills/feature-workflow/modules/discovered-work.md` § 00.26 "A done spec."

## Evidence

- [E1] `artifacts/sign-off-5.4/toolchain.txt`: `TOTAL passed=5065 failed=0 skipped=0 xfail=0 (83 suites)` on `2d34d0d` (main merged in); `toolchain.json` `tests: {ran: 83, failed: [], expected: [], baseline: []}`. Before the merge: `artifacts/gate-3.9-r2/toolchain.txt` 4981 passed, 0 failed.
- [E2] `artifacts/T1/`-`artifacts/T7/` implementation and mini-review files; `artifacts/review/pass-1/review-end-state.yaml`: 0 findings, 23 checked; `artifacts/review-cycle-1/pass-1/review-end-state.yaml`: 0 findings.
- [E3] `artifacts/phase-1-known-bad/record.md`: the first cycle's 13 new checks failed on assertions at the baseline; the change request's JRN-008 and JRN-009 checks failed at the baseline and JRN-007 under an injected `wf_norm_folder` fault.
- [E4] `artifacts/review/pass-1/review-targets.yaml` § measurements.
