---
tasks:
  - id: T1
    title: "Checker validates purpose"
    status: pending
    capability: CAP-NEW-test-purpose
    depends_on: []
    touches_core: false
    work_type: shell-scripts
    module: "feature-workflow"
    seam: "check-task-result.sh CLI on implementation.yaml result files"
    file: tasks/T01-checker-validates-purpose.md
    branch: task/00023-test-purpose-and-surface/T01-checker-validates-purpose
    predicted_files: [".agents/skills/feature-workflow/scripts/check-task-result.sh"]
    size: {files: 1, est_lines: 60, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/scripts/check-task-result.sh"]
    pr: null
  - id: T2
    title: "Plan carries purpose and surface"
    status: pending
    capability: CAP-NEW-test-purpose
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "the verification-plan template, discovery-impact 0.5.2 and task-breakdown 2.5 text, driven by tests/lint/test-purpose-plan-docs.sh"
    file: tasks/T02-plan-carries-purpose-and-surface.md
    branch: task/00023-test-purpose-and-surface/T02-plan-carries-purpose-and-surface
    predicted_files: [".agents/skills/feature-workflow/assets/verification-plan.md", ".agents/skills/feature-workflow/modules/discovery-impact.md", ".agents/skills/feature-workflow/modules/task-breakdown.md", ".agents/skills/feature-workflow/assets/task.md"]
    size: {files: 4, est_lines: 60, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/test-purpose-plan-docs.sh"]
    pr: null
  - id: T3
    title: "Purpose rules in the build steps"
    status: pending
    capability: CAP-NEW-test-purpose
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "verification-setup 1.3-1.4, implementation-finish 3.10-3.11 and implementation-waves 3.13 text, driven by tests/lint/test-purpose-rules-docs.sh"
    file: tasks/T03-purpose-rules-in-build-steps.md
    branch: task/00023-test-purpose-and-surface/T03-purpose-rules-in-build-steps
    predicted_files: [".agents/skills/feature-workflow/modules/verification-setup.md", ".agents/skills/feature-workflow/modules/implementation-finish.md", ".agents/skills/feature-workflow/modules/implementation-waves.md", ".agents/skills/feature-workflow/assets/spec.md"]
    size: {files: 4, est_lines: 160, points: M}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/test-purpose-rules-docs.sh"]
    pr: null
  - id: T4
    title: "Agents know the rules"
    status: pending
    capability: CAP-NEW-test-purpose
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "agents"
    seam: "the implementation and review-end-state agent definitions, driven by tests/lint/test-purpose-agents-docs.sh"
    file: tasks/T04-agents-know-the-rules.md
    branch: task/00023-test-purpose-and-surface/T04-agents-know-the-rules
    predicted_files: [".agents/agents/implementation.md", ".agents/agents/review-end-state.md"]
    size: {files: 2, est_lines: 30, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/test-purpose-agents-docs.sh"]
    pr: null
---

# Tasks: Test purpose and surface

Spec: [spec.md](spec.md) · Data model: [data-model.md](data-model.md) · Task files: [tasks/](tasks/)

## Waves

| Wave | Task | Title | Size | Mode | Overlaps |
| --- | --- | --- | --- | --- | --- |
| 1 | [T1](tasks/T01-checker-validates-purpose.md) | Checker validates purpose | S (1 files, ~60 lines) | afk | none |
| 1 | [T2](tasks/T02-plan-carries-purpose-and-surface.md) | Plan carries purpose and surface | S (4 files, ~60 lines) | afk | none |
| 1 | [T3](tasks/T03-purpose-rules-in-build-steps.md) | Purpose rules in the build steps | M (4 files, ~160 lines) | afk | none |
| 1 | [T4](tasks/T04-agents-know-the-rules.md) | Agents know the rules | S (2 files, ~30 lines) | afk | none |

## Dependency graph

```mermaid
graph TD
  T1
  T2
  T3
  T4
```
