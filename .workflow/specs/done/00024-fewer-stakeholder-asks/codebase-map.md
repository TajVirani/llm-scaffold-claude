# Codebase map: Fewer stakeholder asks

Affected area: feature-workflow (`references/conventions.md`, `modules/questioning-loop.md`, `modules/discovery.md`, `modules/task-breakdown.md`, `modules/verification-setup.md`, `modules/sign-off.md`, `modules/discovered-work.md`, `assets/design-log.md`), deeper-prompt (`.agents/skills/deeper-prompt/SKILL.md`), domain-modeling, tests (`tests/lint/stakeholder-asks-docs.sh`, `tests/lint/light-path-defaults.sh`).

## Relevant code

| Item | What it does today | Source |
| --- | --- | --- |
| Asking rule | Blocking = scope/intent or hard to reverse; others assumed and logged; next blocking ask opens with "Keep these assumptions?" ("Keep them all (Recommended)"); veto logged as `Offered for veto:`; launch before asking. | `.agents/skills/feature-workflow/references/conventions.md:37-43` |
| Round ask (0.3.11) | One AskUserQuestion per round, recommendation first; deep-dive option only on frontier decisions. | `.agents/skills/feature-workflow/modules/questioning-loop.md:50-64` |
| Deeper prompt in the first ask | First ask opens with the block and "Pass this deeper prompt on as written?"; its own questions ride along. | `questioning-loop.md:10` |
| Last round / goal summary (0.3.19) | Summary added as last question on recommended answers; otherwise a revised-summary ask. | `questioning-loop.md:81-85` |
| Term gate skill | Clear terms assumed and logged; open terms asked. | `.agents/skills/domain-modeling/SKILL.md:37-54` |
| Shelf matches | 0.1.5 and 0.2.6: clear matches assumed and logged. | `.agents/skills/feature-workflow/modules/discovery.md:30`, `:95` |
| 2.1 breakdown quiz | Seams logged as one Assumed entry, offered by "Keep these assumptions?"; quiz asks granularity, edges, merge or split, hitl, parallel_with. | `.agents/skills/feature-workflow/modules/task-breakdown.md:25-37` |
| Test assignment (2.5) | Orchestrator assigns each Phase 1 test to one task; no ask. | `task-breakdown.md:86` |
| Breakdown quiz timing | Asked while the 1.2 build runs. | `.agents/skills/feature-workflow/modules/verification-setup.md:117` |
| 1.1 thresholds | Assumed and logged. | `verification-setup.md:34` |
| Sign-off 5.5 | Assumptions for veto first, then approval, proposals, backlog, lessons, in one call. | `.agents/skills/feature-workflow/modules/sign-off.md:90-125` |
| Discovered-work ask | The 00.22 presentation opens with assumptions for veto; the 00.25 batched question rides on it with no veto. | `.agents/skills/feature-workflow/modules/discovered-work.md:78`, `:115` |
| deeper-prompt skill | Inside the workflow its questions and agreement ride on the loop's first ask. | `.agents/skills/deeper-prompt/SKILL.md:31-49`, `:79` |
| Lint: asking rule | Pins blocking wording, Assumed, "next blocking ask ... veto", launch-before-asking. | `tests/lint/stakeholder-asks-docs.sh:79-101` |
| Lint: veto shapes and 5.5 | Pins Offered for veto lines in Breakdown quiz and Sign-off shapes; 5.5 opens with assumptions. | `stakeholder-asks-docs.sh:109-150` |
| Lint: assume and log, launches | Pins assume-and-log sites and first-ask riding. | `stakeholder-asks-docs.sh:172-206` |
| Design-log shapes | Assumed; Breakdown quiz and Sign-off with `Offered for veto`; Deeper prompt with Agreement. | `.agents/skills/feature-workflow/assets/design-log.md:49-70`, `:86-93`, `:177-186`, `:229-240` |
| Scripts | No script reads Assumed, Offered for veto or Breakdown quiz text. | grep of `.agents/**/*.sh` |

## Seams and interfaces

| Interface | Shape (signature, type, contract) | Callers | Source |
| --- | --- | --- | --- |
| Stakeholder ask | AskUserQuestion, one call per round; numbered chat on Codex. | 0.3.11, 2.1, 3.3 hitl pause, 5.5, 00.22 | `conventions.md:43` |
| Veto line | `- Offered for veto: <titles>; vetoed: <titles or none>`. | 5.5, 2.1, 00.25 | `conventions.md:41`; `assets/design-log.md:184`, `:233` |
| Assumed entry | `## YYYY-MM-DD Assumed: <question>` with Step, Question, Answer taken, Why safe to assume. | every assume-and-log site | `assets/design-log.md:86-93` |
| Deeper-prompt skill | Standalone returns the block; inside appends an entry with Agreement pending. | 0.3.22, loop Entry | `deeper-prompt/SKILL.md:79` |

