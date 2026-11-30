# Data model: Honest test results

Spec: [spec.md](spec.md) · Placement: feature-workflow

## Summary

| Part | Kind | Classification | Owning module |
| --- | --- | --- | --- |
| ToolchainRecord (toolchain.json) | entity | extend | feature-workflow |
| TestOutcome (result status of the test key) | field | extend | feature-workflow |
| Reuse identity | interface | refactor | feature-workflow |
| Profile keys `test_report`, `reuse_inert` | field | create | feature-workflow (read), profiles (values) |
| BaselineFailures (`artifacts/baseline/test-failures.txt`) | entity | create | feature-workflow |
| `tests/run-all.sh --junit <file>` | interface | create | tests |

## Entities

### ToolchainRecord (extend)

The summary run-toolchain.sh writes to `artifacts/<id>/toolchain.json`.

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| selection | object {own: [str], excluded: [str], changed: [str], scoped: bool, e2e: bool, services_up: str} | yes when a test or e2e key planned | sorted lists; part of reuse identity (CAP-NEW-honest-test-results) | create |
| results[].status | enum pass, fail, skipped, empty, interrupted, expected, baseline | yes | `unscoped` no longer written; only fail, empty and interrupted count as failures; expected and baseline are reported (CAP-NEW-honest-test-results) | extend |
| results[].tests | object {ran: int, failed: [str], expected: [str], baseline: [str]} | when test_report is declared | ids from the JUnit report | create |
| reused_from, reused_tree, reused_at | str | on reuse | names the run that supplied the evidence | extend |
| status | enum pass, fail | yes | unchanged meaning: fail when any key's status counts as a failure | unchanged |

**State transitions:** none (a record is written once per run).

**Invalid states ruled out:** a reused pass whose selection differs from this run's cannot be produced: reuse compares `selection`. Still representable: a profile whose `test_report` path is wrong; the run then reports `interrupted` (no report), which fails visibly.

### TestOutcome (extend)

| Value | When | Gate effect |
| --- | --- | --- |
| pass | exit 0 and (no report or report shows ≥1 test, 0 failures) | pass |
| empty | report shows 0 tests ran | fail |
| interrupted | nonzero exit with no report, an unparseable report, or exit ≥ 128 | fail |
| expected | every failing test id is owned by an unfinished task (excluded set) | pass, listed |
| baseline | every failing id not owned by an unfinished task is in BaselineFailures | pass, listed as known gap |
| fail | any other failure, or nonzero exit without `test_report` | fail |

### BaselineFailures (create)

One test id per line: the tests failing at `impl_base_revision`, recorded at 3.1 by running the test command once in the spec checkout with the report; empty file when none or no `test_report`.

## Migrations

| # | Migration | Classification | Reversible | Depends on | Data handling |
| --- | --- | --- | --- | --- | --- |
| M1 | Readers accept records without `selection` (older records never match reuse) | extend | yes | - | old records simply miss reuse |
