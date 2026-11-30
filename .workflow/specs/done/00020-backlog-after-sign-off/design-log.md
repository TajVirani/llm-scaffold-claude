# Design log: Record leftovers found after sign-off in the work backlog

Spec: [spec.md](spec.md)

## 2026-11-22 Assumed: "leftover" means discovered work

- Step: 0.2.2
- Question: the issue says "leftovers found at the end of a spec". Is that a new term, or the glossary's **Discovered work** (work found outside the agreed scope) found at or after sign-off?
- Answer taken: it is **Discovered work**; no new glossary entry. Its kept items are lines on the spec's **Work backlog** list, as today.
- Why safe to assume: the glossary entry already covers work found outside the scope at any step, and the issue's own evidence routes the items the way discovered work is routed ("Publish, keep for later", B4 and B5 on the backlog). A veto adds a glossary term; nothing else uses one.

## 2026-11-22 Placement: feature-workflow and pr-quality (split)

- Owning modules: feature-workflow owns the guard (`scripts/check-write.sh` backlog rule), the sign-off steps (`modules/sign-off.md` 5.4–5.9), `modules/discovered-work.md` and the guarded-writes table in `references/conventions.md`, and does all backlog routing. pr-quality (standalone-skills) owns its own report: it names its report file and gives each finding a recommended disposition (fix, keep for later, drop), with no reference to feature-workflow. Tests change to match.
- Alternatives considered: feature-workflow alone (recommended), with pr-quality changing only to match; the stakeholder chose the split.
- Conflict with an ADR or rule: `.workflow/rules.md` § Ownership gives `standalone-skills` `may_depend_on: []`, so pr-quality may not reference feature-workflow. Conformed: pr-quality's part stays self-contained and sign-off reads its report. No rule change, no proposal.
- Offered for veto: Assumed: "leftover" means discovered work; vetoed: none
- Answer: "Split with pr-quality"; on the conflict: "Conform (Recommended)"
- Decision: **D1** split ownership as above; pr-quality's change is self-contained. No ADR: the split is cheap to reverse, so it fails the three-part test.

## 2026-11-22 Deeper prompt

**What this changes:** Discovered work found at the end of a spec can always be recorded on its work-backlog list: the findings of the 5.4 `pr-quality` check reach the 5.5 ruling list so the stakeholder can keep them for later, and a leftover found after 5.5, during the merge and close, or once the spec sits in the Done folder, has a guarded way onto the list.

**Why:** Today the write guard admits backlog writes only at 00.26 and 5.9, a `done` spec's step cannot change and the Done folder move deletes `.step`, so kept work ended up in a notes file outside the repo (Commonplace spec 00046, B4 and B5).

**Ask:** Make sure no piece of work the stakeholder chooses to keep for later is ever lost or kept outside the workflow, whatever point of a spec's life it is found at, without weakening the guard for every other write.

**Goals:**
- A `pr-quality` finding at 5.4 can be ruled "keep for later" at 5.5 and is on the spec's backlog list after 5.9.
- `pr-quality` gives each finding a recommended disposition in a report file sign-off can read, with no reference to feature-workflow.
- A leftover found after 5.5 and before the spec leaves the spec branch (writing the merge request, the 5.8 merge and close) can be added to the spec's backlog list.
- A leftover for a spec already in the Done folder can be added to its backlog list from the main session, as one guarded, logged write.
- Every other backlog write is still denied as today: sub-agents never, and no step outside the ones above.

**Downstream:** asked in the first questioning ask

**Tools and technologies:** asked in the first questioning ask

**Gotchas:** asked in the first questioning ask

**Not asked for:** re-opening a `done` spec; editing anything under the Done folder; changing how discovered work is assessed or routed before sign-off; the CAP-011 wording that says 5.7 refuses open backlog items (a separate doc fix); `pr-quality`'s base branch (`origin/main`) and the missing 00.27 section.

**Original request:** GitHub issue #6, "Leftovers found at the end of a spec can't be added to the work backlog": "If something is left over and needs recording, the finishing step should be able to record it. That covers the pre-merge `pr-quality` check, writing the MR, and the merge and close in 5.8. It also covers a spec already in the Done folder."

Revisions: first restatement.

Agreement: pending, asked in the first questioning ask

## 2026-11-22 Assumed: where the done-spec case sits in the guard's order

- Step: 0.3.8
- Question: if the guard gains a case for a `done` spec's backlog list, where in its allow order does it go?
- Answer taken: last: after the sub-agent deny, the 00.26/5.9 origin-step rule and the 0.1.4 seed rule, and only when the origin spec's status is `done` (top level or Done folder). Every write the guard allows today is still allowed by the same rule.
- Why safe to assume: placing it last cannot change any existing verdict (`check-write.sh:263-292`); the ordered-chain lesson from retrospective 00010 asks for the position to be settled in the loop, so it is logged here for veto.

## 2026-11-22 Assumed: the pr-quality report shape

- Step: 0.3.8
- Question: how does pr-quality give sign-off a disposition per finding, given it may not reference feature-workflow (D1)?
- Answer taken: its consolidated report gains one line per finding, `Recommended: fix | keep for later | drop (<reason>)`, and it writes the report to a path the caller names (`--out <path>`), returning it as today when none is named. Sign-off 5.4 passes `artifacts/sign-off-5.4/pr-quality.md`, which it already names.
- Why safe to assume: it is pr-quality's own output and names nothing in feature-workflow; the caller already saves the report there (`sign-off.md:57`). A veto changes the line's wording only.

## 2026-11-22 Assumed: numbering and origin node of a late line

- Step: 0.3.8
- Question: what `B<n>` and origin node does a line added after 5.7 carry?
- Answer taken: the next number after the highest `B<n>` on the list (1 when the list is new), and the node it was found at: `5.8` during the merge and close, `done` for a spec already in the Done folder.
- Why safe to assume: it keeps the template's line shape (`assets/work-backlog.md:3-17`) and `move-to-done.sh --check`'s pattern; only the node value is new, and the template's node is free text today.

## 2026-11-22 Assumed: committing a late line

- Step: 0.3.8
- Question: where is a line added after 5.7 committed?
- Answer taken: before the 5.8 move, with the spec's other workflow data on the spec branch (`commit-workflow-data.sh`); after the move, on the branch the main checkout is on, as its own commit `chore(workflow): keep <B<n>> for later from <NNN-slug>`.
- Why safe to assume: the list lives under `.workflow/specs/work-backlog/`, outside the Done folder, so no Done-folder file changes; the commit follows the existing workflow-data pattern.

## 2026-11-22 Questioning round 1

- Offered for veto: Assumed: where the done-spec case sits in the guard's order; Assumed: the pr-quality report shape; Assumed: numbering and origin node of a late line; Assumed: committing a late line; vetoed: none

**Q1. Pass this deeper prompt on as written?**

- Why now: the Deeper prompt entry's agreement was pending (0.3.22).
- Options: A: yes · B: change it
- Recommended: A
- Answer: "Yes to all"
- Decision: **D2** the deeper prompt is agreed as written.

**Q2. Downstream?** Options: none known · name them. Recommended: none known. Answer: "Yes to all". Decision: **D3** none known.

**Q3. Tools and technologies?** Options: no preference · name them. Recommended: no preference. Answer: "Yes to all". Decision: **D4** no preference.

**Q4. Gotchas?** Options: none known · name them. Recommended: none known. Answer: "Yes to all". Decision: **D5** none known.

**Q5. For a `done` spec, allow one backlog write: the main session appends exactly one well-formed `- [open] B<n>` line with the next number, nothing else changed, before and after the Done folder move?**

