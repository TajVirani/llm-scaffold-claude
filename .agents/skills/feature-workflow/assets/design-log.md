<!--
File: Template for .workflow/specs/NNN-slug/design-log.md: the append-only decision log for one feature. No frontmatter. An initiative keeps the same log at .workflow/initiatives/NNN-slug/design-log.md: conversion moves the spec's log there and replaces its `Spec:` line with `Initiative: [initiative.md](initiative.md)`.
Created by modules/discovery.md (0.3.21); appended by questioning-loop (every round and deep dive), discovery (0.3.4), discovery-impact (0.4.4), questioning-loop (0.3.17), review-triage (4.4, triage entries), the discovered-work protocol (00.21-00.28 rulings), implementation-waves (3.15, a Size budget overrun entry), discovery 0.1.4 (Origin entry, for specs seeded from a work item), the deeper-prompt skill (0.3.22, Deeper prompt entry), sign-off (5.5 Sign-off entry, 5.6, 5.9) / retrospective (5.7), any step that assumes an answer (an Assumed entry, references/conventions.md "Asking the stakeholder") and the update that shows it (a Shown entry), task-breakdown (2.1, a Breakdown entry) or verification-setup (1.2, the same entry drafted while Phase 1 builds), the handoff skill on resume (a `Main moved since handoff` entry; its shape is in that skill's Resume step 4) and the large path (Conversion at 0.3.23; Initiative round at 6.8, with the deep dives held at 6.5, and Emission at 6.9, both in an initiative's log; the Origin entry of an emitted spec at its 0.1.4).

Rules:
  - Append only. Never edit or delete an earlier entry. A reversal is a new entry that names what it supersedes; the old entry stays.
  - One dated section per round or event, newest last: `## YYYY-MM-DD <entry type>: <short title>`.
  - Decisions get stable ids D1, D2, ... in order across the whole file (ids are local to this feature). Superseding: `D7 (supersedes D3)`.
  - Index, not store: link to the artifact that holds the detail (spec.md section, ADR, .workflow/deferred/ file, data-model.md, report.md) rather than copying it.
  - Quote the stakeholder verbatim where a decision turned on their wording.
  - Terms agreed at a term gate go in .workflow/GLOSSARY.md; the log records only that the gate ran and links the term.
  - Delete the entry shapes you are not using, and this comment, in the finished file. Copy a shape each time you append.
-->

# Design log: <feature title>

Spec: [spec.md](spec.md)

<!-- Entry shapes. Copy one per event. -->

## YYYY-MM-DD Origin: <work item>

<!-- 0.1.4. Written only for a spec seeded from a .workflow/specs/work-backlog/ item. First entry in the log. -->

- Work item: <NNN-slug.md#B<n>, the backlog line>
- Origin spec and step: <.workflow/specs/NNN-slug>, step <n>
- Problem: <the item's problem, one or two lines>
- Evidence: <`path:line`, failing test or agent return, carried from the item>

## YYYY-MM-DD Origin: initiative <NNN-slug>, slice S<n>

<!-- 0.1.4. Written only for a spec emitted from an initiative slice. First entry in the emitted spec's log. The binding decisions are the `settled` lines of the slice's questions, copied verbatim: they bind this spec and are not reopened in its questioning loop. -->

- Initiative: <.workflow/initiatives/NNN-slug>
- Slice: S<n> <slice title>
- Binding decisions:
  - IQ<n>: <the question's settled line, verbatim>

## YYYY-MM-DD Origin: converted from spec <NNN-slug>

<!-- Conversion. Written in the moved log when the questioning loop converts a draft spec into an initiative. The spec folder is deleted; its number stays consumed, so the next spec takes a higher one. -->

- Spec: <.workflow/specs/NNN-slug> (draft, step <n>)
- Initiative created: <.workflow/initiatives/NNN-slug> on branch `initiative/NNN-slug`
- Number consumed: <NNN>, kept as the initiative's `origin`
- Reason: <why the subject is several features, one or two lines; quote the stakeholder where they decided it>
- Re-pointed: <shelf items, work items and superseded_by links now naming the initiative, or "none">

## YYYY-MM-DD Deeper prompt

