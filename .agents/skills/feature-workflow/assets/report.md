<!--
File: Template for .workflow/specs/NNN-slug/report.md: the 5.4 results report. No frontmatter.
Written by modules/sign-off.md at 5.4; read by the stakeholder at 5.5 and by the `retrospective` skill at 5.7.
A light-path spec with one task writes the five-line short form in modules/sign-off.md (5.4) instead of this template.

Rules:
  - Nothing is claimed that has not been verified (design rule 12). Every PASS links evidence: a file under artifacts/, a CI run, or command output pasted from the run.
  - Report real numbers. A target that was not measured says "not measured" and why, never an estimate.
  - A skipped gate is a gap, never a pass. Light-path suite gaps (3.14) are listed under Known gaps even when everything else passed.
  - Evidence references: [E1], [E2], ... numbered in order of first use, each resolving to a path, URL or pasted output in the Evidence section.
  - Delete this comment in the finished file. Write "None." in a section with nothing to report rather than deleting it.
-->

# Report: <feature title>

Spec: [spec.md](spec.md) · Verification plan: [verification-plan.md](verification-plan.md) · Baseline: `<baseline_revision>` · Head: `<sha>`

## Summary

<Two or three sentences: what shipped, the overall result, and the most important gap. No claim here that the sections below do not back.>

## Capabilities

| Capability | Result | Evidence |
| --- | --- | --- |
| CAP-### <name> | PASS / FAIL / BLOCKED / not verified | [E<n>] |

## Tests and CI

| Suite | Command | Result | Evidence |
| --- | --- | --- | --- |
| Unit and integration (3.9) | `<command>` | <passed / failed / total, from the `tests` detail of toolchain.json when present, plus any expected and baseline counts; exit code> | [E<n>] |
| CI | <pipeline name> | <green / red> | [E<n>] <run URL> |

Tool audit (3.5) per task:

| Task | Result | Output |
| --- | --- | --- |
| T<n> | clean | [artifacts/T<n>/](artifacts/T<n>/) |

## Targets vs measured

<!-- One row per target in verification-plan.md "Targets". Baseline and Command from that row; the rest from review-targets (4.3). -->

| Target | Threshold | Baseline | Measured | Result | Command | Raw output |
| --- | --- | --- | --- | --- | --- | --- |
| <target> | <threshold> | <value, or n/a (<why>)> | <number with unit, or "not measured: <reason>"> | PASS / FAIL / not measured | `<command>` | [E<n>] |

## Journeys

<!-- One row per journey in the spec verification plan. Result: the journey outcome in the run evidence index. Evidence: its folder path as plain text, never a link, because that evidence is gitignored. -->

| Journey | Result | Evidence (local path) |
| --- | --- | --- |
| JRN-001 <name> | PASS / FAIL / not exercised | `artifacts/<run>/JRN-001/` |

The browser-suite evidence (screenshots, traces, console and network logs) is gitignored and never committed: it stays in the spec checkout only.

Behaviour verification: <what was exercised end to end against the running build and what was observed, or "Runtime behaviour was not exercised: <reason>.">

## Review outcome

- Review passes: <n> (rework ceiling 5) · Findings: <n> patched, <n> left open as known gaps, <n> dismissed with reason (see design-log.md triage entries)
- Follow-up review recommended: <yes / no, with the reason>
- PR quality (5.4): <the Summary lines of the pr-quality report, or the checks Step 0 skipped>; each finding waits under Open items for the 5.5 ruling · [pr-quality.md](artifacts/sign-off-5.4/pr-quality.md)
- Size budget: <tasks> of <max_tasks> tasks, <changed_files> of <max_changed_files> changed files (budget-check.sh at 5.4) · <within | over: first logged at 3.15 in design-log.md>

## Known gaps

- <Gate skipped or check not run>: <reason>. Handoff: [.workflow/deferred/<slug>.md](../../deferred/<slug>.md)
- Tests already failing at the implementation base (`baseline` status): <test ids from toolchain.json `tests.baseline`>

## Assumptions

<!-- One line per Assumed entry in the spec's design log, in log order. The stakeholder reads this section at sign-off; no question asks them to keep the assumptions. -->

- <the question, in a phrase>: <the answer taken>. Why safe to assume: <the reason from the entry>

## Deferred

- [.workflow/deferred/<slug>.md](../../deferred/<slug>.md): <one line> (<severity if a review finding>)

## How to verify

1. <command or action the stakeholder can run>
2. <expected result>

## Evidence

- [E1] <path under artifacts/, CI run URL, or command with its pasted output>