- Why now: the guard denies every route once the spec is `done` (`codebase-map.md`, Not found).
- Options: A: append-only rule judged on the change · B: a "record leftovers" sub-step in 5.8 (misses Done-folder specs) · C: let `status-transition.sh` set one step on a `done` spec (reopens a closed status)
- Recommended: A, because no step marker exists for a done spec and the guard can judge the content itself (`check-write.sh:263-292`, `--proposed`).
- Answer: "Yes to all"
- Decision: **D6** the guard allows, for an origin spec whose status is `done`, a main-session write that appends exactly one well-formed `- [open]` line with the next `B<n>` and changes nothing else; checked last.

**Q6. Each 5.4 pr-quality finding becomes a waiting discovered-work item carried by the 5.5 list question, and 5.9 records "keep for later" rulings?**

- Why now: nothing turns a 5.4 finding into a `to ask` entry (`codebase-map.md`, Not found).
- Options: A: yes, through the existing ruling list · B: keep PR #2's routing (known gaps, change request) and use only D6 after sign-off
- Recommended: A, because it reuses the 5.5 list; "fold in" still means a change request.
- Answer: "Yes to all"
- Decision: **D7** at 5.4 each pr-quality finding becomes a `to ask` discovered-work entry with pr-quality's recommended disposition; the 5.5 list question carries it; 5.9 applies the ruling.

Facts looked up instead of asked (0.3.10): None.

## 2026-11-22 Deeper prompt

**What this changes:** Discovered work found at the end of a spec can always be recorded on its work-backlog list: the findings of the 5.4 `pr-quality` check reach the 5.5 ruling list so the stakeholder can keep them for later, and a leftover found after 5.5, during the merge and close, or once the spec sits in the Done folder, has a guarded way onto the list.

**Why:** Today the write guard admits backlog writes only at 00.26 and 5.9, a `done` spec's step cannot change and the Done folder move deletes `.step`, so kept work ended up in a notes file outside the repo (Commonplace spec 00046, B4 and B5).

**Ask:** Make sure no piece of work the stakeholder chooses to keep for later is ever lost or kept outside the workflow, whatever point of a spec's life it is found at, without weakening the guard for every other write.

**Goals:**
- A `pr-quality` finding at 5.4 can be ruled "keep for later" at 5.5 and is on the spec's backlog list after 5.9.
- `pr-quality` gives each finding a recommended disposition in a report file sign-off can read, with no reference to feature-workflow.
- A leftover found after 5.5 and before the spec leaves the spec branch (writing the merge request, the 5.8 merge and close) can be added to the spec's backlog list.
- A leftover for a spec already in the Done folder can be added to its backlog list from the main session, as one guarded, logged write.
- Every other backlog write is still denied as today: sub-agents never, and no step outside the ones above.

**Downstream:** none known

**Tools and technologies:** no preference

**Gotchas:** none known

**Not asked for:** re-opening a `done` spec; editing anything under the Done folder; changing how discovered work is assessed or routed before sign-off; the CAP-011 wording that says 5.7 refuses open backlog items (a separate doc fix); `pr-quality`'s base branch (`origin/main`) and the missing 00.27 section.

