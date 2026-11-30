# Proposals: Record leftovers found after sign-off in the work backlog

Spec: [spec.md](spec.md) · Report: [report.md](report.md)

Status values: `proposed` · `approved` · `modified` · `rejected`

## Capabilities

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P1 | `.workflow/capabilities.md` | CAP-020 \| Late backlog lines: sign-off 5.4 records each `pr-quality` finding (each with its `Recommended: fix \| keep for later \| drop` line, from a report `pr-quality --out <path>` writes) as a `to ask` discovered-work item the 5.5 list question carries, and 5.9 keeps the ones ruled keep; for a spec whose status is `done`, before or after the Done folder move, the write guard allows one main-session write that appends exactly one well-formed open line with the next `B<n>` (or creates the list with it as `B1`), after the stakeholder rules keep in chat, and denies every other write to that list; both write-guard hooks pass the proposed content for backlog paths \| [.workflow/specs/done/00020-backlog-after-sign-off](specs/done/00020-backlog-after-sign-off/spec.md) | Without it, 0.3.1 would not see that a finished spec can still gain a backlog line, and a later request about recording leftovers would be framed as new instead of as a change to this capability | spec.md § Capabilities | approved | CAP-020 assigned at 5.3 (third 5.5: "Approve all (Recommended)") |
