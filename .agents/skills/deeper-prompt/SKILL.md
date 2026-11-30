---
name: deeper-prompt
description: Rewrite a feature request into a deeper prompt the stakeholder agrees to (the ask one level up, its goals, downstream work, suggested tools and gotchas) before the questioning loop. Use at feature-workflow step 0.3.22, or when asked for a deeper version of a task.
---

# Deeper prompt

Make the request **deeper, not bigger**: sharpen its intent, goals and constraints while keeping its scope exactly as asked. The output is one agreed prompt block, and it becomes the input to the questioning loop. A feature or extra the stakeholder did not ask for goes under **Not asked for**, never into **Ask**.

## Inputs

- **Inside the workflow** (step 0.3.22, `.workflow/specs/NNN-slug/` in flight): the request, the draft **Why** in `spec.md` (0.1.6), and `codebase-map.md` (what exists, what the change touches). Set the step first:

  ```bash
  .agents/skills/feature-workflow/scripts/status-transition.sh step .workflow/specs/NNN-slug 0.3.22
  ```

  If `design-log.md` already holds a **Deeper prompt** entry, agreed or still pending its question in the questioning loop's first ask, the step is done: go back to discovery, which loads the loop.
- **Standalone**: the request in the conversation. Nothing is written to disk; the agreed block is the result.

## 1. Draft the elevation and the goals

Your own work, done before asking anything.

1. **Summarise the change.** Write **What this changes**: one or two plain sentences on what will be different in the code or behaviour once it ships, from the request and, inside the workflow, `codebase-map.md`. Write **Why**: one sentence on the reason, from the draft **Why** in `spec.md` inside the workflow, or the request standalone.
2. **Elevate the ask.** Name the problem behind the request, one level of abstraction up: "add a CSV export button" becomes "let users take their report data into their own tools". Keep the stakeholder's terms; use `.workflow/GLOSSARY.md` names where they exist.
3. **Define the goals.** List the outcomes that would make the ask a success, each one observable in the result ("a user can open the export in a spreadsheet without fixing columns"). Two to five goals; each traces back to something the request said or clearly implied.

Done when you have the change summary, one elevated statement and a goal list, each goal traceable to the request.

## 2. Ask about downstream effects, tools and gotchas

- **Inside the workflow** these questions are not a round of their own: they ride on the questioning loop's first ask, beside the agreement question (step 3). Write `asked in the first questioning ask` in the block's **Downstream**, **Tools and technologies** and **Gotchas** lines and go on to step 3. The loop asks them, worded as below.
- **Standalone** ask them now:

One message: open with the **What this changes** and **Why** lines from step 1, so the stakeholder knows which feature the questions are about. Then these questions numbered, then wait for the answers:

1. **Downstream:** Will other features be built on this one? Ask for their shape one level up (what will sit on this), so the architecture leaves room for them. Take the general sense and stop there; details of future work belong to that future work.
2. **Tools and technologies:** Any tools, libraries or technologies you want used, or avoided, for this?
3. **Gotchas:** Anything you already know will bite: constraints, past failures, systems that behave unexpectedly?

"None" or "no idea" is a complete answer. Record it and move on.

## 3. Restate and revise

Restate the whole ask back as the block below, with your change summary, elevation and goals from step 1 presented as proposals, and the question "Is this ready to pass on, or what should change?".

- **Inside the workflow** the question is not a round of its own: it rides on the questioning loop's first ask, so go to [Hand off](#4-hand-off) with the block as restated. The loop shows the block, asks the question first and handles a change (its Entry step).
- **One unambiguous goal inside the workflow** (the loop's first round would hold no decision question): the agreement rides in the one question the loop asks, merged with its settled-design summary, so the stakeholder agrees to the block and the goal in a single answer.
- **Standalone** ask it now, and revise as below.

```markdown
**What this changes:** <what will be different once this ships, one or two sentences>

**Why:** <the reason for the change, one sentence>

**Ask:** <the request, restated at the elevated level, one or two sentences>

**Goals:**
- <observable outcome>

**Downstream:** <what later work will build on this, at a high level, or "none known">

**Tools and technologies:** <preferred or ruled-out tools, or "no preference">

**Gotchas:** <known constraints and traps, or "none known">

**Not asked for:** <anything the elevation suggested that stays out of scope, or "nothing">

**Original request:** "<the stakeholder's words, verbatim>"
```

- **Changes:** apply them to the block, restate the whole block again, and ask again.
- **Agreement:** an explicit yes ("yes", "ready", "pass it on"). "Whatever you think" is not agreement: restate and ask for the yes.

Loop until agreement. Done when the stakeholder has explicitly agreed to the block as last shown, or, inside the workflow, when the block is handed off with its question pending.

## 4. Hand off

- **Inside the workflow:** append the block to `.workflow/specs/NNN-slug/design-log.md` as a **Deeper prompt** entry (create the log from `.agents/skills/feature-workflow/assets/design-log.md` if missing) ending `Agreement: pending, asked in the first questioning ask`. Then return to discovery, which loads the questioning loop at 0.3.8; the loop asks for the agreement and the step 2 questions in its first ask, and frames its design tree from this block.
- **Standalone:** return the agreed block. When the next step is the feature workflow, it starts there with this block as the request.

## Done

- The block was restated in full and the stakeholder explicitly agreed to it, or, inside the workflow, it is logged with its agreement pending for the loop's first ask.
- Every message to the stakeholder opened with **What this changes** and **Why**; inside the workflow this skill sends none.
- Every goal traces to the request; every addition the request did not ask for sits under **Not asked for**.
- Inside the workflow, the block is in `design-log.md` as a **Deeper prompt** entry.
