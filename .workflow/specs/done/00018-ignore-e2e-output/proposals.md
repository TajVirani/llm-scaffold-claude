# Proposals: Keep e2e test output out of git

Spec: [spec.md](spec.md) · Report: [report.md](report.md)

Status values: `proposed` · `approved` · `modified` · `rejected`

## Capabilities

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P1 | `.workflow/capabilities.md` | CAP-019 \| Browser-suite output stays out of git: the evidence-capture hook writes a `.gitignore` in each evidence folder it files (naming only its own outputs, never `*`, so toolchain and audit records stay tracked), and `install.sh` ignores `test-results/` and `playwright-report/`; the evidence stays on disk in the spec checkout and the 5.4 report states journey outcomes as text \| [.workflow/specs/done/00018-ignore-e2e-output](specs/done/00018-ignore-e2e-output/spec.md) | without it, 0.3.1 would not see that ignoring e2e output exists, and a later spec (00026's new hook outputs, the tracked-evidence cleanup) could re-solve it or commit new hook output | spec.md § Capabilities | approved | written at 5.3 |

## Rules

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P2 | `.agents/agents/profile-mini-review.md` § Return (the `location` line of an item) | `location: <file:line>  # every item carries one: evidence for pass; every offending line for fail; for not-applicable, the changed file it was judged against` | without it, reviewers leave `location` off not-applicable items, `check-task-result.sh` rejects the file and each review costs a resume: it happened on T3 and T2 in this spec | mini-review returns on T3 and T2 (`artifacts/T3/mini-review-r1.yaml`, `artifacts/T2/mini-review.yaml` first versions); design-log 3.7 resumes | approved | written at 5.3 |
