# Discovered work (00.21–00.28)

Work found outside the agreed scope while a feature is under way is **never** folded into the current `spec.md` or `tasks.md` on your own. A new requirement, a bug found along the way, a needed refactor, scope spreading into another module, or a decision nobody in the session can answer all come here. Every report is proven by whoever raised it. You route each one by what it needs: a fix the worker makes now, a stop for a **blocker**, or one batched question to the stakeholder. Nothing is filed without the stakeholder's ruling; what they keep becomes one line on this spec's backlog list. You run in the main session; agents only report (`discovered-work` return status, finding kind or `out_of_scope_noticed`) and never fix.

Not for Phase 0: an out-of-scope item raised while framing goes through the scope gate 0.3.16–0.3.17 to `.workflow/deferred/` ([deferred-handoff](deferred-handoff.md)).

`ST` and the exit codes are in [conventions](../references/conventions.md). `NNN-slug` is the current spec.

## What the caller hands you

Before loading this module, the caller holds:

| Field | Value |
| --- | --- |
| Origin node | the node it was found at (1.2, 1.3, 2.1, 3.2, 3.4, 3.7, 4.4, ...) |
| Found by | the agent and its return, or the reviewer finding `F<n>` |
| Problem | one or two sentences |
| Evidence | the proof: a command and its output, a failing test, or a quoted rule, spec or checklist line with the `path:line` that breaks it |
| Kind | `bug` \| `requirement` \| `refactor` \| `scope-expansion` \| `decision`; `budget-split` only for a piece split off in the breakdown quiz (00.26) |
| Agent's assessment | the return's `blocker_assessment` (`blocks-this-task` or `can-wait`) and `reason`, or the caller's own assessment |

Keep these in the session until the report is routed or, for a blocker, until 00.28: the `--step` calls below overwrite the step marker, so the origin node lives here and, once decided, in the design-log entry.

## Assess each report first

Take each discovered-work report through these questions in order. The agent's assessment is your starting point, not the answer; the first question that fits routes the report:

