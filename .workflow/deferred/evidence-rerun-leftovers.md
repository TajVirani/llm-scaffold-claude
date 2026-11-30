---
origin_spec: .workflow/specs/done/00018-ignore-e2e-output
created: 2026-11-30
---

# Evidence re-run leftovers

**Summary:** When a browser-suite run is filed into a folder an interrupted earlier run left behind, the earlier run's files are not cleared.
**Mode:** AFK
**Origin:** [00018-ignore-e2e-output](../specs/done/00018-ignore-e2e-output/spec.md), 0.3.17 scope decision, design-log entry 2026-11-30 Scope decision: evidence re-run leftovers

## Goal

Filing evidence into a reused folder always replaces whatever the hook filed there before, finished or not, so a folder never mixes two runs' files.

## Background

Found by the 00018 module audit. The hook clears its earlier output in a reused folder only when that folder already holds an evidence index; an interrupted run stops before writing one. It concerns which run's files sit in a folder, not whether they are committed, so it is outside 00018. Spec 00026-evidence-tied-to-its-run binds a report to its run but does not change this cleanup.

**Current behaviour:** leftovers of an interrupted run stay, and the next run's files get `-2`-style names beside them.

**Desired behaviour:** a re-run into the same folder clears every file the hook owns there first, whether or not an index exists, and leaves other files (toolchain and audit records) alone.

## Constraints

- The hook always exits 0 and never touches files it does not own.

## Evidence

- Cleanup is gated on the index existing: `.agents/hooks/evidence-capture.sh:214-216`, clash naming at `:276`, as of commit `1f759341af299fc45ef0177effd78c148db8e40c`.

## Acceptance criteria

- [ ] A folder holding a report copy and journey folders but no index is cleared of them before the next run files into it.
- [ ] `toolchain.txt` and `toolchain.json` in the same folder are untouched.

## Out of scope

- Binding a report to the run that wrote it (spec 00026).
