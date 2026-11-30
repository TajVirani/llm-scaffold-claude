---
tasks:
  - id: T1
    title: "Done-spec append rule in the write guard"
    status: done
    capability: CAP-NEW-late-backlog-writes
    depends_on: []
    touches_core: false
    work_type: shell-scripts
    module: "feature-workflow"
    seam: "check-write.sh --cwd --path --proposed, driven by tests/scripts/check-write-paths.sh (00020 JRN-001 to JRN-003)"
    file: tasks/T01-done-spec-append-rule.md
    branch: task/00020-backlog-after-sign-off/T01-done-spec-append-rule
    predicted_files: [".agents/skills/feature-workflow/scripts/check-write.sh", ".agents/skills/feature-workflow/scripts/status-transition.sh"]
    size: {files: 2, est_lines: 80, points: M}
    mode: afk
    parallel_with: []
    tests: ["tests/scripts/check-write-paths.sh"]
    pr: null
    issue: null
  - id: T2
    title: "Sign-off and discovered-work docs for late backlog lines"
    status: done
    capability: CAP-NEW-late-backlog-writes
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "step-file text read by tests/lint/done-folder-docs.sh (00020 JRN-006)"
    file: tasks/T02-sign-off-backlog-docs.md
    branch: task/00020-backlog-after-sign-off/T02-sign-off-backlog-docs
    predicted_files: [".agents/skills/feature-workflow/modules/sign-off.md", ".agents/skills/feature-workflow/modules/discovered-work.md", ".agents/skills/feature-workflow/references/conventions.md", ".agents/skills/feature-workflow/assets/work-backlog.md", ".agents/skills/feature-workflow/assets/report.md", "tests/lint/pr-quality-docs.sh"]
    size: {files: 6, est_lines: 90, points: M}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/done-folder-docs.sh"]
    pr: null
    issue: null
  - id: T3
    title: "Write-guard hooks pass proposed content for backlog paths"
    status: done
    capability: CAP-NEW-late-backlog-writes
    depends_on: [T1]
    touches_core: false
    work_type: shell-scripts
    module: "hooks"
    seam: "hooks fed Edit and apply_patch payloads by tests/hooks/write-guards.sh and tests/hooks/codex-adapters.sh (00020 JRN-005)"
    file: tasks/T03-hooks-pass-proposed.md
    branch: task/00020-backlog-after-sign-off/T03-hooks-pass-proposed
    predicted_files: [".agents/hooks/workflow-write-guard.sh", ".agents/hooks/codex-write-guard.sh"]
    size: {files: 2, est_lines: 20, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/hooks/write-guards.sh", "tests/hooks/codex-adapters.sh"]
    pr: null
    issue: null
  - id: T4
    title: "pr-quality report file and a recommended disposition per finding"
    status: done
    capability: CAP-NEW-late-backlog-writes
    depends_on: [T2]
    touches_core: false
    work_type: agent-docs
    module: "standalone-skills"
    seam: "pr-quality SKILL.md text read by tests/lint/pr-quality-docs.sh (00020 JRN-006)"
    file: tasks/T04-pr-quality-recommended.md
    branch: task/00020-backlog-after-sign-off/T04-pr-quality-recommended
    predicted_files: [".agents/skills/pr-quality/SKILL.md"]
    size: {files: 1, est_lines: 15, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/pr-quality-docs.sh"]
    pr: null
    issue: null
  - id: T5
    title: "Done-spec backlog check in its own sourced file"
    status: done
    capability: CAP-NEW-late-backlog-writes
    depends_on: [T1]
    touches_core: false
    work_type: shell-scripts
    module: "feature-workflow"
    seam: "check-write.sh --cwd --path --proposed (tests/scripts/check-write-paths.sh, 00020 JRN-001 to JRN-004) and commit-workflow-data.sh <spec-dir> -m (tests/scripts/commit-workflow-data.sh, 00020 JRN-007)"
    file: tasks/T05-done-backlog-helper.md
    branch: task/00020-backlog-after-sign-off/T05-done-backlog-helper
    predicted_files: [".agents/skills/feature-workflow/scripts/check-write.sh", ".agents/skills/feature-workflow/scripts/_done-backlog.sh", ".agents/skills/feature-workflow/scripts/commit-workflow-data.sh", "tests/scripts/check-write-paths.sh"]
    size: {files: 4, est_lines: 130, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/scripts/commit-workflow-data.sh"]
    pr: null
    issue: null
  - id: T6
    title: "One error-checked Codex helper for proposed content"
    status: done
    capability: CAP-NEW-late-backlog-writes
    depends_on: [T3]
    touches_core: false
    work_type: shell-scripts
    module: "hooks"
    seam: "the Codex hook fed apply_patch payloads by tests/hooks/codex-adapters.sh (00020 JRN-005, JRN-008)"
    file: tasks/T06-codex-proposed-helper.md
    branch: task/00020-backlog-after-sign-off/T06-codex-proposed-helper
    predicted_files: [".agents/hooks/codex-write-guard.sh", "tests/hooks/codex-adapters.sh"]
    size: {files: 2, est_lines: 40, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/hooks/codex-adapters.sh"]
    pr: null
    issue: null
  - id: T7
    title: "Late-line commit route and wording in the step files"
    status: done
    capability: CAP-NEW-late-backlog-writes
    depends_on: [T2]
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "step-file text read by tests/lint/done-folder-docs.sh (00020 JRN-006, JRN-009)"
    file: tasks/T07-late-line-docs.md
    branch: task/00020-backlog-after-sign-off/T07-late-line-docs
    predicted_files: [".agents/skills/feature-workflow/modules/discovered-work.md", ".agents/skills/feature-workflow/modules/sign-off.md", "PLAN/decision-flow-reference.md", "tests/README.md"]
    size: {files: 4, est_lines: 60, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/done-folder-docs.sh"]
    pr: null
    issue: null
  - id: T8
    title: "Done-spec check takes its inputs as arguments"
    status: pending
    capability: CAP-NEW-late-backlog-writes
    depends_on: [T5]
    touches_core: false
    work_type: shell-scripts
    module: "feature-workflow"
    seam: "check-write.sh --cwd --path --proposed, driven by tests/scripts/check-write-paths.sh (00020 JRN-001 to JRN-004)"
    file: tasks/T08-done-spec-check-args.md
    branch: task/00020-backlog-after-sign-off/T08-done-spec-check-args
    predicted_files: [".agents/skills/feature-workflow/scripts/_done-backlog.sh", ".agents/skills/feature-workflow/scripts/check-write.sh"]
    size: {files: 2, est_lines: 30, points: S}
    mode: afk
    parallel_with: []
    pr: null
  - id: T9
    title: "_codex-patch.sh Purpose names everything it does"
    status: pending
    capability: CAP-NEW-late-backlog-writes
    depends_on: []
    touches_core: false
    work_type: shell-scripts
    module: "hooks"
    seam: "shell-scripts lint (check-comments.sh reads the header); tests/hooks/codex-adapters.sh still passes"
    file: tasks/T09-codex-patch-purpose.md
    branch: task/00020-backlog-after-sign-off/T09-codex-patch-purpose
    predicted_files: [".agents/hooks/_codex-patch.sh"]
    size: {files: 1, est_lines: 3, points: S}
    mode: afk
    parallel_with: []
    pr: null
  - id: T10
    title: "Late-line ask wording and the journey rows"
    status: pending
    capability: CAP-NEW-late-backlog-writes
    depends_on: [T7]
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "step-file text read by tests/lint/done-folder-docs.sh (00020 JRN-006, JRN-009)"
    file: tasks/T10-late-line-ask-docs.md
    branch: task/00020-backlog-after-sign-off/T10-late-line-ask-docs
    predicted_files: [".agents/skills/feature-workflow/modules/discovered-work.md", "PLAN/decision-flow-reference.md", "tests/README.md"]
    size: {files: 3, est_lines: 10, points: S}
    mode: afk
    parallel_with: []
    pr: null
---

# Tasks: Record leftovers found after sign-off in the work backlog

Spec: [spec.md](spec.md) · Data model: [data-model.md](data-model.md) · Task files: [tasks/](tasks/)

## Waves

| Wave | Task | Title | Size | Mode | Overlaps |
| --- | --- | --- | --- | --- | --- |
| 1 | [T1](tasks/T01-done-spec-append-rule.md) | Done-spec append rule in the write guard | M (2 files, ~80 lines) | afk | none |
| 1 | [T2](tasks/T02-sign-off-backlog-docs.md) | Sign-off and discovered-work docs for late backlog lines | M (6 files, ~90 lines) | afk | none |
| 2 | [T3](tasks/T03-hooks-pass-proposed.md) | Write-guard hooks pass proposed content for backlog paths | S (2 files, ~20 lines) | afk | none |
| 2 | [T4](tasks/T04-pr-quality-recommended.md) | pr-quality report file and a recommended disposition per finding | S (1 file, ~15 lines) | afk | none |
| 2 | [T5](tasks/T05-done-backlog-helper.md) | Done-spec backlog check in its own sourced file | S (4 files, ~130 lines) | afk | T1 (done): edge |
| 3 | [T6](tasks/T06-codex-proposed-helper.md) | One error-checked Codex helper for proposed content | S (2 files, ~40 lines) | afk | T3 (done): edge |
| 2 | [T7](tasks/T07-late-line-docs.md) | Late-line commit route and wording in the step files | S (4 files, ~60 lines) | afk | T2 (done): edge |
| 3 | [T8](tasks/T08-done-spec-check-args.md) | Done-spec check takes its inputs as arguments | S (2 files, ~30 lines) | afk | T1, T5 (done): edge |
| 1 | [T9](tasks/T09-codex-patch-purpose.md) | `_codex-patch.sh` Purpose names everything it does | S (1 file, ~3 lines) | afk | none |
| 3 | [T10](tasks/T10-late-line-ask-docs.md) | Late-line ask wording and the journey rows | S (3 files, ~10 lines) | afk | T2, T7 (done): edge |

## Dependency graph

```mermaid
graph LR
  T1 --> T3
  T2 --> T4
  T1 --> T5
  T3 --> T6
  T2 --> T7
  T5 --> T8
  T7 --> T10
  T9
```
