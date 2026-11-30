---
origin_spec: .workflow/initiatives/001-workflow-audit-fixes
created: 2026-11-29
---

# Agent behaviour evals

**Summary:** Score how agents actually behave under the workflow's instructions on a few real, anonymized scenarios, instead of only asserting that the instructions contain the right words.
**Mode:** HITL
**Origin:** [initiative 001-workflow-audit-fixes](../initiatives/001-workflow-audit-fixes/initiative.md), shelf request at 6.5, design-log entry 2026-11-29 Initiative round 1

## Goal

When the workflow's prompts or the model change, a small eval set shows whether agents still ask the stakeholder only when they should, prove baseline failures, and recover from an interrupted publication. Live features report blocking asks per spec, time to first relevant failure, repeated runs with identical inputs, and defects first found at final review.

## Background

Audit item 12. The doc-lint suites (for example the stakeholder-asks suite with about 100 phrase assertions) catch a missing instruction but cannot tell whether an agent reading it interrupts the stakeholder unnecessarily. Shelved because the scenarios need anonymized Athena transcripts and repeated live model runs, which this repository cannot hold or run in its bash harness; the other audit fixes do not depend on it.

**Current behaviour:** instruction text is checked by phrase lints only; no scenario runs an agent.

**Desired behaviour:** a handful of scenarios (routine test ownership the agent should decide, ambiguous product behaviour it should ask about, a baseline failure it should prove, a publication interruption it should recover from) are run on prompt or model change and scored for both unnecessary interruptions and missed decisions.

## Constraints

- Scenario data is anonymized before it enters any repository.
- `tests/run-all.sh` stays a fast, offline bash gate (ADR-0001); live model runs sit outside it.

## Decisions already made

- Shelved, not built in the audit initiative (design-log D5 in [.workflow/initiatives/001-workflow-audit-fixes/design-log.md](../initiatives/001-workflow-audit-fixes/design-log.md)).

## Evidence

- `audit.md` item 12, at the repo root as of commit `a584f86`.
- Phrase lint at `tests/lint/stakeholder-asks-docs.sh:79` as of commit `a584f86`.

## Acceptance criteria

- [ ] At least four anonymized scenarios exist, one per behaviour named above.
- [ ] One command runs them against a chosen model and prints a score for unnecessary interruptions and one for missed decisions.
- [ ] The per-spec live metrics above are recorded for at least one live feature.

## Out of scope

- The doc lints themselves (kept or trimmed separately).
- Changing the instructions the evals measure.
