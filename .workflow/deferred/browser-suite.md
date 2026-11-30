---
origin_spec: .workflow/specs/done/004-scoped-test-runs
created: 2026-10-22
---

# Browser suite for this repo

**Summary:** This repo has no browser suite, so the light path's 3.10-3.11 browser gate is skipped.
**Mode:** HITL
**Origin:** [004-scoped-test-runs](../specs/done/004-scoped-test-runs/spec.md), 3.14 suite gap, design-log entry 2026-10-22 Suite gap: browser suite

## Goal

Either the repo has a browser suite the 3.10 gate can run, or a recorded decision says this repo never needs one, so later light-path specs stop logging the same gap.

## Background

The scaffold is bash scripts plus markdown, with no web UI for a browser to drive. The light path skips the browser gate when no browser-suite profile exists and records the skip as a gap, never as a pass.

**Current behaviour:** there is no `e2e-browser` work profile; every light-path spec skips 3.10-3.11.

**Desired behaviour:** a human decides whether a browser suite applies to this repo; if not, the decision is written where 3.13 can read it.

## Constraints

- `tests/run-all.sh` run by hand is the whole gate; CI is deferred ([ADR-0001](../decisions/adr/0001-project-baseline.md)).

## Evidence

- No `.workflow/profiles/e2e-browser.md` as of commit `af43dbe62290f644542244128f546a3b9d969ed3`.

## Acceptance criteria

- [ ] A stakeholder decision on whether this repo needs a browser suite is recorded (ADR or rules line).
- [ ] If none is needed, the light path no longer records a browser-suite gap for this repo.

## Out of scope

- The harness gate (3.9), which ran and passed for 004-scoped-test-runs.

## Later requests

- .workflow/specs/done/00011-interrupted-run-cleanup, 3.14: light-path browser gate skipped again; no e2e-browser profile at commit f8029a6e3a461b085c60095d6b3868e17b387b6f.
- .workflow/specs/done/00012-extractor-multiline-quotes, 3.14: light-path browser gate skipped again; no e2e-browser profile at commit a51130e3fed52a186c47ad62957a126c0bf8001f.
- .workflow/specs/done/00017-handoffs-from-session-worktrees, 3.14: light-path browser gate skipped again; no e2e-browser profile at commit 383ab6178a3cd5acb2c52cbbf5557bd14005d8ff.
- .workflow/specs/done/00013-validator-diagnostic, 3.14: light-path browser gate skipped again; no e2e-browser profile at commit 5ae07ecabe569190e5bca4a7083232d6009faed5.
- .workflow/specs/done/00016-per-run-handoffs, 3.14: browser gate skipped again; no e2e-browser profile at commit 342efd27fdb19344eced8ee79947e2822599ee33.
- .workflow/specs/done/00019-deep-dive-discussion, 3.14: browser gate skipped again; no e2e-browser profile at commit ec367b9bda476ea4131ec0e818ba1e457f664684.
- .workflow/specs/done/00022-honest-test-results, 3.14: browser gate skipped again; no e2e-browser profile at commit 09e548c914f7de4c36d4524c9b285632c608fb0d.
- .workflow/specs/done/00020-backlog-after-sign-off, 3.14: browser gate skipped again; no e2e-browser profile at commit f333a63a4e9e475bd907e60745a9e52afdb1978f.
- .workflow/specs/done/00020-backlog-after-sign-off, 3.14: browser gate skipped again after the 5.6 change request; no e2e-browser profile at commit 44b397a5ddc16fe79f1c386caf32f9e899c86746.
- .workflow/specs/done/00020-backlog-after-sign-off, 3.14: browser gate skipped again after the second 5.6 change request; no e2e-browser profile at commit 8abb78fe62d6aea14078c3d520f4696607cc2398.
