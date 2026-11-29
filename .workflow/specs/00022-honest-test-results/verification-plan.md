# Verification plan: Honest test results

Spec: [spec.md](spec.md)

## End state

- [ ] CAP-NEW-honest-test-results: a passing record is not reused when this run's own, excluded or changed selectors, scoped flag, e2e flag or services_up command differ from the record's; it is reused when all match, and the reused record names reused_from, reused_tree and reused_at.
- [ ] CAP-NEW-honest-test-results: a test or e2e pass is reused across trees only when every changed path matches the profile's `reuse_inert` globs; a Markdown change outside them runs the tests.
- [ ] CAP-NEW-honest-test-results: with `test_report` declared, the test key's status is pass, empty, interrupted, expected, baseline or fail as data-model.md § TestOutcome defines, and only empty, interrupted and fail fail the run.
- [ ] CAP-NEW-honest-test-results: with no `test_report`, any nonzero test exit is `fail`; `unscoped` is never written.
- [ ] CAP-NEW-honest-test-results: 3.1 records the tests failing at impl_base_revision in artifacts/baseline/test-failures.txt, and 5.4 lists any baseline outcome as a known gap.
- [ ] CAP-NEW-honest-test-results: `tests/run-all.sh --junit <file>` writes a JUnit file with one testcase per suite run, a failure element for each failing suite, and the three profiles name it as `test_report`.
- [ ] CAP-NEW-honest-test-results: the evidence-capture suite's fixture writes only inside its own repository and the suite exits non-zero when fixture setup fails.

## Journeys

| Id | Journey | Proves | Steps | Expected outcome | Check |
| --- | --- | --- | --- | --- | --- |
| JRN-001 | Reuse refused when the selection changed | CAP-NEW-honest-test-results | 1. Fixture spec with T1 done, T2 pending owning a selector. 2. Gate run with `--exclude-unfinished --reuse` passes. 3. Mark T2 done. 4. Same gate again. | Step 4 runs the test key (no reuse); the record's selection lists no excluded selector. | `tests/scripts/run-toolchain.sh`, cases titled JRN-001 |
| JRN-002 | Reuse taken when everything matches | CAP-NEW-honest-test-results | 1. Passing run. 2. Same run, same tree and selection, with `--reuse`. | Nothing runs; record carries reused_from, reused_tree, reused_at. | `tests/scripts/run-toolchain.sh`, cases titled JRN-002 |
| JRN-003 | Cross-tree reuse only for inert paths | CAP-NEW-honest-test-results | 1. Passing run. 2. Change a .md file not in `reuse_inert`; rerun with `--reuse`. 3. Change README.md listed in `reuse_inert`; rerun. | Step 2 runs the tests; step 3 reuses them with the inert reason. | `tests/scripts/run-toolchain.sh`, cases titled JRN-003 and the no-code reuse section |
| JRN-004 | Outcomes from a JUnit report | CAP-NEW-honest-test-results | 1. Profile with `test_report`. 2. Stub test commands writing reports for: all pass; zero tests; exit 137 with no report; failures only in an unfinished task's tests; failures only in baseline ids; a new failure. | Statuses pass, empty, interrupted, expected, baseline, fail; run exit 0 only for pass, expected, baseline. | `tests/scripts/run-toolchain.sh`, cases titled JRN-004 |
| JRN-005 | No report means a failure is a failure | CAP-NEW-honest-test-results | 1. Profile without `test_report`, excluded set non-empty, no test_scoped. 2. Test command exits 1. | Status fail, run exits 1, no `unscoped`. | `tests/scripts/run-toolchain.sh` JRN-005 cases and `tests/scripts/task-breakdown.sh` no-test_scoped cases |
| JRN-006 | Baseline captured and surfaced | CAP-NEW-honest-test-results | 1. At 3.1 run the baseline capture on a fixture whose base has one failing suite. 2. Gate where that suite fails. | test-failures.txt holds the id; the gate's status is baseline and the digest names it. | `tests/scripts/run-toolchain.sh`, cases titled JRN-006 and the TERM case |
| JRN-007 | Harness writes JUnit | CAP-NEW-honest-test-results | 1. `tests/run-all.sh --suite <two fixture suites, one failing> --junit f.xml`. | f.xml parses with yq, has two testcases, one failure. | `tests/scripts/run-all-selection.sh`, cases titled JRN-007 |
| JRN-008 | Fixture stays inside itself | CAP-NEW-honest-test-results | 1. Run the evidence-capture suite from a checkout whose .git/info/exclude is watched. 2. Force a fixture setup failure. | The watched exclude file is unchanged; step 2 makes the suite exit non-zero with a setup message. | `tests/hooks/evidence-capture-fixture.sh` |
| JRN-009 | Step files name the outcomes | CAP-NEW-honest-test-results | 1. Search implementation-setup 3.1, implementation-gates, implementation-waves 3.9, sign-off 5.4. | 3.1 captures the baseline; gates treat expected and baseline as reported, not failed; 5.4 lists baseline as a known gap; no step mentions `unscoped`. | `tests/lint/honest-results-docs.sh` |

## Fixtures and oracles

| Fixture or oracle | What it provides | Source | Used by |
| --- | --- | --- | --- |
| Throwaway git repository with a spec folder, tasks.md and a profile | The run-toolchain environment the existing suite builds | `tests/scripts/run-toolchain.sh` helpers | JRN-001 to JRN-006 |
| Stub test commands | Commands that write a chosen JUnit file and exit with a chosen code | Written inline per case | JRN-004 to JRN-006 |
| Two fixture suites | One passing, one failing suite under a temp tests dir | Inline in the run-all suite | JRN-007 |
| Watched exclude file | A checksum of the caller checkout's .git/info/exclude before and after | Inline | JRN-008 |
| Document search | Strings each step file must and must not hold | A lint suite beside the existing doc lints | JRN-009 |

## Targets

Run every command in bash from the spec checkout root.

| Target | Kind | Threshold | How measured (exact command) | Source of the threshold |
| --- | --- | --- | --- | --- |
| Script lint clean | errors | exit 0; 0 shellcheck and comment findings | the `lint` key of `.workflow/profiles/shell-scripts.md`, run as written there | `.workflow/profiles/shell-scripts.md` § Toolchain |
| Test lint clean | errors | exit 0 | the `lint` key of `.workflow/profiles/test-harness.md`, run as written there | `.workflow/profiles/test-harness.md` § Toolchain |
| Doc lints clean | errors | exit 0 | `tests/run-all.sh --suite lint/frontmatter --suite lint/step-list --suite lint/symlinks --suite lint/upstream-lineage` | `.workflow/profiles/agent-docs.md` § Toolchain |
| Report classification adds little time | performance | not measured | Cannot be measured as a stable number: one yq read of a small XML file per run; JRN-004 proves the behaviour. | assumed (design-log.md) |

## Suites

| Suite | Profile key | Command (copied from the profile) | CI check | Known-bad-build evidence (1.4) |
| --- | --- | --- | --- | --- |
| Harness | `test` | `tests/run-all.sh` | none | `artifacts/phase-1-known-bad/harness.txt`, `record.md` |
| Browser | `e2e` | none: no e2e-browser profile in this repo | none | none (1.3 skipped) |
