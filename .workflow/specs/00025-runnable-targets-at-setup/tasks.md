---
tasks:
  - id: T1
    title: "Preflight launch header"
    status: done
    capability: CAP-NEW-target-preflight
    depends_on: []
    touches_core: false
    work_type: shell-scripts
    module: "feature-workflow"
    seam: "resolve-launch.sh: --requirements output and the Agent-tool payload check"
    file: tasks/T01-preflight-launch-header.md
    branch: task/00025-runnable-targets-at-setup/T01-preflight-launch-header
    predicted_files: [".agents/skills/feature-workflow/scripts/resolve-launch.sh", ".agents/skills/feature-workflow/references/launching.md"]
    size: {files: 2, est_lines: 60, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/scripts/resolve-launch.sh"]
    pr: null
    issue: null
  - id: T2
    title: "Preflight result file checked"
    status: done
    capability: CAP-NEW-target-preflight
    depends_on: []
    touches_core: false
    work_type: shell-scripts
    module: "feature-workflow"
    seam: "check-review-findings.sh <file> on inline YAML fixtures"
    file: tasks/T02-preflight-result-checked.md
    branch: task/00025-runnable-targets-at-setup/T02-preflight-result-checked
    predicted_files: [".agents/skills/feature-workflow/scripts/check-review-findings.sh", ".agents/skills/feature-workflow/scripts/rules-setting.sh"]
    size: {files: 2, est_lines: 70, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/scripts/check-review-findings.sh"]
    pr: null
    issue: null
  - id: T3
    title: "review-targets knows preflight"
    status: done
    capability: CAP-NEW-target-preflight
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "agents"
    seam: "doc lint over .agents/agents/review-targets.md"
    file: tasks/T03-review-targets-knows-preflight.md
    branch: task/00025-runnable-targets-at-setup/T03-review-targets-knows-preflight
    predicted_files: [".agents/agents/review-targets.md", "tests/lint/review-escalation-docs.sh", "tests/README.md"]
    size: {files: 3, est_lines: 80, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/review-targets-preflight-docs.sh"]
    pr: null
    issue: null
  - id: T4
    title: "1.1 preflight step, Targets columns and 3.16 check"
    status: done
    capability: CAP-NEW-target-preflight
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "doc lint over the step files and the Targets template"
    file: tasks/T04-preflight-step-template-and-wave-check.md
    branch: task/00025-runnable-targets-at-setup/T04-preflight-step-template-and-wave-check
    predicted_files: [".agents/skills/feature-workflow/modules/verification-setup.md", ".agents/skills/feature-workflow/assets/verification-plan.md", ".agents/skills/feature-workflow/modules/implementation-waves.md", ".agents/skills/feature-workflow/modules/task-breakdown.md"]
    size: {files: 4, est_lines: 100, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/target-preflight-docs.sh"]
    pr: null
    issue: null
  - id: T5
    title: "Depends on with the row, Baseline in the report, 3.16 header and 2.5 wording"
    status: done
    capability: CAP-NEW-target-preflight
    depends_on: [T4]
    touches_core: false
    work_type: agent-docs
    module: "feature-workflow"
    seam: "doc lint over the step files and templates"
    file: tasks/T05-depends-on-and-report-baseline.md
    branch: task/00025-runnable-targets-at-setup/T05-depends-on-and-report-baseline
    predicted_files: [".agents/skills/feature-workflow/modules/verification-setup.md", ".agents/skills/feature-workflow/assets/verification-plan.md", ".agents/skills/feature-workflow/modules/implementation-waves.md", ".agents/skills/feature-workflow/modules/task-breakdown.md", ".agents/skills/feature-workflow/modules/sign-off.md", ".agents/skills/feature-workflow/assets/report.md"]
    size: {files: 6, est_lines: 80, points: M}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/preflight-depends-docs.sh"]
    pr: null
    issue: null
  - id: T6
    title: "review-targets Preflight steps"
    status: done
    capability: CAP-NEW-target-preflight
    depends_on: [T3]
    touches_core: false
    work_type: agent-docs
    module: "agents"
    seam: "doc lint over .agents/agents/review-targets.md"
    file: tasks/T06-review-targets-preflight-steps.md
    branch: task/00025-runnable-targets-at-setup/T06-review-targets-preflight-steps
    predicted_files: [".agents/agents/review-targets.md"]
    size: {files: 1, est_lines: 30, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/review-targets-preflight-steps-docs.sh"]
    pr: null
    issue: null
  - id: T7
    title: "Preflight named in scripts and references"
    status: done
    capability: CAP-NEW-target-preflight
    depends_on: [T1, T2]
    touches_core: false
    work_type: shell-scripts
    module: "feature-workflow"
    seam: "doc lint over the script headers and launching.md"
    file: tasks/T07-preflight-named-in-scripts.md
    branch: task/00025-runnable-targets-at-setup/T07-preflight-named-in-scripts
    predicted_files: [".agents/skills/feature-workflow/scripts/rules-setting.sh", ".agents/skills/feature-workflow/scripts/resolve-launch.sh", ".agents/skills/feature-workflow/scripts/check-review-findings.sh", ".agents/skills/feature-workflow/scripts/run-toolchain.sh", ".agents/skills/feature-workflow/references/launching.md"]
    size: {files: 5, est_lines: 20, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/preflight-mentions-docs.sh"]
    pr: null
    issue: null
  - id: T8
    title: "Preflight named in project-setup docs and README"
    status: done
    capability: CAP-NEW-target-preflight
    depends_on: []
    touches_core: false
    work_type: agent-docs
    module: "project-setup"
    seam: "doc lint over the project-setup serve and services_up lines and README"
    file: tasks/T08-preflight-named-in-setup-docs.md
    branch: task/00025-runnable-targets-at-setup/T08-preflight-named-in-setup-docs
    predicted_files: [".agents/skills/project-setup/modules/profiles.md", ".agents/skills/project-setup/assets/profiles/TEMPLATE.md", ".agents/skills/project-setup/assets/profiles/examples/e2e-browser.md", ".agents/skills/project-setup/modules/files.md", ".agents/skills/project-setup/assets/docs/rules.md", "README.md"]
    size: {files: 6, est_lines: 15, points: M}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/setup-preflight-docs.sh"]
    pr: null
    issue: null
  - id: T9
    title: "Preflight services failure has one route"
    status: done
    capability: CAP-NEW-target-preflight
    depends_on: [T6]
    touches_core: false
    work_type: agent-docs
    module: "agents"
    seam: "doc lint over the review-targets Preflight section"
    file: tasks/T09-preflight-services-failure-route.md
    branch: task/00025-runnable-targets-at-setup/T09-preflight-services-failure-route
    predicted_files: [".agents/agents/review-targets.md"]
    size: {files: 1, est_lines: 3, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/preflight-services-route-docs.sh"]
    pr: null
    issue: null
  - id: T10
    title: "Blocked rerun keeps copied rows"
    status: pending
    capability: CAP-NEW-target-preflight
    depends_on: [T9]
    touches_core: false
    work_type: agent-docs
    module: "agents"
    seam: "doc lint over the review-targets Preflight section"
    file: tasks/T10-preflight-blocked-rerun-keeps-copied-rows.md
    branch: task/00025-runnable-targets-at-setup/T10-preflight-blocked-rerun-keeps-copied-rows
    predicted_files: [".agents/agents/review-targets.md"]
    size: {files: 1, est_lines: 2, points: S}
    mode: afk
    parallel_with: []
    tests: ["tests/lint/preflight-blocked-rerun-docs.sh"]
    pr: null
    issue: null
---

# Tasks: Runnable targets at verification setup

Spec: [spec.md](spec.md) · Data model: [data-model.md](data-model.md) · Task files: [tasks/](tasks/)

## Waves

T1-T4 are the first build (done). T5-T8 come from the 5.6 change request; each of T5-T7 changes files a done task changed, so it depends on that task, and all four start together because those tasks are done.

| Wave | Task | Title | Size | Mode | Overlaps |
| --- | --- | --- | --- | --- | --- |
| 1 | [T1](tasks/T01-preflight-launch-header.md) | Preflight launch header | S (2 files, ~60 lines) | afk | T7: resolve-launch.sh, launching.md, edge |
| 1 | [T2](tasks/T02-preflight-result-checked.md) | Preflight result file checked | S (2 files, ~70 lines) | afk | T7: check-review-findings.sh, rules-setting.sh, edge |
| 1 | [T3](tasks/T03-review-targets-knows-preflight.md) | review-targets knows preflight | S (3 files, ~80 lines) | afk | T6: review-targets.md, edge |
| 1 | [T4](tasks/T04-preflight-step-template-and-wave-check.md) | 1.1 preflight step, Targets columns and 3.16 check | S (4 files, ~100 lines) | afk | T5: four step files, edge |
| 1 | [T8](tasks/T08-preflight-named-in-setup-docs.md) | Preflight named in project-setup docs and README | M (6 files, ~15 lines) | afk | none |
| 2 | [T5](tasks/T05-depends-on-and-report-baseline.md) | Depends on with the row, Baseline in the report, 3.16 header and 2.5 wording | M (6 files, ~80 lines) | afk | T4, edge |
| 2 | [T6](tasks/T06-review-targets-preflight-steps.md) | review-targets Preflight steps | S (1 file, ~30 lines) | afk | T3, edge |
| 2 | [T7](tasks/T07-preflight-named-in-scripts.md) | Preflight named in scripts and references | S (5 files, ~20 lines) | afk | T1, T2, edges |
| 3 | [T9](tasks/T09-preflight-services-failure-route.md) | Preflight services failure has one route | S (1 file, ~3 lines) | afk | T3, T6: review-targets.md, edge to T6 (second 5.6 change request) |
| 4 | [T10](tasks/T10-preflight-blocked-rerun-keeps-copied-rows.md) | Blocked rerun keeps copied rows | S (1 file, ~2 lines) | afk | T3, T6, T9: review-targets.md, edge to T9 (third 5.6 change request) |

## Dependency graph

```mermaid
graph LR
  T4 --> T5
  T3 --> T6
  T6 --> T9
  T9 --> T10
  T1 --> T7
  T2 --> T7
  T8
```
