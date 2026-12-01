# Proposals: Done-task exclusion

Spec: [spec.md](spec.md) · Report: [report.md](report.md)

Status values: `proposed` · `approved` · `modified` · `rejected`

## Capabilities

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P1 | `.workflow/capabilities.md` (the CAP-018 row) | replace the row's end: "…; `tests/run-all.sh --junit` writes the report" -> "…; `tests/run-all.sh --junit` writes the report; a done task's Phase 1 tests stay excluded (failures `expected`) until its recorded head commit is in the tested branch's history"; and add the link `[.workflow/specs/done/00028-done-task-exclusion](specs/done/00028-done-task-exclusion/spec.md)` beside 00022's | Without it, 0.3.1 would not find that a gate's excluded set follows the tested branch when a later request touches test selection. | spec.md § Capabilities (CAP-018 changed) | approved | approved at 5.5 ("Approve all") |
