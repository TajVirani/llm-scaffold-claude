---
tasks:
  - id: T1
    title: "Assumptions shown and standing"
    status: in-progress
    capability: CAP-NEW-standing-assumptions
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "references/conventions.md and assets/design-log.md, driven by tests/lint/assumptions-rule-docs.sh"
    file: tasks/T01-assumptions-shown-and-standing.md
    branch: task/00024-fewer-stakeholder-asks/T01-assumptions-shown-and-standing
    predicted_files: [".agents/skills/feature-workflow/references/conventions.md", ".agents/skills/feature-workflow/assets/design-log.md"]
    size: {files: 2, est_lines: 60, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/assumptions-rule-docs.sh"]
    pr: null
  - id: T2
    title: "Breakdown shown, not quizzed"
    status: in-progress
    capability: CAP-NEW-standing-assumptions
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "modules/task-breakdown.md 2.1-2.5 and modules/verification-setup.md 1.2, driven by tests/lint/breakdown-shown-docs.sh"
    file: tasks/T02-breakdown-shown-not-quizzed.md
    branch: task/00024-fewer-stakeholder-asks/T02-breakdown-shown-not-quizzed
    predicted_files: [".agents/skills/feature-workflow/modules/task-breakdown.md", ".agents/skills/feature-workflow/modules/verification-setup.md", "tests/lint/size-budget-docs.sh"]
    size: {files: 3, est_lines: 90, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/breakdown-shown-docs.sh"]
    pr: null
  - id: T3
    title: "One goal, one question"
    status: in-progress
    capability: CAP-NEW-standing-assumptions
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "modules/questioning-loop.md Entry and 0.3.19, driven by tests/lint/one-goal-docs.sh"
    file: tasks/T03-one-goal-one-question.md
    branch: task/00024-fewer-stakeholder-asks/T03-one-goal-one-question
    predicted_files: [".agents/skills/feature-workflow/modules/questioning-loop.md"]
    size: {files: 1, est_lines: 40, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/one-goal-docs.sh"]
    pr: null
  - id: T4
    title: "Deeper prompt rides the one question"
    status: in-progress
    capability: CAP-NEW-standing-assumptions
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "deeper-prompt"
    seam: ".agents/skills/deeper-prompt/SKILL.md, driven by tests/lint/deeper-prompt-goal-docs.sh"
    file: tasks/T04-deeper-prompt-one-question.md
    branch: task/00024-fewer-stakeholder-asks/T04-deeper-prompt-one-question
    predicted_files: [".agents/skills/deeper-prompt/SKILL.md"]
    size: {files: 1, est_lines: 20, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/deeper-prompt-goal-docs.sh"]
    pr: null
  - id: T5
    title: "No veto at sign-off or discovered work"
    status: done
    capability: CAP-NEW-standing-assumptions
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "modules/sign-off.md 5.4-5.5, modules/discovered-work.md 00.22-00.25 and assets/report.md, driven by tests/lint/signoff-assumptions-docs.sh"
    file: tasks/T05-no-veto-at-signoff.md
    branch: task/00024-fewer-stakeholder-asks/T05-no-veto-at-signoff
    predicted_files: [".agents/skills/feature-workflow/modules/sign-off.md", ".agents/skills/feature-workflow/modules/discovered-work.md", ".agents/skills/feature-workflow/assets/report.md"]
    size: {files: 3, est_lines: 60, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/signoff-assumptions-docs.sh"]
    pr: null
---

# Tasks: Fewer stakeholder asks

Spec: [spec.md](spec.md) · Data model: [data-model.md](data-model.md) · Task files: [tasks/](tasks/)

## Waves

| Wave | Task | Title | Size | Mode | Overlaps |
| --- | --- | --- | --- | --- | --- |
| 1 | [T1](tasks/T01-assumptions-shown-and-standing.md) | Assumptions shown and standing | S (2 files, ~60 lines) | afk | none |
| 1 | [T2](tasks/T02-breakdown-shown-not-quizzed.md) | Breakdown shown, not quizzed | S (3 files, ~90 lines) | afk | none |
| 1 | [T3](tasks/T03-one-goal-one-question.md) | One goal, one question | S (1 files, ~40 lines) | afk | none |
| 1 | [T4](tasks/T04-deeper-prompt-one-question.md) | Deeper prompt rides the one question | S (1 files, ~20 lines) | afk | none |
| 1 | [T5](tasks/T05-no-veto-at-signoff.md) | No veto at sign-off or discovered work | S (3 files, ~60 lines) | afk | none |

## Dependency graph

```mermaid
graph TD
  T1
  T2
  T3
  T4
  T5
```