**Original request:** see the first Deeper prompt entry (GitHub issue #6).

Revisions: Downstream, Tools and technologies and Gotchas filled from Questioning round 1.

Agreement: agreed in Questioning round 1

## 2026-11-22 Assumed: how the guard sees a done spec

- Step: 0.3.18
- Question: the backlog rule reads only `$WF_SPECS/<name>/.step` and no `status`; after 5.7 the step is 5.7, after 5.8 the spec is under `done/` with no `.step` (`codebase-map.md`, Module audit gaps). How does the D6 case find a done spec?
- Answer taken: it reads `status:` from `spec.md` frontmatter with a sed/awk read (no yq, so the branch keeps running before `require_yq`), at `$WF_SPECS/<name>/spec.md` and then `$WF_SPECS_DONE/<name>/spec.md`, in the checkout that holds the path; the case applies only when that status is `done`. The final deny message stops telling a done spec to set 00.26 or 5.9 and names the append rule instead.
- Why safe to assume: no new dependency; the two lookup paths are the two places a done spec can be (spec branch before and after the move, main before the merge).

## 2026-11-22 Assumed: the hooks pass the proposed content for a backlog path

- Step: 0.3.18
- Question: the exactly-one-line check needs old and proposed content, and the hooks decide whether to pass `--proposed`. Change the hooks?
- Answer taken: yes: `workflow-write-guard.sh` and `codex-write-guard.sh` pass `--proposed` for a work-backlog path as they do for spec.md; with no proposed content the done-spec case denies (fails closed). The hooks module changes only to match, like tests.
- Why safe to assume: it extends an existing hook behaviour to one more path class, and failing closed keeps every other write as today. A veto drops the content check and narrows D6.

## 2026-11-22 Assumed: a done spec with no list yet

- Step: 0.3.18
- Question: may the D6 case create a done spec's list when none exists?
- Answer taken: yes: a new file whose content is exactly the template heading block plus one well-formed `- [open] B1` line.
- Why safe to assume: the template is fixed text, so the guard can compare against it; otherwise the first leftover of a spec with no list could never be kept.

## 2026-11-22 Assumed: 00.26 for a done spec

- Step: 0.3.18
- Question: 00.26's step calls exit 2 for a done spec. How does discovered work record a leftover then?
- Answer taken: 00.26 gains a "done spec" variant: skip both step calls, keep the concept match against the shelf and open lines, and write the line through the D6 rule.
- Why safe to assume: it reuses 00.26's own checks; only the step calls are skipped, and the guard enforces the rest.

## 2026-11-22 Assumed: how a 5.4 pr-quality finding is classed

- Step: 0.3.18
- Question: discovered work has no 5.x route for "current work", and 5.4 fixes nothing. What class does a pr-quality finding on this spec's own lines get?
- Answer taken: every 5.4 pr-quality finding is recorded `to ask`, class from its kind (convoluted, scope-expanding or out of scope), with pr-quality's recommendation mapped: fix → fold in, keep for later → keep, drop → drop. The current-work shortcut does not apply at 5.4.
- Why safe to assume: it follows D7 and the existing "fold in = change request" route; nothing is fixed without the stakeholder seeing it.

## 2026-11-22 Assumed: committing a line after the merge

- Step: 0.3.18
- Question: `commit-workflow-data.sh` refuses off the spec branch, which 5.8 deletes. How is a line added after the merge committed?
- Answer taken: with `git commit -m "chore(workflow): keep B<n> for later from <NNN-slug>" -- .workflow/specs/work-backlog/<NNN-slug>.md` on the main checkout's branch, as discovered-work's done-spec variant says; before the move, `commit-workflow-data.sh` as today. Supersedes the second half of "Assumed: committing a late line" only in naming the command.
- Why safe to assume: a pathspec commit touches only the one list file; pushing stays the stakeholder's call.

## 2026-11-22 Questioning round 2

- Offered for veto: Assumed: how the guard sees a done spec; Assumed: the hooks pass the proposed content for a backlog path; Assumed: a done spec with no list yet; Assumed: 00.26 for a done spec; Assumed: how a 5.4 pr-quality finding is classed; Assumed: committing a line after the merge; vetoed: none

**Q1. After the 5.8 move, what records the stakeholder's "keep for later" ruling for a leftover?**

- Why now: the module audit found nothing may write into the spec folder after the move, design-log included (`codebase-map.md`, Module audit constraint).
- Options: A: the line itself, after a ruling in chat; before the move the design log gets its usual entry · B: allow one design-log append in the Done folder
- Recommended: A, because it keeps the Done folder closed (Not asked for) and the stakeholder still rules first.
- Answer: "The line itself (Recommended)"
- Decision: **D8** the stakeholder rules in chat before any late append; after the move the line's Evidence ends `kept by the stakeholder at <node>, <date>` and is the record; before the move the design log gets the usual Discovered work entry and `Ruling:` line.

**Q2. Fix the template's "never reused" B<n> wording here?** (scope gate, module-audit out-of-scope line)

- Options: A: fix it here (one template comment line) · B: shelve it
- Recommended: A
- Answer: "Fix it here (Recommended)"
- Decision: **D9** the template says `B<n>` is the highest number on the list plus one; folded into this spec. The audit's other out-of-scope line (the done-spec deny message) is already in scope ("Assumed: how the guard sees a done spec").

**Q3. Is this the settled design?**

- Options: A: yes · B: change it
- Recommended: A
- Answer: "Yes (Recommended)"
- Decision: **D10** settled design: 5.4 pr-quality findings, each with pr-quality's recommended disposition, become `to ask` items on the 5.5 list and 5.9 keeps the ones ruled keep; for a done spec, before or after the Done folder move, the guard allows one main-session write appending exactly one well-formed open line with the next `B<n>`, after the stakeholder rules keep in chat; every other backlog write is denied as today. One feature; light path fails on footprint.

Facts looked up instead of asked (0.3.10): None.

## 2026-11-22 Impact classification

| Part | Classification | Note |
| --- | --- | --- |
| `check-write.sh` backlog rule | extend | done-spec append case, checked last; done-spec status read; deny message; see data-model.md § Backlog write rule |
| Write-guard hooks (`workflow-write-guard.sh`, `codex-write-guard.sh`) | extend | pass `--proposed` for a work-backlog path |
| Sign-off 5.4 (`modules/sign-off.md`) | refactor | pr-quality findings become `to ask` entries instead of Known gaps only |
| Sign-off 5.8 | extend | how a leftover found while merging is recorded (D6, D8) |
| Discovered work 00.26 (`modules/discovered-work.md`) | extend | done-spec variant: no step calls, line through the D6 rule, commit command |
| Guarded-writes table (`references/conventions.md`) and the other five places naming backlog steps | extend | name the done-spec case |
| Work-backlog template (`assets/work-backlog.md`) | refactor | `B<n>` is the highest plus one (D9); names the done-spec case |
| pr-quality report (`.agents/skills/pr-quality/SKILL.md`) | extend | `--out <path>`; `Recommended:` line per finding |
| `move-to-done.sh`, `status-transition.sh`, `commit-workflow-data.sh` | unchanged | done stays terminal; the check already accepts open lines |
| Work-backlog line shape | unchanged | origin node values `5.8` and `done` are new values of the free-text node |

## 2026-11-22 Assumed: Phase 1 targets

- Step: 1.1
- Question: what thresholds for size, errors and coverage, which the spec and rules do not give?
- Answer taken: both ADR-0004 load budgets as targets; the implementation resume is at 54,993 of 55,000 bytes and `references/conventions.md` counts toward it, so the guarded-writes table change must not grow that file (trim elsewhere in it). Errors: the done-spec case fails closed. No coverage number.
- Why safe to assume: the budgets come from an ADR; failing closed is the existing hook behaviour (`workflow-write-guard.sh:98`).

## 2026-11-22 Phase 1: tests in tasks?

- Step: 1.1
- The spec adds a new capability (CAP-019), so 1.2 builds the journey checks under `test-harness`. No browser suite: the project has no e2e profile.

## 2026-11-22 Discovered work: Phase 1 build notes (current work)

- Found at: step 1.2 by implementation (phase-1-test-harness, `artifacts/phase-1-test-harness/implementation.yaml`). Kind: decision
- Problem and evidence: (1) the template's line pattern `\([0-9.]+[^)]*\)` (`assets/work-backlog.md:15`) rejects origin node `(done)`, which "Assumed: numbering and origin node of a late line" allowed; (2) `tests/lint/pr-quality-docs.sh:102-103` asserts "under Known gaps" in 5.4, which D7 removes; (3) the brief's "template as shipped" and 00.26's created list (`discovered-work.md:148`: comment and example deleted) disagree.
- Assessment and ruling: current work, simple, inside this spec's own decisions; settled here, no stakeholder question. (1) A late line uses origin node `5.8` both before and after the Done folder move; supersedes the `done` value in "Assumed: numbering and origin node of a late line". (2) The task that rewrites 5.4 updates that check in the same change. (3) A created list is what 00.26 creates: the template's first line with `<NNN-slug>` filled in, a blank line, then the `B1` line; the guard task uses the same shape.

## 2026-11-22 Assumed: the seams under test

- Step: 1.2 (2.3 rules)
- Question: which interface does each slice's tests drive?
- Answer taken: T1 `check-write.sh --cwd --path --proposed` (JRN-001 to JRN-003 in `tests/scripts/check-write-paths.sh`): catches every verdict of the backlog rule, misses hook payload building. T2 the step-file text read by `tests/lint/done-folder-docs.sh` (JRN-006): catches missing wording, misses an agent following it. T3 the hooks fed Edit and apply_patch payloads (JRN-005 in `tests/hooks/write-guards.sh`, `tests/hooks/codex-adapters.sh`): catches whether `--proposed` reaches the guard. T4 `pr-quality/SKILL.md` text read by `tests/lint/pr-quality-docs.sh` (JRN-006), which also holds the 5.4 checks, so T4 runs after T2.
- Why safe to assume: all existing seams, the highest that reach each behaviour.

## 2026-11-22 Breakdown quiz

- Asked at: 1.2, beside the harness build
- Slices: approved as shown. T1 guard rule (feature-workflow, shell-scripts; `check-write.sh`, `status-transition.sh` header; M; JRN-001 to JRN-003). T2 step docs (feature-workflow, agent-docs; `sign-off.md`, `discovered-work.md`, `conventions.md`, `assets/work-backlog.md`, `tests/lint/pr-quality-docs.sh:102-103`; M; JRN-006 in `done-folder-docs`). T3 hooks pass `--proposed` (hooks, shell-scripts; S; JRN-005; after T1). T4 pr-quality report (standalone-skills, agent-docs; S; JRN-006 in `pr-quality-docs`; after T2).
- Edges, parallel_with and hitl modes: approved; T3 depends on T1, T4 on T2; all afk; two waves.
- Offered for veto: Assumed: Phase 1 targets; Assumed: the seams under test; vetoed: none
- Size: within the project defaults: 4 tasks, about 10 predicted files
- Decision: **D11** four tasks in two waves as shown. Answer: "Approve (Recommended)"

## 2026-11-22 Task PRs skipped

- Step: 3.16. `task_review` is `pr`, but `gh` is not installed, so task PRs are skipped before any push; tasks merge locally with `pr: null`.

- 2026-11-22 3.14: browser gate skipped; no e2e-browser profile. Added a Later requests line to [.workflow/deferred/browser-suite.md](../../../deferred/browser-suite.md).

## 2026-11-22 Triage, review pass 1

| Id | Source lens | Finding | Location | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- | --- |
| F1 (RS-1) | review-standards | A comment says what the `PRQ_BULLET` awk does and gives no reason (readable-code R3) | `tests/lint/pr-quality-docs.sh:114` | low | Line 114 reads "The PR quality bullet runs from its own line to the next bullet, heading or unindented line." above the awk that does exactly that | patch (T2, readable-code: delete the comment) |
| F2 (review-standards, not_checked) | review-standards | The 00.26 done-spec variant says "Step 2 runs as written", but step 2's duplicate branch appends a record to `design-log.md`, which after the Done folder move is denied (every write under `specs/done/**`) | `.agents/skills/feature-workflow/modules/discovered-work.md:158` (and :143-146) | medium | `discovered-work.md:146` "Then append the one-line duplicate record to `design-log.md`"; `check-write.sh:241-244` denies any Write/Edit under the Done folder; `discovered-work.md:158` keeps step 2 unchanged for a done spec | patch (T2: the done-spec variant says that after the move a duplicate match writes nothing to `design-log.md` and the agent tells the stakeholder which shelf file or open line already holds it) |

review-targets: 0 findings; Implementation resume load 54991 bytes (pass), New-feature start load 41390 bytes (pass), Errors and Coverage not measurable. review-end-state: 0 findings.

Failed lenses: none
Gaps: live Codex apply_patch against `codex_patch_apply` (review-end-state, review-standards; a real Codex run appending a backlog line would settle it; mismatches fail closed); a post-merge commit of a late line in a target project with its own host guards or branch rules (review-end-state; a dry run in such a project); live Claude Edit/Write payloads to a work-backlog path, exercised only by fixtures (review-end-state); a done spec's list with CRLF endings or a trailing blank line may be denied by the exact comparison (review-end-state; fails closed; a probe with such a list); PROVENANCE.md's pr-quality row still says 1.4.0 (review-standards; no rule requires it to track the version).
Outcome: rework 1 of 5

- 2026-11-22 Rework 1 merged (F1, F2 fixed in T2, mini-review pass). The 3.9 gate reused the wave-2 record although the rework changed tracked files, so the whole harness was run by hand on the spec branch: `TOTAL passed=4961 failed=0` (81 suites). No verified high patch, so no review pass 2 (review-triage step 1); on to sign-off.

## 2026-11-23 Discovered work: pr-quality findings at sign-off (5.4)

Report: [artifacts/sign-off-5.4/pr-quality.md](artifacts/sign-off-5.4/pr-quality.md). Each line is one entry: found at step 5.4 by pr-quality; kind; problem and evidence; assessment `to ask (<class>)` with the recommendation mapped from its `Recommended:` line (fix → fold in, keep for later → keep for later, drop → drop).

- `check-write-size` (refactor): `check-write.sh` grew from 291 to 350 code lines, over the 300 threshold, with the new helpers at :176-225 and the done-spec branch at :351-371. to ask (convoluted), recommended fold in.
- `codex-add-helper` (refactor): `codex-write-guard.sh:144` repeats the spec.md Add branch at :157-161, only one checking errors. to ask (convoluted), recommended fold in.
- `late-line-commit-route` (bug): `discovered-work.md:158-163` (cited at `sign-off.md:289`) bypasses `commit-workflow-data.sh` with a wrong claim; the script accepts `specs/done/NNN-slug` until the merge. to ask (convoluted), recommended fold in.
- `data-model-origin-node` (bug): `data-model.md:11,52` still allows origin node `done`; shipped docs use `5.8` only. to ask (convoluted), recommended fold in.
- `commit-route-assumption` (bug): `design-log.md:74` "Assumed: committing a late line" names the main checkout before the merge; the module (spec checkout until the merge) is right. to ask (convoluted), recommended fold in.
- `asks-nothing-drift` (bug): `sign-off.md:92` and `PLAN/decision-flow-reference.md:489` say every step after 5.5 asks nothing, and `PLAN/decision-flow-reference.md:42,117` list backlog writes at 00.26, 5.9 and 0.1.4 only. to ask (convoluted), recommended fold in.
- `tests-readme-drift` (bug): `tests/README.md:58`, `tests/scripts/check-write-paths.sh:5` say "00.26 or 5.9 only"; `tests/README.md:98` calls `_codex-patch.sh` only a parser. to ask (convoluted), recommended fold in.
- `late-line-subject` (bug): `sign-off.md:288` prescribes `Workflow data for NNN-slug: keep B<n> for later`, `discovered-work.md:162` `chore(workflow): keep B<n> for later from <NNN-slug>`. to ask (convoluted), recommended fold in.
- `shared-status-reader` (refactor): `check-write.sh:176-183` `frontmatter_status` duplicates `session-start-resume.sh:130-136` `raw_status`, differing on `status: done#x`; a shared `wf_frontmatter_status` in `.agents/lib/workflow-paths.sh` would serve both. to ask (out of scope), recommended keep for later.
- `backlog-regex-copies` (refactor): the line regex is still hand-typed in `move-to-done.sh:65` and `tests/scripts/install-workflow-data.sh:38`. to ask (out of scope), recommended keep for later.
- `codex-profile-proposed` (bug): `codex-write-guard.sh` classifies paths itself, so `check-write.sh:484` never checks the "only `## Toolchain` may change" profile rule on Codex (no `--proposed`); building proposed content for every path would fix it. to ask (scope-expanding), recommended keep for later.
- `sign-off-blocking-wording` (refactor): `sign-off.md:108` "the pr-quality result (its blocking findings ...)" matches no pr-quality field. to ask (out of scope), recommended keep for later.
- `pr-quality-drops` (refactor): unused `BC()` (`check-write-paths.sh:30`), `abs_path` and leftover locals in `codex-write-guard.sh:97-100,140-141`, `status-transition.sh` size, the `_codex-patch.sh` awk size, T3's unlisted `_codex-patch.sh`, `assetlist.md:162`, `checklist.md:236`, `GLOSSARY.md:202`, `check-write.sh:333` wording, test-side mirrors, and the `73ec8c7` "Claude guard" body. to ask (out of scope), recommended drop.
- Duplicate discovered work: workflow-prescribed commit subjects are not Conventional Commits (pr-quality commit hygiene, MEDIUM) matches `00014-tracker-issue-spec-ids.md` B2; existing line stands.

## 2026-11-23 Sign-off: stakeholder approval (5.5)

- Offered for veto: no assumptions
- Approval: yes: "Approve both (Recommended)"
- PR description: approved as shown
- Proposals: all approved: "Approve all (Recommended)"
- Ruling: check-write-size: fold in. Asked at 5.5.
- Ruling: codex-add-helper: fold in. Asked at 5.5.
- Ruling: late-line-commit-route: fold in. Asked at 5.5.
- Ruling: data-model-origin-node: fold in. Asked at 5.5.
- Ruling: commit-route-assumption: fold in. Asked at 5.5.
- Ruling: asks-nothing-drift: fold in. Asked at 5.5.
- Ruling: tests-readme-drift: fold in. Asked at 5.5.
- Ruling: late-line-subject: fold in. Asked at 5.5.
- Ruling: shared-status-reader: keep for later. Asked at 5.5.
- Ruling: backlog-regex-copies: keep for later. Asked at 5.5.
- Ruling: codex-profile-proposed: keep for later. Asked at 5.5.
- Ruling: sign-off-blocking-wording: keep for later. Asked at 5.5.
- Ruling: pr-quality-drops: dropped. Asked at 5.5.
- Retrospective lessons: recorded as drafted: "Record as drafted (Recommended)"
- Concerns for the retrospective: none
- Follow-up: none

## 2026-11-23 Change request (5.6)

- Request: the eight items ruled fold in at 5.5, as one change request: "As recommended (Recommended)" — check-write-size, codex-add-helper, late-line-commit-route, data-model-origin-node, commit-route-assumption, asks-nothing-drift, tests-readme-drift, late-line-subject (problems and evidence in "Discovered work: pr-quality findings at sign-off (5.4)").
- Nothing else from 5.5 is applied yet: P1 stays `proposed`, the four keep-for-later rulings and the lessons wait for the next 5.5, where these answers are the recommended ones.
Outcome: loop back (5.6 change request)

## 2026-11-29 Questioning round 3

- Seed: the 5.6 change request (the eight items ruled fold in at 5.5).
- Offered for veto: no assumptions

**Q1. check-write-size: where does the done-spec check go so `check-write.sh` drops under pr-quality's 300 code-line guideline?**

- Why now: moving only the three new helpers leaves about 310 code lines; the whole done-spec check (helpers and branch, about 55 lines) must move (fact-lookup Q1, Q2).
- Options: A: a sibling file sourced by `check-write.sh`, `.agents/skills/feature-workflow/scripts/_done-backlog.sh` · B: a new `.agents/lib/` file through 3.2 integration · C: leave it at 350 and log 300 as a guideline only
- Recommended: A, because only `check-write.sh` uses it (not shared code, `.workflow/profiles/shell-scripts.md:8`), the `skills/feature-workflow` folder line installs it (`.agents/install-manifest.txt:19`), and no integration is needed.
- Answer: "Sibling helper (Recommended)"
- Decision: **D12** the done-spec check (`frontmatter_status`, `backlog_line_pattern`, `done_list_append_problem` and the done-spec branch, as one function) moves to `.agents/skills/feature-workflow/scripts/_done-backlog.sh`, sourced by `check-write.sh`; `check-write.sh` ends under 300 code lines counted as `pr-quality/modules/complexity-analysis.md:12-13` says.

**Q2. Is this the settled design?**

- Options: A: yes · B: change it
- Recommended: A
- Answer: "Yes (Recommended)"
- Decision: **D13** fold in the eight items as their findings say: (1) D12; (2) `codex-write-guard.sh` gets one helper for the spec.md Add branch, error-checked; (3) a late line's commit goes through `commit-workflow-data.sh` until the merge, in `discovered-work.md` and `sign-off.md`; (4) `data-model.md` allows origin node `5.8` only; (5) a design-log entry supersedes "Assumed: committing a late line" with the spec checkout until the merge; (6) `sign-off.md:92` and `PLAN/decision-flow-reference.md` name the late-line ask and the 5.8 / done-spec backlog writes; (7) `tests/README.md` and the `check-write-paths.sh` header name the done-spec case and `_codex-patch.sh`'s role; (8) one late-line commit subject, `Workflow data for NNN-slug: keep B<n> for later`, as `commit-workflow-data.sh` writes it. Everything else in the spec stands.

Facts looked up instead of asked (0.3.10): the 300 threshold is a pr-quality heuristic only (`.agents/skills/pr-quality/modules/complexity-analysis.md:9,12-13`), not in `.workflow/rules.md` or the shell-scripts profile; `check-write.sh` is 350 code lines (main 291); `.agents/lib/**` is shared core changed only through integration (`.workflow/rules.md:101,109`); no skill script sources a sibling yet, and the profile forbids only sourcing across skills (`.workflow/profiles/shell-scripts.md:8`); no test counts the script's lines or calls its functions.

## 2026-11-29 Supersedes: Assumed: committing a late line

- Supersedes "Assumed: committing a late line" (its main-checkout claim before the merge).
- A late line is committed in the spec checkout through `commit-workflow-data.sh` until the merge, and in the main checkout after it (D13 item 5; matches `modules/discovered-work.md`).

## 2026-11-29 Impact classification (5.6 change request)

| Part | Classification | Note |
| --- | --- | --- |
| `scripts/_done-backlog.sh` | create | the done-spec check as one function, sourced by `check-write.sh` (D12) |
| `check-write.sh` backlog rule | refactor | sources `_done-backlog.sh`; under 300 code lines; verdicts unchanged |
| `codex-write-guard.sh` spec.md Add branch | refactor | one error-checked helper for both Add branches |
| `modules/discovered-work.md` 00.26 done-spec variant, `modules/sign-off.md` 5.8 | refactor | late line committed through `commit-workflow-data.sh` until the merge; one commit subject |
| `modules/sign-off.md:92`, `PLAN/decision-flow-reference.md` | refactor | name the late-line ask and the 5.8 / done-spec backlog writes |
| `tests/README.md`, `tests/scripts/check-write-paths.sh` header | refactor | name the done-spec case and `_codex-patch.sh`'s role |
| `data-model.md`, design log | refactor | origin node `5.8` only; supersede "Assumed: committing a late line" (done at 0.4) |
| Backlog write rule verdicts, line shape, `commit-workflow-data.sh` | unchanged | |

## 2026-11-29 Assumed: the change-request audit's out-of-scope lines

- Step: 0.4.6
- Question: the module audit's three Out of scope noticed lines: `tests/hooks/codex-adapters.sh:2` calls `_codex-patch.sh` only a parser; `sign-off.md:3` says sign-off asks once (5.5); `check-write.sh:333` invalid-name deny names only 00.26 or 5.9.
- Answer taken: the first two are the same drift as D13 items 7 and 6, one line away, so they are fixed with them; the third was in the `pr-quality-drops` group the stakeholder dropped at 5.5 ("`check-write.sh:333` wording"), so it stays dropped. No shelf file.
- Why safe to assume: no new work: the first two finish what D13 rules, and the third repeats a 5.5 ruling. The audit's gaps (Codex fail-closed and `$TMP/body`, `--cwd` for the 5.8 commit, no test of a Done folder spec dir, the `Called by` header) are how D13 items 2 and 3 are built, not new scope.

## 2026-11-29 0.4.7 conflict check (5.6 change request)

- Goal: no conflict; the change request adds no capability and changes no verdict.
- Placement: no conflict; `_done-backlog.sh` sits in feature-workflow's own `scripts/`, outside shared core.

## 2026-11-29 Assumed: the change-request seams under test

- Step: 1.2 (2.3 rules)
- Question: which interface does each change-request slice's tests drive?
- Answer taken: T5 `check-write.sh --cwd --path --proposed` (JRN-001 to JRN-004 unchanged in `tests/scripts/check-write-paths.sh`) plus `commit-workflow-data.sh <spec-dir> -m` (JRN-007 in `tests/scripts/commit-workflow-data.sh`): catches a changed verdict and a refused Done folder commit, misses the code-line count (the size target measures it). T6 the Codex hook fed apply_patch payloads (JRN-005, JRN-008 in `tests/hooks/codex-adapters.sh`): catches the shared helper's verdicts and fail-closed Add, misses a live Codex run. T7 the step-file text read by `tests/lint/done-folder-docs.sh` (JRN-006, JRN-009): catches missing wording, misses an agent following it.
- Why safe to assume: all existing seams, the highest that reach each behaviour, the same as the first build's.

## 2026-11-29 Breakdown quiz (5.6 change request)

- Asked at: 1.2, beside the Phase 1 harness build
- Offered for veto: Assumed: the change-request audit's out-of-scope lines; Assumed: the change-request seams under test; vetoed: none
- Slices: approved as shown. T5 done-spec check into `scripts/_done-backlog.sh`, plus the `commit-workflow-data.sh` "Called by" header and the `check-write-paths.sh` header (feature-workflow, shell-scripts; S; JRN-001 to JRN-004, JRN-007). T6 one error-checked Codex helper for the spec.md Add and backlog add, plus the `codex-adapters.sh` header (hooks, shell-scripts; S; JRN-005, JRN-008). T7 late-line docs: 00.26 and 5.8 commit through `commit-workflow-data.sh --cwd` under one subject, `sign-off.md:3,92`, `PLAN/decision-flow-reference.md`, `tests/README.md` (feature-workflow, agent-docs; S; JRN-006, JRN-009).
- Edges, parallel_with and hitl modes: approved; no edges, no overlaps; all afk; one wave.
- 2.2 specifiable: yes, every slice from D12 and D13.
- Size: within the project defaults: 7 tasks (T1-T4 done), about 17 predicted non-test files
- Decision: **D14** three tasks T5-T7 in one wave as shown. Answer: "Approve (Recommended)"

## 2026-11-30 Assumed: edges from the change-request tasks to done tasks

- Step: 2.5
- Question: `task-waves.sh` implied edges T1 -> T5, T3 -> T6 and T2 -> T7 (the same predicted files). Add them, or take them back to the quiz?
- Answer taken: add them as `depends_on`. Waves come out T5 and T7 in wave 2 and T6 in wave 3, not the one wave D14 approved: T6 waits for the T5 and T7 merges, but no task waits on unfinished work.
- Why safe to assume: the blockers are all `done`, so the edges only order merges; the slices, files and sizes D14 approved are unchanged.

- 2026-11-30 3.4 T6: the spec.md Update path had the same fail-open as the Add path (deny JSON written into `$TMP/body` under bash 3.2); T6 fixed it on the lines it was already changing and added a negative check at the same seam. Current work on this task's own lines, not discovered work.

- 2026-11-30 3.14: browser gate skipped after the change-request wave; no e2e-browser profile. Added a Later requests line to [.workflow/deferred/browser-suite.md](../../../deferred/browser-suite.md).

- 2026-11-30 4.1: the first review cycle's pass files moved to `artifacts/review-cycle-1/pass-1/`, so the change-request cycle's pass 1 does not overwrite them.

## 2026-11-30 Triage, review pass 1 (5.6 change request cycle)

| Id | Source lens | Finding | Location | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- | --- |
| F3 (RS-1) | review-standards | RL-008 repeated: the late-line logging and commit rule has two homes; sign-off 5.8 keeps a paraphrased copy of 00.26's done spec variant (before-move entry, Evidence suffix, both `commit-workflow-data.sh` commands, the "until the merge" meaning) beside its pointer, and each defers to the other | `.agents/skills/feature-workflow/modules/sign-off.md:286-290`; `modules/discovered-work.md:158-171` | medium | Read both: 5.8's three bullets repeat 00.26's step 4, commit commands and "Until the merge" paragraph; RL-008 (`.workflow/review-lessons.md:60-63`) names this shape; the two drifted once already (5.4 `late-line-subject`, `late-line-commit-route`). Harm is to doc editors (a later edit to one misses the other); the copies agree today | patch (T7: give the rule one home in 00.26's done spec variant; cut 5.8 to the chat ruling plus one pointer; move the JRN-009 5.8 check in `tests/lint/done-folder-docs.sh` to that pointer) |
| F4 (RS-2) | review-standards | `_done-backlog.sh` added under `.agents/` without a PROVENANCE.md entry | `PROVENANCE.md` (feature-workflow row) | low | `.workflow/rules.md` Cross-cutting policy: "Adding, vendoring or removing anything under `.agents/`: update `PROVENANCE.md` in the same change"; the lens's loop prints `MISSING _done-backlog.sh`, the other 22 scripts listed | patch (T5: add `_done-backlog.sh` to the feature-workflow row beside `check-write.sh`) |
| F5 (RS-3) | review-standards | No suite runs shellcheck on `_done-backlog.sh`; `shellcheck -x` follows the source line without reporting the sourced file's warnings | `tests/scripts/check-write-paths.sh` (final `shellcheck_files` call) | low | `.workflow/profiles/test-harness.md` Mini-review checklist: "A new or changed script has a suite ending in a `shellcheck_files` assertion over its components"; the lens's planted SC2034/SC2086 passed the suite. The profile lint key does shellcheck it, so the harm is a suite-only blind spot | patch (T5: add `"$SRC/scripts/_done-backlog.sh"` to that `shellcheck_files` call) |

