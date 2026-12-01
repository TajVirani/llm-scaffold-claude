---
tasks:
  - id: T1
    title: "Done-task exclusion follows the branch"
    status: in-progress
    capability: CAP-018
    depends_on: []
    touches_core: false
    work_type: shell-scripts
    module: "feature-workflow"
    seam: "run-toolchain.sh CLI and the toolchain.json selection it records"
    file: tasks/T01-done-task-exclusion.md
    branch: task/00028-done-task-exclusion/T01-done-task-exclusion
    predicted_files: [".agents/skills/feature-workflow/scripts/run-toolchain.sh", "tests/scripts/run-toolchain.sh", ".agents/skills/feature-workflow/modules/implementation-gates.md", ".agents/hooks/post-implementation-audit.sh"]
    size: {files: 4, est_lines: 80, points: S}
    mode: afk
    parallel_with: []
    pr: null
---

# Tasks: Done-task exclusion

Spec: [spec.md](spec.md) · Task files: [tasks/](tasks/)

## Waves

| Wave | Task | Title | Size | Mode | Overlaps |
| --- | --- | --- | --- | --- | --- |
| 1 | [T1](tasks/T01-done-task-exclusion.md) | Done-task exclusion follows the branch | S (4 files, ~80 lines) | afk | none |

## Dependency graph

```mermaid
graph TD
  T1
```
