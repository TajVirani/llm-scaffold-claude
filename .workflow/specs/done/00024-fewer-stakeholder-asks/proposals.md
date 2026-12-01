# Proposals: Fewer stakeholder asks

Spec: [spec.md](spec.md) · Report: [report.md](report.md)

Status values: `proposed` · `approved` · `modified` · `rejected`

## Capabilities

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P1 | `.workflow/capabilities.md` | CAP-022 \| Routine choices stand unless the stakeholder objects: a question blocks only when its answer changes observable behaviour, acceptance criteria, scope or publication, or gates a hard-to-reverse action; every other choice is logged as an Assumed entry with its reason and shown in the next update (an appended Shown entry), where it stands; the task breakdown is shown with reasons instead of quizzed (only an over-budget split and a hitl task are asked); test-to-task assignment is the agent's call; one unambiguous goal is confirmed in one question; the 5.4 report lists every assumption \| [.workflow/specs/done/00024-fewer-stakeholder-asks](specs/done/00024-fewer-stakeholder-asks/spec.md) | Without it, 0.3.1 would not find the asking rule when a later request touches how the workflow asks the stakeholder. | spec.md § Capabilities | approved | approved at 5.5 ("Approve all") |

## Decisions

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P2 | `.workflow/GLOSSARY.md` § Size budget (lines 210 and 218) | replace: "a breakdown predicted over it is offered a split in the breakdown quiz" -> "a breakdown predicted over it is asked about a split when the breakdown is shown"; and "A **Size budget** split agreed in the breakdown quiz" -> "A **Size budget** split agreed when the breakdown is shown" | Without it, the glossary tells agents a breakdown quiz still exists, the ask this spec removed. | F6 (review pass 1) | approved | approved at 5.5 ("Approve all") |

## Rules

| Id | Target | Proposed text | Why removing it would change agent behaviour | Origin | Status | Decision |
| --- | --- | --- | --- | --- | --- | --- |
| P3 | `.workflow/rules.md` § Size budget (line 114) | replace: "offered a split in the breakdown quiz" -> "asked about a split when the breakdown is shown" | Without it, this repo's rules still describe a breakdown quiz, the ask this spec removed. | review-standards RS-4 (F3 family), found again at 5.4 | approved | approved at 5.5 ("Approve all") |
