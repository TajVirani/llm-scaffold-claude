# Verification plan: Record leftovers found after sign-off in the work backlog

Spec: [spec.md](spec.md)

## End state

- [ ] CAP-NEW-late-backlog-writes: `check-write.sh` allows a main-session write to a done spec's list (spec in `.workflow/specs/`, status `done`, `.step` 5.7) that appends exactly one well-formed `- [open]` line with the next `B<n>`.
- [ ] CAP-NEW-late-backlog-writes: the same append is allowed for a spec in the Done folder with no `.step`, and creating a missing list as the template heading plus one `B1` line is allowed.
- [ ] CAP-NEW-late-backlog-writes: for a done spec the guard denies: a sub-agent writer; no proposed content; two appended lines; an edited, removed or promoted existing line; a wrong `B<n>`; a malformed line. The deny message names the append rule, not 00.26 or 5.9.
- [ ] CAP-NEW-late-backlog-writes: every backlog verdict covered by today's suites is unchanged (00.26, 5.9, 0.1.4 seed, `old_` names, sub-agent deny, non-done specs at other steps).
- [ ] CAP-NEW-late-backlog-writes: both write-guard hooks pass the proposed content for a work-backlog path, so the hook-level verdicts match `check-write.sh`.
- [ ] CAP-NEW-late-backlog-writes: `sign-off.md` 5.4 records each pr-quality finding as a `to ask` Discovered work entry with its mapped recommendation, and 5.8 and `discovered-work.md` describe the done-spec append (ruling in chat first, origin node, Evidence suffix, commit command).
- [ ] CAP-NEW-late-backlog-writes: `pr-quality/SKILL.md` documents `--out <path>` and a `Recommended:` line per finding, and names nothing under `.agents/skills/feature-workflow/`.
- [ ] CAP-NEW-late-backlog-writes: the seven places naming the allowed backlog steps agree, and the template says `B<n>` is the highest plus one.
- [ ] CAP-NEW-late-backlog-writes (5.6): `check-write.sh` is under 300 code lines (blank and whole-line comment lines excluded), with the done-spec check in `scripts/_done-backlog.sh`, sourced by it; every verdict and deny message is unchanged.
- [ ] CAP-NEW-late-backlog-writes (5.6): `codex-write-guard.sh` builds the proposed content for a spec.md Add and a backlog add through one helper; a spec.md Add whose content cannot be built still denies.
- [ ] CAP-NEW-late-backlog-writes (5.6): `commit-workflow-data.sh` commits a late line for a Done folder spec dir while on the spec branch.
- [ ] CAP-NEW-late-backlog-writes (5.6): `discovered-work.md` 00.26 and `sign-off.md` 5.8 commit a late line through `commit-workflow-data.sh` (with `--cwd` the spec checkout) until the merge, under the one subject `Workflow data for NNN-slug: keep B<n> for later`; `sign-off.md:3,92`, `PLAN/decision-flow-reference.md`, `tests/README.md`, and the headers of `check-write-paths.sh`, `codex-adapters.sh` and `commit-workflow-data.sh` name the late-line ask, the 5.8 / done-spec writes and `_codex-patch.sh`'s role; `data-model.md` allows origin node `5.8` only.

## Journeys