review-targets: 0 findings; Implementation resume load 54991 bytes (pass), New-feature start load 41390 bytes (pass), `check-write.sh` size 294 code lines (pass); Errors and Coverage not measurable. review-end-state: 0 findings; JRN-001 to JRN-009 pass; full harness 4980/0.

Failed lenses: none
Gaps: the success signal's first half (a 5.4 finding kept at 5.5 becomes an open line after 5.9; settled by this spec's next 5.9, check `.workflow/specs/work-backlog/00020-backlog-after-sign-off.md`) (review-end-state); live Codex `apply_patch` against `codex_patch_apply` (review-end-state, review-standards; a real Codex run appending a backlog line; mismatches fail closed); live Claude Edit/Write payloads to a work-backlog path, fixtures only (review-end-state); a post-merge late-line commit in a target project with its own branch protections or host guards (review-end-state; a dry run in such a project); Errors and Coverage targets not measurable (review-targets); `done_spec_list_verdict` reads eight `check-write.sh` globals, the split cut lines not coupling (review-standards, below 80; passing them as arguments would settle it); the done-spec test fixture copied into two hook suites and the line-check sed mirrored in `check-write-paths.sh` (review-standards, below 80; a loosened-sed probe); `commit-workflow-data.sh` Usage header names only `.workflow/specs/NNN-slug` (review-standards, below 80); PROVENANCE.md pr-quality row still 1.4.0 (review-standards; no rule requires it); the main-checkout late-line subject is not a Conventional Commit (review-standards; D13 item 8, the class is open backlog line `00014-tracker-issue-spec-ids` B2).
Outcome: rework 2 of 5