<!-- 0.3.22. Written by the deeper-prompt skill with its agreement pending; the questioning loop asks for it in its first ask and logs the answer in that round. A changed prompt is a new entry; the loop reads the newest. -->

**Ask:** <the request, restated at the elevated level>

**Goals:**
- <observable outcome>

**Downstream:** <later work that builds on this, high level, or "none known">

**Tools and technologies:** <preferred or ruled-out tools, or "no preference">

**Gotchas:** <known constraints and traps, or "none known">

**Not asked for:** <kept out of scope, or "nothing">

**Original request:** "<verbatim>"

Revisions: <one line per restate round: what the stakeholder changed>, or "first restatement".

Agreement: <pending, asked in the first questioning ask | agreed in Questioning round <n>>

## YYYY-MM-DD Questioning round <n>

<!-- 0.3.8-0.3.11. One block per question in the round. -->

**Q<n>. <question>**

- Why now: <the settled decision or fact that made this answerable>
- Options: <A: concrete option and its cost> · <B: ...>
- Recommended: <option>, because <reason; cite codebase-map.md where it came from>
- Answer: "<stakeholder's words, verbatim>" (or: deep dive under way)
- Decision: **D<n>** <the decision, one line> (left out for a deep dive question: its Deep dive entry gives the id)

Facts looked up instead of asked (0.3.10): <fact>: <answer> (source `<path:line>`), or "None."

## YYYY-MM-DD Assumed: <the question, in a phrase>

<!-- Any step. A question whose answer changes no observable behaviour, acceptance criteria, scope or publication and gates nothing hard to reverse: its recommended answer was taken without asking. Nothing is added to this entry later: the next stakeholder update shows the assumption with its reason, and a Shown entry records that; it stands unless the stakeholder objects. An objection is a change, logged in a new entry that names this one as superseded. -->

- Step: <node>
- Question: <the question as it would have been asked, with the options>
- Answer taken: <the recommended answer>
- Why safe to assume: <why the answer changes nothing that blocks, and how it is undone if the stakeholder objects>

## YYYY-MM-DD Shown: assumptions in <the update>

<!-- Any step. Appended once an update to the stakeholder has shown new assumptions, each with its reason. An Assumed entry that no Shown entry names is new and goes in the next update. -->

- Shown in: <the update or blocking ask that showed them, e.g. the 1.2 phase update>
- Assumptions: <the headings of the Assumed entries it showed>

## YYYY-MM-DD Initiative round <n>

<!-- 6.8, in an initiative's log. One round over the frontier of questions.md: the questions whose dependencies are all settled or done. One block per question asked or launched. -->

Frontier: <IQ<n>, IQ<n>, ...>

**IQ<n>. <question>** (decision)

- Options: <A: concrete option and its cost> · <B: ...>
- Recommended: <option>, because <reason with its source>
- Answer: "<stakeholder's words, verbatim>"
- Settled: <the line written to questions.md>. Decision: **D<n>** <one line>

**IQ<n>. <question>** (decision, deep dive)

- Options: <A: concrete option and its cost> · <B: ...>
- Recommended: <option>, because <reason with its source>
- Restated: <the question and the recommendation's reason, as first said back>
- Where it was wrong: "<stakeholder's words, verbatim>"
- Explored: <facts looked up, with sources, or "None.">
- Exchanges: <back-and-forths until the yes, at least 1>
- Agreed statement: "<the statement as confirmed, verbatim>"
- Answer: "<the stakeholder's yes, verbatim>"
- Settled: <agreed statement> (confirmed: "<their yes>"). Decision: **D<n>** <the agreed statement in one line>
- Round check: <per other answer in the round: IQ<n> stands | IQ<n> re-asked as **D<n>**: "<answer, verbatim>">

**IQ<n>. <question>** (research)

- Launched: <task_type>, <one line: what the agent was asked>
- Result: <settled with <source>> or <left researching across the session end>

Slices planned or changed: <S<n> <title>: questions IQ<n>, depends on S<n>>, or "none".
Still researching: <IQ<n> (<task_type>)>, or "none".

## YYYY-MM-DD Emission: S<n> as <NNN-slug>

<!-- 6.9, in an initiative's log. A settled slice becomes one spec. The spec folder stays uncommitted on the initiative branch; this entry, the slice record and the reference-table row are committed together. -->

