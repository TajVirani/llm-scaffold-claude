---
tasks:
  - id: T1
    title: "Evidence folder ignores the hook's own files"
    status: pending
    capability: CAP-NEW-untracked-e2e-output
    depends_on: []
    touches_core: false
    work_type: shell-scripts
    module: "hooks"
    seam: "evidence-capture stdin payload against a fixture git repo, read back with git status --porcelain and git check-ignore"
    file: tasks/T01-evidence-folder-ignore-file.md
    branch: task/00018-ignore-e2e-output/T01-evidence-folder-ignore-file
    predicted_files: [".agents/hooks/evidence-capture.sh"]
    size: {files: 1, est_lines: 25, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/hooks/evidence-capture.sh", "tests/scripts/commit-workflow-data.sh"]
    pr: null
    issue: null
  - id: T2
    title: "Install block ignores the browser-suite run output"
    status: pending
    capability: CAP-NEW-untracked-e2e-output
    depends_on: []
    touches_core: false
    work_type: shell-scripts
    module: "installer"
    seam: "install.sh against fresh and upgrade fixture targets, and this repo's .gitignore block against GI_ENTRIES"
    file: tasks/T02-install-run-output-lines.md
    branch: task/00018-ignore-e2e-output/T02-install-run-output-lines
    predicted_files: ["install.sh", ".gitignore"]
    size: {files: 2, est_lines: 10, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/scripts/install-payload.sh"]
    pr: null
    issue: null
  - id: T3
    title: "Workflow steps treat browser-suite evidence as kept out of git"
    status: pending
    capability: CAP-NEW-untracked-e2e-output
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "doc lint tests/lint/e2e-evidence-docs.sh over the 1.4, 3.10-3.11 and report Journeys passages"
    file: tasks/T03-workflow-docs-ignored-evidence.md
    branch: task/00018-ignore-e2e-output/T03-workflow-docs-ignored-evidence
    predicted_files: [".agents/skills/feature-workflow/modules/verification-setup.md", ".agents/skills/feature-workflow/modules/implementation-finish.md", ".agents/skills/feature-workflow/modules/sign-off.md", ".agents/skills/feature-workflow/assets/report.md"]
    size: {files: 4, est_lines: 30, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/e2e-evidence-docs.sh"]
    pr: null
    issue: null
  - id: T4
    title: "Example e2e profile says where the ignore lines come from"
    status: pending
    capability: CAP-NEW-untracked-e2e-output
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "project-setup"
    seam: "doc lint tests/lint/e2e-evidence-docs.sh, the profile run-output passage"
    file: tasks/T04-example-profile-run-output.md
    branch: task/00018-ignore-e2e-output/T04-example-profile-run-output
    predicted_files: [".agents/skills/project-setup/assets/profiles/examples/e2e-browser.md"]
    size: {files: 1, est_lines: 3, points: S}
    mode: afk
    parallel_with: []
    pr: null
    issue: null
  - id: T5
    title: "Retrospective reads browser-suite evidence on disk"
    status: pending
    capability: CAP-NEW-untracked-e2e-output
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "retrospective"
    seam: "doc lint tests/lint/e2e-evidence-docs.sh, the retrospective evidence passage"
    file: tasks/T05-retrospective-evidence-source.md
    branch: task/00018-ignore-e2e-output/T05-retrospective-evidence-source
    predicted_files: [".agents/skills/retrospective/modules/evidence.md"]
    size: {files: 1, est_lines: 4, points: S}
    mode: afk
    parallel_with: []
    pr: null
    issue: null
---

# Tasks: Keep e2e test output out of git

Spec: [spec.md](spec.md) · Data model: [data-model.md](data-model.md) · Task files: [tasks/](tasks/)

## Waves

| Wave | Task | Title | Size | Mode | Overlaps |
| --- | --- | --- | --- | --- | --- |
| 1 | [T1](tasks/T01-evidence-folder-ignore-file.md) | Evidence folder ignores the hook's own files | S (1 file, ~25 lines) | afk | none |
| 1 | [T2](tasks/T02-install-run-output-lines.md) | Install block ignores the browser-suite run output | S (2 files, ~10 lines) | afk | none |
| 1 | [T3](tasks/T03-workflow-docs-ignored-evidence.md) | Workflow steps treat browser-suite evidence as kept out of git | S (4 files, ~30 lines) | afk | none |
| 1 | [T4](tasks/T04-example-profile-run-output.md) | Example e2e profile says where the ignore lines come from | S (1 file, ~3 lines) | afk | none |
| 1 | [T5](tasks/T05-retrospective-evidence-source.md) | Retrospective reads browser-suite evidence on disk | S (1 file, ~4 lines) | afk | none |

## Dependency graph

```mermaid
graph LR
  T1
  T2
  T3
  T4
  T5
```