- 2026-11-30 Rework 2 merged (F3 in T7, F4 and F5 in T5; mini-reviews pass, R4 patched in T7 at 0c98c97). Whole harness by hand on the spec branch: `TOTAL passed=4981 failed=0` (81 suites, `artifacts/gate-3.9-r2/toolchain.txt`). No verified high patch, so no review pass 2 (review-triage step 1); on to sign-off.

## 2026-11-30 Main moved since handoff

- Main: a584f86..7f8e3f8 (main, local; origin/main still a584f86)
- Commit 7f8e3f8 feat(feature-workflow): honest test results (spec 00022, with its task and workflow-data commits)
- File .agents/skills/feature-workflow/modules/sign-off.md +4 -4 (5.4 Tests and CI, Known gaps and the one-task report line)
- File tests/README.md +4 -4 (run-toolchain, run-all-selection and evidence-capture rows, two new suite rows)
- Dry merge (`git merge-tree`) of main into the spec branch: conflicts in `tests/README.md` and `.workflow/deferred/browser-suite.md` (both sides append rows and Later requests lines). Merged into the spec branch before the 5.4 report, so the report follows main's 5.4 text.

## 2026-11-30 Discovered work: pr-quality findings at sign-off (5.4, change request cycle)

Report: [artifacts/sign-off-5.4/pr-quality.md](artifacts/sign-off-5.4/pr-quality.md). Each line is one entry: found at step 5.4 by pr-quality; kind; problem and evidence; assessment `to ask (<class>)` with the recommendation mapped from its `Recommended:` line (fix → fold in, keep for later → keep for later, drop → drop). Items the first sign-off ruled are not repeated.

