---
origin_spec: .workflow/specs/done/00018-ignore-e2e-output
created: 2026-11-30
---

# Tracked evidence cleanup

**Summary:** Browser-suite evidence that specs committed before evidence was ignored stays tracked in git.
**Mode:** HITL
**Origin:** [00018-ignore-e2e-output](../specs/done/00018-ignore-e2e-output/spec.md), 0.3.17 scope decision, design-log entry 2026-11-30 Scope decision: tracked evidence cleanup

## Goal

A target project that committed browser-suite evidence under its specs' `artifacts/` before the workflow ignored it can drop those files from the index in one step, keeping them on disk, so its future history carries no evidence.

## Background

Spec 00018 makes the evidence-capture hook mark each evidence folder it files as ignored. A `.gitignore` does not untrack files already committed, so evidence filed by earlier specs stays tracked. Removing it touches the project's own history and its finished specs, which is a choice each project makes, so it was kept out of 00018 (whose agreed scope is new runs only).

**Current behaviour:** evidence committed before the change stays in the index; later commits keep it, unchanged.

**Desired behaviour:** a documented, opt-in way (a script or install step) lists the tracked evidence files and removes them from the index on request, never deleting them from disk and never rewriting history.

## Constraints

- Never rewrite published history; untrack only.
- Toolchain records, audit records and result files stay tracked.

## Decisions already made

- The hook's ignore file names only its own outputs (design-log D4 in [.workflow/specs/done/00018-ignore-e2e-output/design-log.md](../specs/done/00018-ignore-e2e-output/design-log.md)).

## Evidence

- A `.gitignore` does not untrack tracked files; reported by the 00018 module audit, `.agents/hooks/evidence-capture.sh:212` as of commit `1f759341af299fc45ef0177effd78c148db8e40c`.

## Acceptance criteria

- [ ] In a project with committed evidence folders, the cleanup lists exactly the hook's files (`e2e-results.json`, `evidence-index.json`, `JRN-*/`, `untagged/`) under spec `artifacts/` and removes them from the index only after the stakeholder confirms.
- [ ] The files still exist on disk afterwards and `git status` shows them as ignored.

## Out of scope

- Purging the files from past commits.
