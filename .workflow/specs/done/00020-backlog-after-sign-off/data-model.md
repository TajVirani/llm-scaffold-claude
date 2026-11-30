# Data model: Record leftovers found after sign-off in the work backlog

Spec: [spec.md](spec.md) · Placement: `feature-workflow` and `pr-quality`, split (design-log Placement entry, D1)

## Summary

| Part | Kind | Classification | Owning module |
| --- | --- | --- | --- |
| Backlog write rule (`check-write.sh`) | interface | extend | feature-workflow |
| `--proposed` for a work-backlog path (write-guard hooks) | interface | extend | hooks |
| Work-backlog line | entity | unchanged (new origin node value `5.8`) | feature-workflow |
| Work-backlog list file | entity | unchanged (numbering wording fixed, D9) | feature-workflow |
| Discovered work entry for a 5.4 pr-quality finding | entity | extend | feature-workflow |
| pr-quality report | entity | extend | standalone-skills (pr-quality) |
| Spec status `done` and `.step` | field | unchanged | feature-workflow |

## Entities

### Backlog write rule (extend)

The guard's verdict on a main-session Write/Edit of `.workflow/specs/work-backlog/<NNN-slug>.md`. Rules in order; the first that matches decides:

| # | Condition | Verdict | Change |
| --- | --- | --- | --- |
| 1 | the writer is a sub-agent | deny | unchanged |
| 2 | the list name is not `(old_)?NNN-slug.md` | deny | unchanged |
| 3 | the origin spec's `.step` is 00.26 or 5.9 | allow | unchanged |
| 4 | the newest `.step` of any spec is 0.1.4 (seed) | allow | unchanged |
| 5 | the origin spec's `status:` is `done` (in `.workflow/specs/<name>/spec.md` or `.workflow/specs/done/<name>/spec.md`), proposed content is given, and the proposed list equals the current list plus exactly one appended line matching the template's line pattern with `B<n>` one above the highest on the list (or, when no list exists, equals the template heading block plus one such line with `B1`) | allow (CAP-NEW-late-backlog-writes) | create |
| 6 | anything else | deny, naming rule 5 for a done spec and 00.26/5.9 otherwise | refactor (message) |

**Invalid states ruled out:** a done spec's list gaining a promoted, edited or removed line, or more than one line at once, cannot be written through Write/Edit: rule 5 compares the whole list. Still representable: a Bash write that bypasses the hooks, as for every guarded file today.

### Discovered work entry for a 5.4 pr-quality finding (extend)

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| Found at | text | yes | `step 5.4 by pr-quality` (D7) | extend |
| Kind | enum | yes | from the finding: bug, refactor, decision | unchanged |
| Problem and evidence | text | yes | the finding's claim and its file:line anchor from the report | unchanged |
| Assessment and ruling | text | yes | `to ask (<class>)`, recommended fold in, keep for later or drop, mapped from pr-quality's `Recommended:` (fix → fold in) | extend |

### pr-quality report (extend)

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| Output path | path | no | `--out <path>` writes the consolidated report there; without it the report is returned as today | create |
| Recommended | enum per finding | yes | `Recommended: fix \| keep for later \| drop (<reason>)` on each finding | create |

### Work-backlog line (unchanged)

`- [open] B<n> <kind> (<origin node>): <problem>. Evidence: <...>`. A line added after 5.7 uses origin node `5.8`, before and after the Done folder move (design-log "Discovered work: Phase 1 build notes"); after the move its Evidence ends `kept by the stakeholder at <node>, <date>` (D8).

## Migrations

None. Existing lists and specs are untouched; the new rule only adds an allow case after every existing one.