- `done-spec-check-args` (refactor): `_done-backlog.sh:73` `done_spec_list_verdict` takes no arguments and reads eight `check-write.sh` globals; `check-write.sh:87-88` defines `BACKLOG_TEMPLATE` only for it. to ask (convoluted), recommended fold in.
- `late-line-ask-wording` (bug): `discovered-work.md:43,107` and `PLAN/decision-flow-reference.md:278,293` still say a `to ask` item is asked at 5.5 at the latest / sign-off asks once; a late line is ruled in chat at 5.8. to ask (convoluted), recommended fold in.
- `codex-patch-purpose` (bug): `.agents/hooks/_codex-patch.sh:3-4` Purpose says it only lists paths; it also reads bodies and applies hunks. to ask (convoluted), recommended fold in.
- `done-backlog-source-order` (bug): `_done-backlog.sh:7` says to source it after `die`, `allow` and `deny` exist; `check-write.sh:73-75` sources it before them. to ask (convoluted), recommended fold in.
- `tests-readme-journeys` (bug): `tests/README.md:66,107,117` rows leave out 00020 JRN-007, JRN-008 and JRN-009. to ask (convoluted), recommended fold in.
- `next-backlog-number-copies` (refactor): the highest-`B<n>` lookup in `_done-backlog.sh:42` repeats `install.sh:798-799`, which lacks the `10#` guard and errors on `B08`/`B09`. to ask (out of scope), recommended keep for later.
- `codex-spec-md-nesting` (refactor): `codex-write-guard.sh:171-211` spec.md branch now nests 4 levels. to ask (out of scope), recommended keep for later.
- `pr-quality-drops-2` (refactor): the test copy of the line pattern, the `PLAN` 5.8 route sentence, two frontmatter/template readers in `_done-backlog.sh`, stale T02/T07 task text, the verification-plan deny wording, the `done-folder-docs.sh` header, the `decision-flow.mermaid` edge, `CHANGELOG.md`, and two commit types. to ask (out of scope), recommended drop.

