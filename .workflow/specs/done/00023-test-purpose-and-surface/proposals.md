# Proposals: Test purpose and surface

Spec: [spec.md](spec.md) · Report: [report.md](report.md)

Status values: `proposed` · `approved` · `modified` · `rejected`

## Capabilities

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P1 | `.workflow/capabilities.md` | CAP-021 \| Tests judged by their purpose and surface: every new test and journey declares a purpose (changed, preserved, fault) and a surface (harness, cli, api, browser, existing); 1.4 judges each new test by its purpose's rule, fault journeys are checked at 3.11 from a green control, the browser suite is built only for browser journeys, and `check-task-result.sh` requires a purpose on `tests_added` when the plan has a Purpose column \| [.workflow/specs/done/00023-test-purpose-and-surface](specs/done/00023-test-purpose-and-surface/spec.md) | Without it, 0.3.1 would not find the purpose and surface rules when a later request touches how tests are proven. | spec.md § Capabilities | approved | approved at 5.5 ("Approve all") |
