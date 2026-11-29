---
tasks:
  - id: T1
    title: "run-toolchain honest results"
    status: done
    capability: CAP-018
    depends_on: []
    touches_core: false
    work_type: shell-scripts
    module: "feature-workflow"
    seam: "run-toolchain.sh CLI and the toolchain.json it writes"
    file: tasks/T01-run-toolchain-honest-results.md
    branch: task/00022-honest-test-results/T01-run-toolchain-honest-results
    predicted_files: [".agents/skills/feature-workflow/scripts/run-toolchain.sh"]
    size: {files: 1, est_lines: 350, points: M}
    mode: afk
    parallel_with: []
    tests: ["tests/scripts/run-toolchain.sh", "tests/scripts/task-breakdown.sh"]
    pr: null
  - id: T2
    title: "run-all --junit"
    status: done
    capability: CAP-018
    depends_on: []
    touches_core: false
    work_type: test-harness
    module: "tests"
    seam: "tests/run-all.sh CLI and the JUnit file it writes"
    file: tasks/T02-run-all-junit.md
    branch: task/00022-honest-test-results/T02-run-all-junit
    predicted_files: ["tests/run-all.sh"]
    size: {files: 1, est_lines: 60, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/scripts/run-all-selection.sh"]
    pr: null
  - id: T3
    title: "step-file outcomes"
    status: done
    capability: CAP-018
    depends_on: [T1]
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "step-file text checked by tests/lint/honest-results-docs.sh"
    file: tasks/T03-step-file-outcomes.md
    branch: task/00022-honest-test-results/T03-step-file-outcomes
    predicted_files: [".agents/skills/feature-workflow/modules/implementation-setup.md", ".agents/skills/feature-workflow/modules/implementation-gates.md", ".agents/skills/feature-workflow/modules/implementation-waves.md", ".agents/skills/feature-workflow/modules/sign-off.md", ".agents/skills/feature-workflow/assets/report.md"]
    size: {files: 5, est_lines: 60, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/honest-results-docs.sh"]
    pr: null
  - id: T4
    title: "profile key docs"
    status: done
    capability: CAP-018
    depends_on: [T1, T3]
    touches_core: false
    work_type: agent-docs
    module: "project-setup"
    seam: "template and module text checked by tests/lint/honest-results-docs.sh"
    file: tasks/T04-profile-key-docs.md
    branch: task/00022-honest-test-results/T04-profile-key-docs
    predicted_files: [".agents/skills/project-setup/assets/profiles/TEMPLATE.md", ".agents/skills/project-setup/modules/profiles.md", ".agents/skills/project-standards/assets/coverage.md", "tests/lint/honest-results-docs.sh"]
    size: {files: 4, est_lines: 25, points: S}
    mode: afk
    parallel_with: []
    pr: null
  - id: T5
    title: "JUnit report folder"
    status: pending
    capability: CAP-018
    depends_on: [T2]
    touches_core: false
    work_type: test-harness
    module: "tests"
    seam: "tests/run-all.sh CLI and the JUnit file it writes"
    file: tasks/T05-junit-report-folder.md
    branch: task/00022-honest-test-results/T05-junit-report-folder
    predicted_files: ["tests/run-all.sh", "tests/scripts/run-all-selection.sh"]
    size: {files: 2, est_lines: 20, points: S}
    mode: afk
    parallel_with: []
    pr: null
---

# Tasks: Honest test results

Spec: [spec.md](spec.md) · Data model: [data-model.md](data-model.md) · Task files: [tasks/](tasks/)

## Waves

| Wave | Task | Title | Size | Mode | Overlaps |
| --- | --- | --- | --- | --- | --- |
| 1 | [T1](tasks/T01-run-toolchain-honest-results.md) | run-toolchain honest results | M (1 file, ~350 lines) | afk | none |
| 1 | [T2](tasks/T02-run-all-junit.md) | run-all --junit | S (1 file, ~60 lines) | afk | none |
| 2 | [T3](tasks/T03-step-file-outcomes.md) | step-file outcomes | S (5 files, ~60 lines) | afk | T4: `tests/lint/honest-results-docs.sh`, edge T3 before T4 |
| 4 | [T5](tasks/T05-junit-report-folder.md) | JUnit report folder | S (2 files, ~20 lines) | afk | T2: settled by the edge (change request D7) |
| 3 | [T4](tasks/T04-profile-key-docs.md) | profile key docs | S (4 files, ~25 lines) | afk | T3: settled by the edge |

## Dependency graph

```mermaid
graph TD
  T1 --> T3
  T1 --> T4
  T3 --> T4
  T5
```