## Prior decisions

| Decision or item | What it says | Source |
| --- | --- | --- |
| ADR-0004 / CAP-012 | New-feature start loads at most 45,000 bytes (44,733 at last sign-off); added start-path wording can fail `lint/workflow-load-size`. | `.workflow/decisions/adr/0004-workflow-load-budget.md` |
| CAP-017 | Deep dive held at once with an agreed statement. | `.workflow/capabilities.md` |
| Retrospective 00019 L2 | Do not add the summary question while a module audit is still out (unapplied). | `.workflow/decisions/retrospectives/00019-deep-dive-discussion.md` |
| Initiative 001 deeper prompt | Routine assumptions shown with reasons and stand unless objected to; no "Keep these assumptions?" ask. | `.workflow/initiatives/001-workflow-audit-fixes/design-log.md` |
| agent-behaviour-evals.md | Scoring whether agents ask only when they should; shelved. | `.workflow/deferred/agent-behaviour-evals.md` |

## Library options

Not evaluated: documentation change only.

## Module audit

Owning module: feature-workflow

| Kind | Finding | Source |
| --- | --- | --- |
| reuse | "Add one line under the progress line of your next update ... never a question you wait for" is the show-and-go-on pattern. | `modules/discovery-impact.md:121` |
| reuse | The progress-line convention defines what an update is. | `references/conventions.md:47` |
| reuse | The Assumed grep and the "Why safe to assume" field give the list and reasons to show. | `references/conventions.md:41`; `assets/design-log.md:93` |
| reuse | spec.md Assumptions section; goal summary and deeper-prompt agreement already share one ask when no round is needed. | `modules/questioning-loop.md:84`, `:96` |
| reuse | Over-budget split question is self-contained; tests already assigned without asking. | `modules/task-breakdown.md:31-37`, `:86` |
| gap | A shared test file becomes an overlap edge unless the stakeholder approves `parallel_with`. | `modules/task-breakdown.md:25`, `:29`, `:99` |
| gap | The breakdown asks for approval of granularity, edges, merges, splits and parallel_with; an L slice stays only if kept; 2.5 uses "the table the stakeholder approved". | `modules/task-breakdown.md:3`, `:22`, `:29`, `:39`, `:98` |
| gap | report.md has no Assumptions section; 5.5 summary does not list assumptions. | `assets/report.md:18-79`; `modules/sign-off.md:108` |
| gap | Assumptions live in two stores (spec.md Assumptions at 0.3.19, design-log Assumed entries later). | `modules/questioning-loop.md:96`; `modules/verification-setup.md:34` |
| gap | Blocking list lacks observable behaviour and acceptance criteria. | `references/conventions.md:39` |
| constraint | Veto wording to change: deep-dive exclusion, 2.3 vetoed seam, 1.1 offered for veto, 00.22, 5.5 steps 4 and 6. | `modules/questioning-loop.md:52`; `modules/task-breakdown.md:29`, `:53`; `modules/verification-setup.md:34`; `modules/discovered-work.md:78`; `modules/sign-off.md:109`, `:124` |
| constraint | The Breakdown quiz entry's `Size:` line is read at 2.5 and 2.6; keep it in the new entry. | `modules/task-breakdown.md:80`, `:128`; `assets/design-log.md:185` |
| constraint | "Breakdown quiz" is named in task-waves.sh output, tasks.md, spec.md comments, work-backlog asset and 00.26. | `scripts/task-waves.sh:5`, `:36`, `:43`; `assets/tasks.md:86`; `assets/spec.md:12`, `:36` |
| constraint | Breakdown drafted while 1.2 runs without setting 2.1. | `modules/verification-setup.md:117` |
| constraint | A merged agreement-and-goal question must allow an answer that reopens the frontier. | `modules/questioning-loop.md:10`, `:81` |
| constraint | 5.5 is one call; the Sign-off entry is the resume marker. | `modules/sign-off.md:92`, `:98`, `:121` |
| constraint | conventions.md 8,642 B, questioning-loop.md 13,980 B, SKILL.md 10,968 B count against the 45,000-byte start budget. | `SKILL.md:8` |

## Not found

- No ask about assigning test files to tasks in the current scaffold; the Athena example came from an older version. Reported by retrieval.
- No code enforces Assumed entries or the veto. Reported by retrieval.
- No step names where `design-log.md` is created before a 0.2.2 Assumed entry. Reported by retrieval.
- Exact "Keep these assumptions?" wording is not pinned by any lint. Reported by retrieval.
- Module audit: no shown-not-asked entry shape; no rule on shared test files; no script reads the veto or quiz text. The ask happens at 00.22 (00.25 rides on it); the 3.3 hitl pause is also a blocking-ask carrier. Reported by module-audit.