- Slice: S<n> <slice title>, questions <IQ<n>, IQ<n>>, all settled
- Spec: [<NNN-slug>](../../specs/NNN-slug/spec.md), seeded at 0.1.4 with `initiative: <NNN-slug>`
- Stakeholder confirmation: "<words, verbatim>"
- Remaining: <S<n>, ...> planned, or "none, the initiative moves to planned"

## YYYY-MM-DD Deep dive: <question>

<!-- 0.3.12-0.3.13. One question from a round, talked through straight after the round is logged. Written once the stakeholder has said yes to the agreed statement and the round check is done. -->

- From: Q<n> in round <n>
- Restated: <the question and the recommendation's reason, as first said back>
- Where it was wrong: "<stakeholder's words, verbatim>"
- Explored: <facts looked up, with sources, or "None.">
- Exchanges: <back-and-forths until the yes, at least 1>
- Agreed statement: "<the statement as confirmed, verbatim>"
- Answer: "<the stakeholder's yes, verbatim>"
- Decision: **D<n>** <the agreed statement in one line>
- Round check: <per other answer in the round: Q<n> stands | Q<n> re-asked as **D<n>** (supersedes D<m>): "<answer, verbatim>">

## YYYY-MM-DD Placement: <owning module>

<!-- 0.3.3-0.3.4, and 0.3.5-0.3.7 when an ADR or rule conflict was found. -->

- Owning module: <module from .workflow/rules.md Ownership>
- Alternatives considered: <module: why not>
- Conflict with an ADR or rule: <none | conformed | superseded ADR-NNNN | proposed rule change, see proposals.md>
- Decision: **D<n>** <placement>. ADR: [.workflow/decisions/adr/NNNN-slug.md](../../decisions/adr/NNNN-slug.md)

## YYYY-MM-DD Scope decision: <item>

<!-- 0.3.16-0.3.17. Something raised that sits outside the agreed scope. -->

- Item: <what was asked for>
- Ruling: <deferred | dropped>, because <durable reason>
- Handoff: [.workflow/deferred/<slug>.md](../../deferred/<slug>.md) (HITL | AFK), also listed in spec.md `deferred`

## YYYY-MM-DD Impact classification

<!-- 0.4.4. One row per part of the schema or interfaces the change touches. Detail lives in data-model.md. -->

| Part | Classification | Note |
| --- | --- | --- |
| <entity, field, interface or migration> | create / extend / refactor / unchanged | <one line; see data-model.md § <heading>> |

## YYYY-MM-DD Breakdown

<!-- 2.1, drafted while the Phase 1 builds run (verification-setup 1.2) or at 2.1 itself. The breakdown is shown with its reasons and stands unless the stakeholder objects. An objection, or a split or hitl answer that comes after the entry is written, goes in a new Breakdown entry with every line restated; task breakdown and 2.5 read the newest. Task breakdown shows again only what Phase 1 changed. The seams are an Assumed entry of their own. -->

- Shown in: <the 1.2 update, beside the harness build | the 2.1 update>
- Slices: <one line per slice: T<n> <title>, blocked by <T<n> | none>; why it is cut there, why each edge gates it, and why an L slice stays whole>
- Waves: <one line per wave: wave <n>: T<n>, T<n>; each predicted-file overlap and why it is an edge or a parallel_with>
- hitl tasks: <T<n>: asked whether it needs a human, answer "<stakeholder's words, verbatim>" | none>
- Size: <within the project defaults: <t> tasks, <f> predicted files | over (<t> tasks, <f> predicted files against <max_tasks> / <max_changed_files>): split as proposed (B<n>, ...) | kept as one spec, budget raised to max_tasks <n>, max_changed_files <n>>

## YYYY-MM-DD Triage, review pass <n>

<!-- 4.4-4.5. Every finding keeps its verdict and evidence; none is dropped or merged silently. -->