## 2026-11-30 Sign-off: stakeholder approval (5.5, change request cycle)

- Offered for veto: Assumed: edges from the change-request tasks to done tasks; vetoed: none
- Approval: yes: "Approve both (Recommended)"
- PR description: approved as shown
- Proposals: all approved: "Approve all (Recommended)"
- Ruling: done-spec-check-args: fold in. Asked at 5.5.
- Ruling: late-line-ask-wording: fold in. Asked at 5.5.
- Ruling: codex-patch-purpose: fold in. Asked at 5.5.
- Ruling: done-backlog-source-order: fold in. Asked at 5.5.
- Ruling: tests-readme-journeys: fold in. Asked at 5.5.
- Ruling: next-backlog-number-copies: keep for later. Asked at 5.5.
- Ruling: codex-spec-md-nesting: keep for later. Asked at 5.5.
- Ruling: pr-quality-drops-2: dropped. Asked at 5.5.
- Retrospective lessons: recorded as drafted: "Record as drafted (Recommended)"
- Concerns for the retrospective: none
- Follow-up: none

## 2026-11-30 Change request (5.6)

- Request: the five items ruled fold in at 5.5, as one change request: "As recommended (Recommended)" — done-spec-check-args, late-line-ask-wording, codex-patch-purpose, done-backlog-source-order, tests-readme-journeys (problems and evidence in "Discovered work: pr-quality findings at sign-off (5.4, change request cycle)").
- Nothing else from 5.5 is applied yet: P1 stays `proposed`; the keep-for-later rulings of both sign-offs (shared-status-reader, backlog-regex-copies, codex-profile-proposed, sign-off-blocking-wording, next-backlog-number-copies, codex-spec-md-nesting) and the lessons L1-L6 wait for the next 5.5, where these answers are the recommended ones.
Outcome: loop back (5.6 change request)

## 2026-11-30 Questioning round 4

- Seed: the 5.6 change request (the five items ruled fold in at the second 5.5).
- Offered for veto: no assumptions

**Q1. Is this the settled design?**

- Options: A: yes · B: change it
- Recommended: A
- Answer: "Yes (Recommended)"
- Decision: **D15** fold in the five items as their findings say: (1) `done_spec_list_verdict ROOT ORIGIN ABS REL PROPOSED` takes its inputs as arguments and resolves `assets/work-backlog.md` from its own `BASH_SOURCE`; `check-write.sh` drops `BACKLOG_TEMPLATE` (lines 87-88); `WF_SPECS` and `WF_SPECS_DONE` still come from `.agents/lib/workflow-paths.sh`; (2) `discovered-work.md:43,107` and `PLAN/decision-flow-reference.md:278,293` say a `to ask` item is ruled at 5.5, or, found after 5.5, in chat at 5.8; (3) the `_codex-patch.sh:3-4` Purpose says it also reads section bodies and applies Update hunks; (4) the `_done-backlog.sh:7` Usage says `die`, `allow` and `deny` must exist before `done_spec_list_verdict` runs; (5) `tests/README.md` rows for `scripts/commit-workflow-data`, `hooks/codex-adapters` and `lint/done-folder-docs` list 00020 JRN-007, JRN-008 and JRN-009. Everything else in the spec stands.

Facts looked up instead of asked (0.3.10): none needed; every item's file and line is in [artifacts/sign-off-5.4/pr-quality.md](artifacts/sign-off-5.4/pr-quality.md).

## 2026-11-30 Impact classification (second 5.6 change request)

| Part | Classification | Note |
| --- | --- | --- |
| `scripts/_done-backlog.sh` `done_spec_list_verdict` | refactor | takes `ROOT ORIGIN ABS REL PROPOSED` as arguments; resolves `assets/work-backlog.md` from its own `BASH_SOURCE`; Usage header says `die`, `allow`, `deny` must exist before it runs (D15 items 1, 4) |
| `check-write.sh` backlog rule | refactor | passes the five values; drops `BACKLOG_TEMPLATE` (lines 87-88); verdicts unchanged; stays under 300 code lines |
| `hooks/_codex-patch.sh` header | refactor | Purpose names body reads and Update hunk applies (D15 item 3) |
| `modules/discovered-work.md:43,107`, `PLAN/decision-flow-reference.md:278,293` | refactor | a `to ask` item is ruled at 5.5, or, found after 5.5, in chat at 5.8 (D15 item 2) |
| `tests/README.md` rows | refactor | list 00020 JRN-007 to JRN-009 (D15 item 5) |
| Backlog write rule verdicts, line shape, `data-model.md`, `verification-plan.md` journeys | unchanged | JRN-001 to JRN-004 cover the refactor |

## 2026-11-30 Assumed: no new module audit for the second change request

- Step: 0.4.6
- Question: launch `module-audit` again for the five D15 items?
- Answer taken: no. Every part is already in `codebase-map.md` (Module audit (5.6 change request): `_done-backlog.sh`, `check-write.sh`, `_codex-patch.sh`, the docs and `tests/README.md`) and the pr-quality report cites each line to change.
- Why safe to assume: the owning modules are unchanged and no 0.4.4 row names a part the last audit's brief did not cover.

## 2026-11-30 0.4.7 conflict check (second 5.6 change request)

- Goal: no conflict; no capability added, no verdict changed.
- Placement: no conflict; every file stays where it is.

- 2026-11-30 1.1-1.5 re-entry (second 5.6 change request): `baseline_revision` kept; no target or journey is new or changed (JRN-001 to JRN-004 cover the D15 refactor), so no Phase 1 build and no new 1.4 run; `## Suites` stands.

## 2026-11-30 Assumed: the second change-request seams under test

- Step: 1.2 (2.3 rules)
- Question: which interface does each second change-request slice's tests drive?
- Answer taken: T8 `check-write.sh --cwd --path --proposed` (JRN-001 to JRN-004 in `tests/scripts/check-write-paths.sh`, unchanged): catches a changed verdict after the argument refactor, misses nothing new (the size target measures the line count). T9 none beyond the shell-scripts lint (`check-comments.sh` reads the header): a comment-only change. T10 the step-file text read by `tests/lint/done-folder-docs.sh` (JRN-006, JRN-009): catches a missing late-line wording if the task adds a check for it, misses an agent following it.
- Why safe to assume: all existing seams, the same as the first change request's.

## 2026-11-30 Breakdown quiz (second 5.6 change request)

- Asked at: 1.5 (no Phase 1 build this cycle)
- Offered for veto: Assumed: no new module audit for the second change request; Assumed: the second change-request seams under test; vetoed: none
- Slices: approved as shown. T8 `done_spec_list_verdict` arguments, template path from its own `BASH_SOURCE`, Usage header; `check-write.sh` drops `BACKLOG_TEMPLATE` (feature-workflow, shell-scripts; S; JRN-001 to JRN-004). T9 `_codex-patch.sh` Purpose line (hooks, shell-scripts; S; lint). T10 late-line ask wording in `discovered-work.md` and `PLAN/decision-flow-reference.md`, `tests/README.md` JRN-007 to JRN-009 rows (feature-workflow, agent-docs; S; JRN-006, JRN-009).
- Edges, parallel_with and hitl modes: approved; edges only to done tasks; all afk; one wave.
- 2.2 specifiable: yes, every slice from D15.
- Size: within the project defaults: 10 tasks (T1-T7 done), about 24 predicted non-test files
- Decision: **D16** three tasks T8-T10 as shown. Answer: "Approve (Recommended)"

