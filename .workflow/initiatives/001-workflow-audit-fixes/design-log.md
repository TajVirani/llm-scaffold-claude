# Design log: Workflow audit fixes

Initiative: [initiative.md](initiative.md)

## 2026-11-29 Deeper prompt

**What this changes:** The workflow's gates, test runner, evidence hook, PR-quality skip rules and sign-off close sequence change so every reported result describes what actually ran on the current code, routine choices stop waiting on the stakeholder, target commands are proven runnable at verification setup, and approved work can be resumed through publication.

**Why:** The audit (`audit.md`) found the workflow sound but found places where it reports evidence that may not belong to the current code or run, and where it spends stakeholder time on choices the agent could own.

**Ask:** Make the workflow's evidence trustworthy and its stakeholder time cheaper, acting on audit items 1–10 and 12 as an initiative with one spec per independent fix, each built and signed off.

**Goals:**
- A gate passes only on a test run whose selection and settings match the gate; unexplained failures are never reported as expected.
- Each new test declares its purpose (changed behaviour, preserved behaviour, fault handling) and is judged by the rule for that purpose.
- Routine assumptions are shown with reasons and stand unless the stakeholder objects; no "Keep these assumptions?" ask.
- Target commands are executed in the spec worktree during verification setup, not first at review.
- PR-quality skips, browser-suite evidence and review pass files are tied to the revision and run that produced them; an interrupted close resumes to publication.

**Downstream:** asked in the first questioning ask

**Tools and technologies:** asked in the first questioning ask

**Gotchas:** asked in the first questioning ask

**Not asked for:** Speeding up the slow suites (audit item 11; separate `chore/trim-tests` branch). Changes to the Athena repository itself (its workspace suite runner, pilot runs there).

**Original request:** "I made an audit.md file. Use this as the basis for a journey, write out all the specs and run our implementation. Also while doing this, use another sub agent to audit our tests and trim out duplicate and unnecessary tests as its own branch / mr. We are very test heavy, I doubt we need that many for this workflow. Id like to reduce our test time by 20% to 50%."

Revisions: first restatement.

Agreement: pending, asked in the first questioning ask

## 2026-11-29 Questioning round 1

**Q1. Pass this deeper prompt on as written?**

- Options: Yes · Change it
- Recommended: Yes
- Answer: "Yes (Recommended)"
- Decision: D1. The 2026-11-29 Deeper prompt is agreed.

**Q2. Downstream work, tools and gotchas beyond audit.md?**

- Options: None · Describe
- Recommended: None
- Answer: "None (Recommended)"
- Decision: D2. Downstream: none known. Tools and technologies: no preference. Gotchas: none known beyond the audit.

**Q3. Several features: convert the spec into an initiative?**

- Why now: the tree holds independent capabilities with their own success signals and owning modules (run-toolchain.sh, evidence-capture hook, pr-quality, sign-off, the asking rules).
- Answer: settled by the request, "Use this as the basis for a journey, write out all the specs and run our implementation."
- Decision: D3. Convert to an initiative at 0.3.23; the slice split was asked in the same dialog and is logged in Initiative round 1.

## 2026-11-29 Origin: converted from spec 00021-workflow-audit-fixes

- Spec: .workflow/specs/00021-workflow-audit-fixes (draft, step 0.3.23)
- Initiative created: .workflow/initiatives/001-workflow-audit-fixes on branch `initiative/001-workflow-audit-fixes`
- Number consumed: 00021, kept as the initiative's `origin`
- Reason: the audit holds independent fixes with their own success signals and owning modules (Questioning round 1, D3); the stakeholder asked to "write out all the specs".
- Re-pointed: none

## 2026-11-29 Initiative round 1

Frontier: IQ1, IQ2 (asked in the same dialog as spec Questioning round 1)

**IQ1. Split the audit into six slices, one spec each, built in order in one session?** (decision)

- Options: A: six slices grouped by the files and rule they change · B: one spec per audit item (11 specs, more overlap in run-toolchain.sh and verification-setup.md) · Talk it through
- Recommended: A, because each group has one success signal and the groups do not edit the same files (codebase-map.md, Relevant code)
- Answer: "Yes, these 6 (Recommended)"
- Settled: Yes, these 6 (Recommended). Decision: **D4** S1 honest test results (items 2, 3, 9); S2 test purpose and surface (items 4, 10); S3 fewer stakeholder asks (item 1); S4 runnable targets at verification setup (item 5); S5 evidence tied to its run (items 6, 7); S6 resumable close through publication (item 8). Built in that order, one after another in this session.

**IQ2. Shelve audit item 12 (agent behaviour evals)?** (decision)

- Options: A: shelve in .workflow/deferred/ · B: build an eval harness as S7 · Talk it through
- Recommended: A, because it needs Athena transcripts and live model runs this repo cannot hold; no other slice depends on it
- Answer: "Shelve it (Recommended)"
- Settled: Shelve it (Recommended). Decision: **D5** Shelved as [.workflow/deferred/agent-behaviour-evals.md](../../deferred/agent-behaviour-evals.md).

Slices planned or changed: S1 Honest test results: IQ1 · S2 Test purpose and surface: IQ1, depends on S1 · S3 Fewer stakeholder asks: IQ1 · S4 Runnable targets at verification setup: IQ1 · S5 Evidence tied to its run: IQ1 · S6 Resumable close through publication: IQ1.
Still researching: none.

## 2026-11-29 Emission: S1 as 00022-honest-test-results

Questions carried: IQ1, IQ2.

## 2026-11-29 Emission: S2 as 00023-test-purpose-and-surface

Questions carried: IQ1, IQ2.

## 2026-11-29 Emission: S3 as 00024-fewer-stakeholder-asks

Questions carried: IQ1, IQ2.

## 2026-11-29 Emission: S4 as 00025-runnable-targets-at-setup

Questions carried: IQ1, IQ2.

## 2026-11-29 Emission: S5 as 00026-evidence-tied-to-its-run

Questions carried: IQ1, IQ2.

## 2026-11-29 Emission: S6 as 00027-resumable-close

Questions carried: IQ1, IQ2.

## 2026-11-29 Merge route: planned

open-task-pr.sh printed `skipped: gh not installed`; merged locally into main with no push, as task_review local does.