| Id | Source lens | Finding | Location | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- | --- |
| F<n> | review-standards / review-end-state / review-targets / review-combined | <one line> | `<path:line>` | high / medium / low / false / unproven | <the reproduction or quoted line that proved it, or what disproved it; for unproven, what would settle it> | patch / decision needed (Q<n>) / discovered work (to ask, <convoluted / scope-expanding / out of scope>, or the blocker's ruling; see its Discovered work record) / proposal P<n> / none (dismissed: <reason>) |

Failed lenses: none
Gaps: <each not_verifiable requirement or unmeasured target, its lens and what would settle it | none>
Outcome: <rework k of 5 | loop back (4.5 decision needed) | loop back (4.6 third pass) | loop back (00.24 discovered work) | blocked (4.7) | open items, to sign-off | clean, to sign-off>

<!-- `Failed lenses:` is "none" or the lens ids that errored or returned nothing usable. `Gaps:` is written at 4.8 and read by the 5.4 report. `Outcome:` is appended once the pass is decided (4.5-4.8); review-triage counts these lines for the pass number and the rework ceiling, so keep the wording. The discovered-work loop back (`00.24 discovered work`) is also written as the last line of a Discovered work entry when the loop back did not come from a triage pass. -->

## YYYY-MM-DD Discovered work: <slug>

<!-- 00.21-00.28. Work found outside the agreed scope. Use one of the records below; the first is the full entry, the others are short. An item waiting for the stakeholder's batched question takes the full entry with the ruling "to ask (<class>)"; its answer comes later as a `Ruling:` line in the entry of the ask that carried it (the Sign-off entry at 5.5). -->

- Found at: step <n> by <agent or reviewer>. Kind: bug / requirement / refactor / scope-expansion / decision
- Problem and evidence: <one line; the reproduction (command and output, or failing test) or the quoted rule line with `path:line`>
- Assessment and ruling: blocker; <to discovery (spec back to draft) | stays blocked, human resolves | kept for later | dropped> / to ask (<convoluted | scope-expanding | out of scope>), recommended <fold in | keep for later | drop> because <reason>
- Backlog line: [work-backlog/<NNN-slug>.md](../work-backlog/<NNN-slug>.md) B<n> (only once kept)

Ruling on a waiting item (00.25, written in the entry of the ask that carried it), one line per item:

- Ruling: <slug>: fold in | kept for later (B<n>) | dropped. Asked at <node>.

Unproven report (no reproduction and no quotable line), one line only:

- Unproven report: <slug>: <claim in a phrase>, from <agent> at <node>; nothing filed. Would settle it: <one line>.

Duplicate discovered work (00.26, matched a shelf file or an open backlog line by concept), one line only:

- Duplicate discovered work: <slug> matches <file or list line>; <Later requests line appended | existing line stands | not appended, item of <its origin spec>>.

## YYYY-MM-DD Size budget overrun

<!-- 3.15, once per spec: the first wave whose budget-check.sh exits 2. Not a stop and not asked; a later wave adds nothing. Sign-off reports the final figures (5.4). -->

- Wave <n>: <tasks | changed_files> <n> against <limit> (budget-check.sh, basis impl_base_revision). Build continues.

## YYYY-MM-DD Sign-off: stakeholder approval (5.5)

<!-- 5.5. One entry for the one sign-off ask: the work and the PR description, the proposals, the one list question (a ruling per waiting discovered-work item and per open backlog line) and the retrospective's drafted lessons, all answered in one call. 5.3, 5.9 and the retrospective (5.7) apply these lines without asking again. A change request (5.6) appends its own entry after this one. -->

- Approval: yes / change requested: "<stakeholder's words, verbatim>"
- PR description: approved as shown / changed: "<stakeholder's words, verbatim>"; confirmed in the follow-up | not asked (change requested)
- Proposals: all approved | exceptions: <P<n>: modify <text> / P<n>: reject <reason>, verbatim> | no proposals
- Ruling: <slug or B<n>>: fold in / keep for later / drop / start it as the next feature (one line per item on the list, or "Backlog: no items")
- Retrospective lessons: recorded as drafted | none | exceptions: <L<n>: change <text> / L<n>: reject <reason>, verbatim> | no candidates
- Concerns for the retrospective: <the stakeholder's words, verbatim | none>
- Follow-up: <the reworded rows and body confirmed, verbatim answer | none>

## YYYY-MM-DD Retrospective notes

<!-- 5.7. Feature-specific notes only. Process lessons go to the decision log (.workflow/decisions/), pitfalls to pitfalls.md. -->

- <note about this feature, with a link to the retrospective: .workflow/decisions/retrospectives/NNN-slug.md>