| Id | Journey | Proves | Steps | Expected outcome | Check |
| --- | --- | --- | --- | --- | --- |
| JRN-001 | Keep a leftover between 5.7 and 5.8 | CAP-NEW-late-backlog-writes | 1. Build a repo with a spec at `status: done`, `.step` 5.7, and a list with B1-B2. 2. Run `check-write.sh` with proposed content appending `- [open] B3 ...`. | exit 0 | "00020 JRN-001" in `tests/scripts/check-write-paths.sh` |
| JRN-002 | Keep a leftover for a Done-folder spec | CAP-NEW-late-backlog-writes | 1. Move the spec to `specs/done/`, no `.step`. 2. Append B3 as above. 3. Repeat with no list and the template heading plus B1. | exit 0 both times | "00020 JRN-002" checks in `tests/scripts/check-write-paths.sh` |
| JRN-003 | Anything else on a done spec's list is denied | CAP-NEW-late-backlog-writes | Run the guard for a done spec with: a sub-agent id; no `--proposed`; two lines; an edited line; a removed line; `[promoted]`; B5 instead of B3; a malformed line. | exit 2 each time; the message names the append rule | "00020 JRN-003" checks in `tests/scripts/check-write-paths.sh` |
| JRN-004 | Existing verdicts hold | CAP-NEW-late-backlog-writes | Run the existing backlog cases of `tests/scripts/check-write-paths.sh`, `tests/scripts/status-transition-tasks.sh` and `tests/hooks/write-guards.sh`. | all pass unchanged | existing suites |
| JRN-005 | Hooks pass proposed content for a backlog path | CAP-NEW-late-backlog-writes | Feed `workflow-write-guard.sh` and `codex-write-guard.sh` an Edit/patch that appends one line to a done spec's list, and one that edits a line. | allow, then deny | "00020 JRN-005" checks in `tests/hooks/write-guards.sh` and `tests/hooks/codex-adapters.sh` |
| JRN-006 | Sign-off and discovered-work text | CAP-NEW-late-backlog-writes | Read `sign-off.md` 5.4 and 5.8, `discovered-work.md` 00.26, `conventions.md`, the template and `pr-quality/SKILL.md`. | the wording in End state items 6-8 is present; `pr-quality/SKILL.md` names no feature-workflow path | "00020 JRN-006" checks in `tests/lint/done-folder-docs.sh` and `tests/lint/pr-quality-docs.sh` |
| JRN-007 | Commit a late line after the move | CAP-NEW-late-backlog-writes | 1. Build a repo on the spec branch with the spec under `specs/done/` and a list with one appended line. 2. Run `commit-workflow-data.sh .workflow/specs/done/<NNN-slug> -m "Workflow data for <NNN-slug>: keep B2 for later"`. | `committed <sha>`; the commit holds the list change | "00020 JRN-007" in `tests/scripts/commit-workflow-data.sh` |
| JRN-008 | Codex spec.md Add fails closed | CAP-NEW-late-backlog-writes | Feed `codex-write-guard.sh` a spec.md Add whose body cannot be built, then a valid spec.md Add and a backlog add. | deny, then the existing verdicts | "00020 JRN-008" in `tests/hooks/codex-adapters.sh` |
| JRN-009 | Change-request text and size | CAP-NEW-late-backlog-writes | Read 00.26, 5.8, `sign-off.md:3,92`; count `check-write.sh` code lines. | the End state 5.6 wording is present; under 300 code lines | "00020 JRN-009" checks in `tests/lint/done-folder-docs.sh`; the size is the `check-write.sh` size target |

## Fixtures and oracles

| Fixture or oracle | What it provides | Source | Used by |
| --- | --- | --- | --- |
| Temp repo with a done spec | `spec.md` with `status: done`, `.step` 5.7, a two-line backlog list; then the same spec under `specs/done/` | built at run time under `new_workdir` (`tests/lib/common.sh`), as `tests/scripts/check-write-paths.sh` builds its specs | JRN-001 to JRN-003, JRN-005 |
| Proposed-content files | each candidate list written to a temp file for `--proposed` | the test itself | JRN-001 to JRN-003 |
| Expected verdicts | exit codes and deny-message phrases | data-model.md § Backlog write rule | JRN-001 to JRN-005 |
| Line pattern | the well-formed line regex | `assets/work-backlog.md:15` | JRN-001 to JRN-003 |
| Expected wording | literal phrases the step files must hold | spec.md Capabilities; D6-D9 | JRN-006 |

## Targets

| Target | Kind | Threshold | How measured (exact command) | Source of the threshold |
| --- | --- | --- | --- | --- |
| Implementation resume load | performance | at most 55,000 bytes (baseline 54,993) | `bash tests/lint/workflow-load-size.sh \| grep '^implementation resume:'` | ADR-0004 (`.workflow/decisions/adr/0004-workflow-load-budget.md`) |
| New-feature start load | performance | at most 45,000 bytes (baseline 41,392) | `bash tests/lint/workflow-load-size.sh \| grep '^new-feature start:'` | ADR-0004 |
| `check-write.sh` size | maintainability | under 300 code lines, blank and whole-line comment lines excluded (baseline 350) | `grep -v '^[[:space:]]*$' .agents/skills/feature-workflow/scripts/check-write.sh \| grep -vc '^[[:space:]]*#'` | stakeholder decision D12; counting from `.agents/skills/pr-quality/modules/complexity-analysis.md:12-13` |
| Errors | error | the guard fails closed: every done-spec case without proposed content denies | Not measurable as a number: asserted per case by JRN-003 and JRN-005 | spec.md Constraints; assumed (design-log.md) |
| Coverage | coverage | none set | Not measurable: no bash line-coverage tool is installed ([.workflow/deferred/bash-line-coverage.md](../../deferred/bash-line-coverage.md)) | assumed (design-log.md) |

## Suites

| Suite | Profile key | Command (copied from the profile) | CI check | Known-bad-build evidence (1.4) |
| --- | --- | --- | --- | --- |
| Harness | `test` | `tests/run-all.sh` | none | `artifacts/phase-1-known-bad/record.md` |
| Browser | `e2e` | none: the project has no e2e profile | none | not applicable |
