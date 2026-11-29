---
status: exploring
origin: 00021-workflow-audit-fixes
created: 2026-11-29
branch: initiative/001-workflow-audit-fixes
merge_pr: null
slices:
  - id: S1
    title: Honest test results
    status: emitted
    questions:
      - IQ1
    depends_on: []
    spec: 00022-honest-test-results
  - id: S2
    title: Test purpose and surface
    status: emitted
    questions:
      - IQ1
    depends_on:
      - S1
    spec: 00023-test-purpose-and-surface
  - id: S3
    title: Fewer stakeholder asks
    status: emitted
    questions:
      - IQ1
    depends_on: []
    spec: 00024-fewer-stakeholder-asks
  - id: S4
    title: Runnable targets at verification setup
    status: emitted
    questions:
      - IQ1
    depends_on: []
    spec: 00025-runnable-targets-at-setup
  - id: S5
    title: Evidence tied to its run
    status: emitted
    questions:
      - IQ1
    depends_on: []
    spec: 00026-evidence-tied-to-its-run
  - id: S6
    title: Resumable close through publication
    status: emitted
    questions:
      - IQ1
    depends_on: []
    spec: 00027-resumable-close
---

# Initiative: Workflow audit fixes

## Why

The stakeholder audited the workflow against scaffold revision `a584f86`, three Athena retrospectives and 85 Athena session transcripts (`audit.md`). The workflow stays, but it asks the stakeholder to ratify routine choices, it can report test results that do not describe what ran, it finds unusable target commands only at review, it can skip PR checks and file browser evidence without proof they belong to the current code and run, and an interrupted sign-off can leave approved work unpublished. A test fixture also writes to the calling checkout and passes after setup fails. This initiative makes the workflow's evidence trustworthy and buys back stakeholder time, one spec per independent fix (audit items 1–10; item 11 runs on the `chore/trim-tests` branch; item 12 is shelved).

## Specs

| Slice | Spec |
| --- | --- |
| S1 Honest test results | [00022-honest-test-results](../../specs/00022-honest-test-results/spec.md) |
| S2 Test purpose and surface | [00023-test-purpose-and-surface](../../specs/00023-test-purpose-and-surface/spec.md) |
| S3 Fewer stakeholder asks | [00024-fewer-stakeholder-asks](../../specs/00024-fewer-stakeholder-asks/spec.md) |
| S4 Runnable targets at verification setup | [00025-runnable-targets-at-setup](../../specs/00025-runnable-targets-at-setup/spec.md) |
| S5 Evidence tied to its run | [00026-evidence-tied-to-its-run](../../specs/00026-evidence-tied-to-its-run/spec.md) |
| S6 Resumable close through publication | [00027-resumable-close](../../specs/00027-resumable-close/spec.md) |

## Links

- Questions: [questions.md](questions.md)
- Design log: [design-log.md](design-log.md)
- Codebase map: [codebase-map.md](codebase-map.md)
- Source audit: `audit.md` at revision `a584f86`