- 2026-11-30 Resume check: the full harness at resume failed 8 tests in `scripts/initiative-conversion`, `scripts/run-all-selection`, `hooks/audit-sync-resume` and `hooks/codex-shim` while worktrees were being set up; the four suites run alone serially passed 228/0. Load flakes, as the handoff warned.
- 2026-11-30 3.5 T10: the agent stalled during its own toolchain run (SIGTERM). The orchestrator's run failed one `lint/workflow-load-size` check ("the hook offers the one in-flight draft spec", 20s under 31 parallel suites); alone it passed 14/14 twice (3-4s), and the re-run toolchain passed. Load flake, not a T10 fault.
- 2026-11-30 3.16 wave 4: task PRs skipped (`gh` not installed), as in earlier waves; T8-T10 merged locally with `pr: null`.

- 2026-11-30 3.14: browser gate skipped after the second change-request wave; no e2e-browser profile. Added a Later requests line to [.workflow/deferred/browser-suite.md](../../../deferred/browser-suite.md). 3.9 gate wave 4: `TOTAL passed=5065 failed=0` (83 suites, `artifacts/gate-3.9-w4/toolchain.txt`).

- 2026-11-30 4.1: the first change-request cycle's pass files moved to `artifacts/review-cycle-2/pass-1/`, so this cycle's pass 1 does not overwrite them.

## 2026-11-30 Triage, review pass 1 (second 5.6 change request cycle)

| Id | Source lens | Finding | Location | Verdict | Evidence | Route |
| --- | --- | --- | --- | --- | --- | --- |
| F6 (RS not_checked 2) | review-standards | The done spec variant of 00.26 inherits step 3's "create the list from the template (delete its comment and example line)", which leaves the heading and two blank lines; the done-spec rule then denies the first line of a done spec's list | `.agents/skills/feature-workflow/modules/discovered-work.md:158` (with `:148`) | low | Settled at 4.8 with one probe in a scratch repo (a `done` spec, no list yet): the template with lines 3-18 and the example line deleted plus one B1 line gives `deny: ... the proposed list is not the current list plus one appended line ...`, exit 2; the heading, one blank line and the B1 line gives `allow`, exit 0. Harm: a denied write at 5.8, recovered by a retry because the deny names the shape | patch (wording; applied directly: the done spec variant says the list is the template's first line, one blank line and the B1 line) |

review-targets: 0 findings; Implementation resume load 54983 bytes (pass), New-feature start load 41390 bytes (pass), `check-write.sh` size 293 code lines (pass); Errors and Coverage not measurable. review-end-state: 0 findings. review-standards: 0 findings.

Failed lenses: none
Gaps: the success signal's first half (a 5.4 finding kept at 5.5 becomes an open line after 5.9; settled by this spec's 5.9, check `.workflow/specs/work-backlog/00020-backlog-after-sign-off.md`) (review-end-state); live Codex `apply_patch` and live Claude Edit payloads appending to a done spec's list, fixtures only (review-end-state, review-standards; a live 5.8 run); a post-merge late-line commit in a target project with its own branch protections (review-end-state); the done-spec rule compares `$(cat)` text, so trailing blank lines at the end of a list are dropped by an allowed append and an existing empty list file takes one line with no heading (review-end-state, below 80; a stakeholder ruling on "changes nothing else"); `conventions.md` Codex Host note names `--proposed` only for spec.md while 00.26 says it for a done spec's list (review-standards, below 80; a live Codex 5.8 run); PROVENANCE.md pr-quality row still 1.4.0 (review-standards; no rule requires it); the late-line subject is not a Conventional Commit (review-standards; D13 item 8); typecheck, format and boundary keys empty in both profiles (review-standards); Errors and Coverage targets not measurable, no `serve` pair (review-targets).
- 2026-11-30 4.8 wording-p1 toolchain: first run failed one `hooks/audit-sync-resume` check ("broken frontmatter flagged", 552s under the full parallel run); alone it passed 70/0, the same flake as at resume; the toolchain was run again for a passing record.
- 2026-11-30 4.8 wording-p1 second run: 4 failures, all load timeouts (`scripts/install-upgrade` JRN-012 `--dry-run` got=124 under load average 15; `hooks/audit-sync-resume` session-start checks); both suites alone passed 210/0. The patch is one sentence in `discovered-work.md` that no failing check reads.
Outcome: clean, to sign-off
Patched directly: F6 (d9f6bb2)

## 2026-11-30 Main moved during the session

- Main: 7f8e3f8..f8bba0b (main), found at 5.4
- Commit 012e4d7 test(harness): split install-upgrade and drop cases other suites cover
- Commit bfba334 test(harness): checksum a target in one cksum call per snapshot
- Commit f8bba0b Merge chore/trim-tests: trim duplicate tests and split install-upgrade
- File tests/README.md +7 -7 (conflict), tests/hooks/write-guards.sh +3 -38 (conflict), tests/scripts/install-upgrade.sh, two new install-upgrade suites and a fixture; no contract this spec relies on changed
- Merged into the spec branch at f02d16d: both conflicts were header and README text; kept main's text and added the 00020 JRN-005 clause. `hooks/write-guards` passed 66/0 on the merge.

## 2026-11-30 Discovered work: pr-quality findings at sign-off (5.4, second change request cycle)

Report: [artifacts/sign-off-5.4/pr-quality.md](artifacts/sign-off-5.4/pr-quality.md). Items earlier sign-offs ruled are not repeated.

- `done-backlog-helper-usage` (refactor): `_done-backlog.sh:15-18` lists `frontmatter_status`, `backlog_line_pattern` and `done_list_append_problem` as entry points in its Usage header, though only `done_spec_list_verdict` calls them. to ask (out of scope), recommended drop.

## 2026-11-30 Sign-off: stakeholder approval (5.5, second change request cycle)

- Offered for veto: no assumptions
- Approval: yes: "Approve both (Recommended)"
- PR description: approved as shown
- Proposals: all approved: "Approve all (Recommended)"
- Ruling: done-backlog-helper-usage: dropped. Asked at 5.5.
- Ruling: shared-status-reader: kept for later (B1). Asked at 5.5.
- Ruling: backlog-regex-copies: kept for later (B2). Asked at 5.5.
- Ruling: codex-profile-proposed: kept for later (B3). Asked at 5.5.
- Ruling: sign-off-blocking-wording: kept for later (B4). Asked at 5.5.
- Ruling: next-backlog-number-copies: kept for later (B5). Asked at 5.5.
- Ruling: codex-spec-md-nesting: kept for later (B6). Asked at 5.5.
- Ruling: pr-quality-drops: dropped. Asked at 5.5.
- Ruling: pr-quality-drops-2: dropped. Asked at 5.5.
- Retrospective lessons: recorded as drafted: "Record as drafted (Recommended)"
- Concerns for the retrospective: none
- Follow-up: none

## 2026-11-30 Retrospective notes

- Main moved twice while this spec was paused or running, and each merge brought conflicts (two append-only, then two header-text, found at 5.4 by `git merge-tree`); check main with a dry merge at every 5.4, not only at a resume, so the 5.4 harness runs on the tree 5.8 will merge. See .workflow/decisions/retrospectives/00020-backlog-after-sign-off.md