1. **Unproven?** Its evidence is neither a reproduction (a command and its output, or a failing test) nor a quoted rule, spec or checklist line with the `path:line` that breaks it, and you cannot supply one with a single command yourself. Append the one-line "Unproven report" record to `design-log.md`. Nothing else happens: no question, no file, no fix.
2. **Current work?** It sits on lines or files this spec changes, or inside one of its capabilities, and the fix is simple: unambiguous, a few lines in files the spec already changes, no new public surface. Hand it back to the caller as **current work**: the worker that owns those lines fixes it, in a fix round at 3.8 (Phases 1–3) or as a patch for the 4.7 rework (Phase 4). The stakeholder is not asked; the fix round or the triage row is the record.
3. **Blocker?** A capability's success line or a journey in `verification-plan.md` cannot be met without it, or continuing would build on something known to be wrong. Go to [00.21](#0021-block).
4. **For the stakeholder.** Everything else that is proven falls in one of three classes:
   - **convoluted**: it touches the current work, but the fix is not simple: it needs a lot of rework, may not behave the way the stakeholder expects, or is hard to follow;
   - **scope-expanding**: fixing it means doing more than the spec agreed;
   - **out of scope**: outside the spec's capabilities (pre-existing behaviour this change did not cause, another module, a new requirement or refactor).

   Write its **Discovered work** entry with the ruling `to ask (<class>)` and your recommendation (fold in, keep for later or drop, with the reason), and return to the caller at once. It never blocks, holds no launch and gets no question of its own: [00.25](#0025-batched-ask) asks it with the others.

| Route | Next |
| --- | --- |
| Unproven | one design-log line; back to the caller |
| Current work | back to the caller as a fix for the owning worker |
| Blocker | [00.21](#0021-block) block → [00.22](#0022-present) present every blocker in one call → [00.23–00.24](#0023-0024-blocker), or [00.25](#0025-batched-ask) when the stakeholder overrules → [00.28](#0028-resume) |
| For the stakeholder | a `to ask` entry in `design-log.md`; back to the caller; asked at the next blocking ask, or at the sign-off ask (5.5) at the latest; found after 5.5, a late line ruled in chat at 5.8 |

Done when every report has a route and its reason.

## 00.21 Block

Blockers only.

1. Pick a slug: two to four lowercase kebab-case words naming the problem (`stale-cache-on-retry`).
2. Block the spec. The script keeps the prior status in `.step` as `blocked_from`.

   ```bash
   ST status .workflow/specs/NNN-slug blocked --step 00.21 --blocked "discovered work: <slug>"
   ```

   Exit 2 (illegal transition, e.g. the spec is already `blocked`): another report is already being handled; add this one to the same 00.22 presentation instead of blocking again.
3. **Mid-wave rule (Phase 3), while the spec is `blocked`.** Tasks already running finish and pass through their gates. Start no new launch, integration batch or wave until the stakeholder answers 00.22. A further blocker that arrives while you wait joins the same presentation; any other report is assessed and routed at once.

Done when the spec is `blocked` with the condition and nothing new is launching.

## 00.22 Present

Present every blocker that has arrived, together. For each, tell the stakeholder, in this order:

1. **Problem**, in plain words, without the implementation approach.
2. **Evidence**: the reproduction or the quoted line with its `path:line`.
3. **Assessment**: **blocker**, with the capability's success line or the journey it stops, or what continuing would build on.
4. **Recommendation** with its reason.

Then ask one question per report whose options are the routes, recommended option first and marked "(Recommended)", worded so "yes" accepts the recommendation:

| Condition | Options (each maps to a node) |
| --- | --- |
| `discovered work:` | Blocker, go to discovery (00.24 Yes) · Blocker, keep the spec blocked until I resolve it (00.24 No) · Not a blocker, keep it for later (00.26) · Not a blocker, drop it (00.25 drop) |

This is a blocking ask, so it also carries the [batched ask](#0025-batched-ask) for every item waiting, and opens with the assumptions not yet offered for veto ([conventions](../references/conventions.md#asking-the-stakeholder)).

- **Claude Code:** AskUserQuestion, one question per report plus the batched question, all in one call (a second call straight after when past four).
- **Codex, or chat:** one message per round, then wait:

  ```text
  Q1 - Discovered work: <slug> (found at <origin node> by <agent>)
  Problem: <...>  Evidence: <...>
  Assessment: blocker, because <...>
  Recommended: <route> (<reason>)
  Or: <the other routes>
  ```

If the stakeholder's answer contradicts your assessment, follow the answer; it is their call (00.23). "Not a blocker" overrules it: keep it (00.26) or drop it, as they chose, then 00.28.

## 00.23-00.24 Blocker

**00.24 Go to discovery? Yes.** Log the decision (see [Record the decision](#record-the-decision)), then move the spec back to discovery and load [questioning-loop](questioning-loop.md) with the problem as the first frontier question:

```bash
ST status .workflow/specs/NNN-slug draft --step 00.24
```

Tasks still running in Phase 3 finish their gates first; record their results through the orchestrator as usual. The rest of the build is re-planned after discovery (0.3.20 or 0.6, then Phases 1–2).

**00.24 No.** Log the decision. The spec stays `blocked` with its condition; there is no route out until a human resolves it. Stop and tell the stakeholder how to resume: resolve the condition, then ask to continue this spec; the router brings it back here for [00.28](#0028-resume).

## 00.25 Batched ask

Every `to ask` item waits for one question. Ask it at the next blocking ask the session makes (a 00.22 presentation, a questioning round, the 2.1 breakdown quiz, a `hitl` pause at 3.3), or at the sign-off ask (5.5) at the latest. Never stop the work only to ask it. An item found after 5.5 is a late line: no later ask carries it, so the stakeholder rules on it in chat at 5.8, and a kept one goes through the [done spec variant](#0026-add-the-backlog-line).

1. **List the waiting items:** every **Discovered work** entry in `design-log.md` whose ruling reads `to ask` and that no later `Ruling:` line names.

   ```bash
   grep -n '^## .* Discovered work: \|to ask (\|^- Ruling: ' .workflow/specs/NNN-slug/design-log.md
   ```

2. **Ask one question over all of them.** One line per item: `<slug> (<class>, found at <node>): <problem>. Recommended: <fold in | keep for later | drop> (<reason>)`. The options are "As recommended (Recommended)", "Keep them all for later" and "Drop them all"; per-item exceptions come back as `<slug>: fold in | keep | drop` lines. At 5.5 this is the sign-off's list question, which also covers the open lines already on the backlog list (`modules/sign-off.md`).
3. **Log each ruling** as one `Ruling:` line in the entry of the ask that carried it (the Sign-off entry at 5.5).
4. **Carry it out:**
   - **Fold in:** a scope change through the normal route. At 5.5 it is a change request (5.6); at a loop back it joins that round's frontier at 0.3.8; at any other ask it waits for 5.5 as a recommended change request.
   - **Keep for later:** [00.26](#0026-add-the-backlog-line) adds its line to the backlog list (at 5.5 the write happens at 5.9).
   - **Drop:** nothing is written beyond the ruling.

   A shelf file under `.workflow/deferred/` is written only when the stakeholder asks for one: load [deferred-handoff](deferred-handoff.md#write) **Write** with the item.

Done when every waiting item has a `Ruling:` line and its outcome is carried out or handed to the step that carries it out.

## 00.26 Add the backlog line

Used for an item the stakeholder kept (at 00.22, at a batched ask, or at 5.9 from the 5.5 rulings), for a piece split off in the breakdown quiz (kind `budget-split`, [task-breakdown 2.1](task-breakdown.md#21-split-into-vertical-slices)), and for a leftover of a `done` spec the stakeholder kept in chat (the done spec variant below). The list is `.workflow/specs/work-backlog/NNN-slug.md`, one per spec, from [../assets/work-backlog.md](../assets/work-backlog.md).

1. **Set the step.** The work-backlog write guard admits a write only while the origin spec's `.step` is 00.26 or 5.9, or through its done-spec rule below; while the spec is `blocked`, step mode keeps `blocked_from`. At 5.9 the step is already set.

   ```bash
   ST step .workflow/specs/NNN-slug 00.26
   ```

2. **Match by concept** (skip for a `budget-split` item). List `.workflow/deferred/*.md` (not `.workflow/deferred/archive/`) and the open lines of every backlog list, and open any that could be the same concept. Match by concept, not keyword: "night theme" matches `dark-mode.md`.

   ```bash
   ls .workflow/deferred/*.md 2>/dev/null
   grep -H '^- \[open\]' .workflow/specs/work-backlog/*.md 2>/dev/null
   ```

   - **Match on a shelf file:** append one line to its **Later requests** section, `- .workflow/specs/NNN-slug, <origin node>: <one line>`, without asking.
   - **Match on an open line of this spec:** add nothing; the existing line stands.
   - **Match on another spec's line:** add nothing to it (the guard admits only this spec's list) and name it in the design-log line.
   - Then append the one-line duplicate record to `design-log.md` (shape "Duplicate discovered work" in [../assets/design-log.md](../assets/design-log.md)) and skip steps 3–4.
   - **No match:** continue.
3. **Append the line.** Create the list from the template when it does not exist yet (delete its comment and example line), then add one line at the end with Edit, `B<n>` the highest number on the list plus one (`B1` for the first):

   ```text
   - [open] B<n> <kind> (<origin node>): <problem>. Evidence: <the reproduction or the quoted line with its path:line>.
   ```

   On Codex, run `.agents/skills/feature-workflow/scripts/check-write.sh --cwd "$PWD" --path .workflow/specs/work-backlog/NNN-slug.md` before the write and write only on exit 0. Then run the line check from the template's comment; it must print nothing.
4. **Log it:** the item's `Ruling:` line names the line (`kept for later (B<n>)`); a split piece is named in the **Breakdown quiz** entry.
5. **Leave.** Set the caller's step back (`ST step .workflow/specs/NNN-slug <origin node>`; for a spec that is `blocked`, go to 00.28 instead) and return with what was written or appended.

**A done spec.** Once the spec's status is `done` (at 5.8, or later with the spec in the Done folder), `ST` refuses every step call on it, so the done spec variant skips steps 1 and 5 and adds the line only after the stakeholder has ruled keep in chat. Before the Done folder move, step 2 runs as written. After it, a match writes nothing to `design-log.md`, which the guard denies like every write into the Done folder, and makes no shelf or list edit the guard would deny; tell the stakeholder which shelf file or open line already holds the item. In step 3 the origin node is `5.8`, and the guard's done-spec rule admits one write that appends exactly one well-formed `- [open]` line with the next `B<n>` and changes nothing else, or creates the list as the template's first line, one blank line and that line as `B1` (deleting the comment and example line as written leaves two blank lines, which the rule denies); on Codex add `--proposed <file holding the whole new list>` to the `check-write.sh` call, since the rule compares the old list with the new one. Step 4: before the Done folder move, append the item's **Discovered work** entry to `design-log.md` with its `Ruling:` line naming the line (`kept for later (B<n>)`, asked at 5.8); after the move nothing writes into the Done folder, so the line is the record: end its Evidence with `kept by the stakeholder at 5.8, <date>` instead.

Until the merge, commit in the spec checkout with `commit-workflow-data.sh`. Before the move, commit the line and its design-log entry together on the spec folder:

```bash
.agents/skills/feature-workflow/scripts/commit-workflow-data.sh .workflow/specs/NNN-slug -m "Workflow data for NNN-slug: keep B<n> for later" --cwd <spec checkout>
```

After the move, commit the line on the moved folder; the script accepts it:

```bash
.agents/skills/feature-workflow/scripts/commit-workflow-data.sh .workflow/specs/done/NNN-slug -m "Workflow data for NNN-slug: keep B<n> for later" --cwd <spec checkout>
```

"Until the merge" means until the spec branch is merged into the main branch. The script checks only that the spec checkout is on the spec branch, by name, and that branch stays until `spec-worktree.sh remove` deletes it, so after a PR/MR has merged a commit there still succeeds but never reaches the main branch. After the merge, commit the line in the main checkout with `git commit`:

```bash
git add -- .workflow/specs/work-backlog/<NNN-slug>.md
git commit -m "Workflow data for <NNN-slug>: keep B<n> for later" -- .workflow/specs/work-backlog/<NNN-slug>.md
```

Push only when the stakeholder asks.

The line waits on the list. The next spec that picks it up starts from it ([discovery](discovery.md#seeded-from-a-work-item)).

## 00.28 Resume

Only for a spec this module blocked at 00.21. Read the status held before the block and restore it:

```bash
yq '.blocked_from' .workflow/specs/NNN-slug/.step
ST status .workflow/specs/NNN-slug <blocked_from> --step 00.28
```

Then hand back to the caller at the origin node; the current work continues unchanged. In Phase 3 the orchestrator resumes its wave (pending launches start again). On exit 1 or 2, stop and report; never retry with another `--step`.

## Record the decision

Every report gets exactly one design-log record (full shapes in [../assets/design-log.md](../assets/design-log.md)); `design-log.md` is append-only.

- The one-line **Unproven report** record for a report with no proof.
- No record here for **current work**: the fix round or the triage row records it.
- A **Discovered work** entry for a blocker and a `to ask` item: found at `<origin node>` by whom, kind, problem and evidence, the assessment, and the ruling (`to ask (<class>)` with the recommendation until it is asked). The answer arrives later as a `Ruling:` line in the entry of the ask that carried it, and a kept item names its backlog line there.
- The one-line duplicate record for an item matched at 00.26 step 2.

**00.24 Yes, from any phase**: end the entry with the line `Outcome: loop back (00.24 discovered work)`. review-triage counts `loop back` outcome lines to restart its pass count, so a loop back from Phases 1–3 must leave one too. Exception: when the origin node is `4.4`, review-triage 6.0 writes that same line under its triage pass; leave it out of the Discovered work entry so it is not written twice.

## Resuming a blocked spec here

The router loads this module for a `blocked` spec whose `blocked_condition` starts `discovered work:`.

1. Read the condition from `spec.md`, `blocked_from` from `.step`, and the newest **Discovered work** entry for that slug in `design-log.md`.
2. **The entry says "stays blocked, human resolves"** (00.24 No): ask whether the condition is resolved. Yes → [00.28](#0028-resume), then route again by status. No → stop.
3. **No decision is logged** (the session ended at 00.22): rebuild the problem and evidence from the slug, `artifacts/`, `tasks.md` and the design log, say which parts you could not recover, and present [00.22](#0022-present) again. The origin node is unknown, so after 00.28 the router resumes by status as usual: in Phase 3 task records say where the build stands, in Phase 4 the open triage pass has no `Outcome:` line yet.

A spec that is not `blocked` but whose `.step` reads `00.26` was adding a backlog line when the session ended: check that the line (or the appended shelf line) and its `Ruling:` line exist, finish the one that is missing from the design log, then route by status as usual.

## Done

- **Unproven, current work or for the stakeholder:** the report has its route and record; the spec's status never changed, nothing was written outside `design-log.md`, and the caller has its step back.
- **Kept for later:** the item is one well-formed `- [open]` line on `.workflow/specs/work-backlog/NNN-slug.md`, or one appended Later requests line on the matching shelf file, with its `Ruling:` line.
- **Blocker:** the spec left `blocked` through 00.24 (`draft`) or 00.28 (`blocked_from`), or stays `blocked` by the stakeholder's choice with its condition shown; every report has exactly one design-log record; every kept item is a backlog line.
- Nothing was added to the current `spec.md` or `tasks.md`.
