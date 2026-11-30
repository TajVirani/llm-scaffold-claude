#!/usr/bin/env bash
# Suite: check-write.sh (feature-workflow/scripts): path classes and spec files.
# Covers: the .step marker (any spelling of its path), the .workflow/ prefixes and their look-alikes, spec.md per step (widened steps,
#   --proposed edits, creation at 0.1.4), tasks.md (set-task is the only record writer) and .workflow/specs/work-backlog (the per-spec
#   backlog list <NNN-slug>.md: main session at the origin spec's 00.26 or 5.9, or one appended open line when the origin spec
#   is done; a per-item file name is denied).
#   JRN-004 (spec 007): every Write/Edit under .workflow/specs/done/** is denied for the main session and a sub-agent, from the
#   main checkout and a worktree, in any case and as an absolute path, including done/.step, done/spec.md beside a stray
#   done/.step at a spec writer step, and a glossary file inside a moved spec at a glossary step; the reason names the Done folder; look-alike folders (done-x/, 012-done/, a done/ inside a spec) stay unguarded.
#   JRN-012 (spec 00014): a backlog list named old_NNN-slug.md, the list of a Done spec renamed with the old_ prefix, passes
#   the list-name rule a misnamed list fails, and malformed old_ list names still fail it; such a list is written at 00.26
#   or 5.9 of the step marker in its Done folder spec, and denied at another step or without one.
#   00020 JRN-001 to JRN-003: the list of a spec whose status is done (at 5.7, then in the Done folder with no step marker)
#   takes a main-session write that appends one well-formed open line with the next B<n>, or creates the list as the
#   template heading plus one B1 line; a sub-agent, a write without proposed content, two lines, an edited, removed or
#   promoted line, a wrong B<n> or a malformed line are denied, and the deny names the append rule.
# Env: TEST_BASH=<bash binary> runs the scripts under another bash (default: bash).
# Each section builds its own fixture repository with the same specs and sets the markers it judges, so sections_run
#   runs them side by side.
# shellcheck disable=SC2329,SC1010,SC2016,SC2034,SC2086  # helpers run indirectly via t, bash -c and sections_run; "done" is a status word; backticks in printf fixtures; variables read inside check expressions; spec folders and step ids hold no spaces
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

TEST_BASH=${TEST_BASH:-bash}
new_workdir
F=$WORK
# The scripts under test come from a private copy of .agents/ so the fixture never touches the repo.
copy_agents "$F/scaffold"
SRC="$F/scaffold/.agents/skills/feature-workflow"
ST() { "$TEST_BASH" "$SRC/scripts/status-transition.sh" "$@"; }
CW() { "$TEST_BASH" "$SRC/scripts/check-write.sh" "$@"; }
BC() { "$TEST_BASH" "$SRC/scripts/budget-check.sh" "$@"; }
export -f ST CW BC
export TEST_BASH SRC

# build_repo NAME : the fixture repository $F/NAME, entered: 001-alpha done, 002-beta ready for dev at 0.3.20, 003-gamma in
#   progress without a marker, and an isolation worktree; sets R, WT, A, B and G for the section that calls it.
build_repo() {
  R=$F/$1
  git_init_repo "$R"
  cd "$R" || exit 1
  mkdir -p .workflow/specs/001-alpha .workflow/specs/002-beta .workflow/decisions/adr .workflow/profiles
  cp "$SRC/assets/spec.md" .workflow/specs/001-alpha/spec.md
  cp "$SRC/assets/spec.md" .workflow/specs/002-beta/spec.md
  cp "$SRC/assets/tasks.md" .workflow/specs/001-alpha/tasks.md
  # Fill the template placeholders the validator checks (file, branch).
  sed -i.bak -e 's/<slug>/demo/g' -e 's#task/NNN-slug/#task/001-alpha/#' .workflow/specs/001-alpha/tasks.md && rm -f .workflow/specs/001-alpha/tasks.md.bak
  yq --front-matter=process -i '.tasks += [{"id":"T2","title":"x","status":"pending","capability":"CAP-001","depends_on":["T1"],"touches_core":false,"work_type":null,"module":"m","seam":"s"}]' .workflow/specs/001-alpha/tasks.md
  echo '.workflow/specs/*/.step' > .gitignore
  touch .workflow/profiles/frontend.md
  git add -A; git commit -qm init
  git worktree add -q .claude/worktrees/agent-x -b wt-x
  WT=$R/.claude/worktrees/agent-x
  A=.workflow/specs/001-alpha

  # 001-alpha has finished; 002-beta is ready for dev; 003-gamma is in progress for the set-task check under tasks.md.
  yq --front-matter=process -i '.status="done"' "$R/$A/spec.md"
  B=.workflow/specs/002-beta
  ST status $B draft >/dev/null; ST status $B ready-for-dev --step 0.3.20 >/dev/null
  G=.workflow/specs/003-gamma
  mkdir -p "$R/$G"; cp "$SRC/assets/spec.md" "$R/$G/spec.md"; cp "$R/$A/tasks.md" "$R/$G/tasks.md"
  yq --front-matter=process -i '.status="in-progress"' "$R/$G/spec.md"
}
status() { yq --front-matter=extract '.status' "$R/.workflow/specs/$1/spec.md"; }
step() { sed -n 's/^step: "\(.*\)"$/\1/p' "$R/.workflow/specs/$1/.step"; }
unmark() { mv "$R/.workflow/specs/$1/.step" "$R-removed-$1.step"; }
# delta_in_flight : 002-beta and 003-gamma finished, 002-beta unmarked, and 006-delta in progress, the only spec in flight.
delta_in_flight() {
  yq --front-matter=process -i '.status="done"' "$R/$B/spec.md"; yq --front-matter=process -i '.status="done"' "$R/$G/spec.md"
  unmark 002-beta
  D=.workflow/specs/006-delta
  mkdir -p "$R/$D"; cp "$SRC/assets/spec.md" "$R/$D/spec.md"; cp "$R/$A/tasks.md" "$R/$D/tasks.md"
  ST status $D draft >/dev/null; ST status $D ready-for-dev --step 0.6 >/dev/null; ST status $D in-progress >/dev/null
}

marker() {
  build_repo marker
  echo "== check-write: the marker"
  t ".step abs deny"                          2 CW --cwd "$R" --path "$R/.workflow/specs/002-beta/.step"
  t ".step via .. deny"                        2 CW --cwd "$R" --path src/../.workflow/specs/002-beta/.step
  t ".Workflow/Specs/.../.STEP case deny"      2 CW --cwd "$R" --path .Workflow/Specs/002-beta/.STEP
  t ".step in worktree deny"                   2 CW --cwd "$WT" --path "$WT/.workflow/specs/002-beta/.step" --agent abc
  t ".step via /tmp symlink path"             2 CW --cwd "$R" --path "${R#/private}/.workflow/specs/002-beta/.step"
  t ".step deny (main)"                       2 CW --cwd "$R" --path .workflow/specs/002-beta/.step
  t "unguarded src file"                      0 CW --cwd "$R" --path src/app.ts
  t "unguarded, sub-agent"                    0 CW --cwd "$WT" --path "$WT/src/app.ts" --agent a1
  t "outside repo"                            0 CW --cwd "$R" --path /etc/hosts
  t "missing --path"                          1 CW --cwd "$R"
}

prefixes() {
  build_repo prefixes
  echo "== check-write: .workflow/ prefixes"
  # A sub-agent write is denied on every guarded path before any step check, so --agent isolates classification.
  for p in .workflow/rules.md .workflow/capabilities.md .workflow/decisions .workflow/decisions/adr/0001-x.md \
    .workflow/profiles/web.md .workflow/GLOSSARY.md .workflow/GLOSSARY-MAP.md \
    .workflow/specs/001-alpha/spec.md .workflow/specs/001-alpha/tasks.md .workflow/specs/work-backlog/001-alpha.md \
    .WORKFLOW/Rules.md .workflow/Profiles/Web.md; do
    t "guarded: $p (sub-agent)"                2 CW --cwd "$R" --path "$p" --agent a1
  done
  t "guarded: .workflow/specs/*/.step (main)" 2 CW --cwd "$R" --path .workflow/specs/001-alpha/.step
  for p in .workflow/specs-x/001-alpha/spec.md .workflow/specsx/001-alpha/tasks.md \
    .workflow/profiles-old/web.md .workflow/profilesx.md .workflow/decisions-old/a.md .workflow/rules.md.bak .workflow/rules.mdx \
    .workflow/sub/rules.md .workflow/capabilities.md.orig .workflow/specs/001-alpha/sub/spec.md .workflow/specs/work-backlog-x/a.md \
    .workflow/.handoff/001-alpha.md .workflow/.standards-staging/baseline.md \
    workflow/specs/001-alpha/spec.md pkg/.workflow/rules.md; do
    t "look-alike not guarded: $p"             0 CW --cwd "$R" --path "$p" --agent a1
  done
  t "look-alike .step not guarded"            0 CW --cwd "$R" --path .workflow/specs-x/001-alpha/.step
  for p in docs/rules.md docs/capabilities.md docs/decisions/adr/0001-x.md profiles/web.md \
    specs/001-alpha/spec.md specs/001-alpha/tasks.md specs/work-backlog/001-alpha.md; do
    t "old root path not special: $p"         0 CW --cwd "$R" --path "$p" --agent a1
  done
  t "old root .step not special"              0 CW --cwd "$R" --path specs/001-alpha/.step
}

spec_md() {
  build_repo spec_md
  echo "== check-write: spec.md"
  ST step $B 0.3.19 >/dev/null
  t "spec.md at 0.3.19 allow"                 0 CW --cwd "$R" --path .workflow/specs/002-beta/spec.md
  t "spec.md sub-agent deny"                  2 CW --cwd "$R" --path .workflow/specs/002-beta/spec.md --agent a1
  t "spec.md from worktree, main session"     0 CW --cwd "$WT" --path "$WT/.workflow/specs/002-beta/spec.md"
  t "spec.md worktree sub-agent deny"         2 CW --cwd "$WT" --path "$WT/.workflow/specs/002-beta/spec.md" --agent a1
  ST step $B 0.3.7 >/dev/null
  t "spec.md at 0.3.7 deny"                   2 CW --cwd "$R" --path .workflow/specs/002-beta/spec.md
  for s in 1.2 2.6 3.3 3.11 3.15 3.16 4.5 4.7 4.8 5.7 00.19 00.21 00.26 00.28 00.29; do ST step $B $s >/dev/null; t "spec.md at $s deny" 2 CW --cwd "$R" --path .workflow/specs/002-beta/spec.md; done
  for s in 0.1.4 0.3.17 0.3.20 1.1 2.5 3.1 3.14 4.6 5.3 5.9; do ST step $B $s >/dev/null; t "spec.md at $s allow (widened)" 0 CW --cwd "$R" --path .workflow/specs/002-beta/spec.md; done
  for s in 0.1.6 0.5.1 5.1; do ST step $B $s >/dev/null; t "spec.md at $s allow" 0 CW --cwd "$R" --path .workflow/specs/002-beta/spec.md; done
  t "spec.md of feature without marker deny"  2 CW --cwd "$R" --path .workflow/specs/004-new/spec.md
  cp "$R/$B/spec.md" "$F/proposed-ok.md"; echo "more" >> "$F/proposed-ok.md"
  t "--proposed body edit allow"              0 CW --cwd "$R" --path .workflow/specs/002-beta/spec.md --proposed "$F/proposed-ok.md"
  cp "$R/$B/spec.md" "$F/proposed-bad.md"; yq --front-matter=process -i '.status="done"' "$F/proposed-bad.md"
  t "--proposed status edit deny"             2 CW --cwd "$R" --path .workflow/specs/002-beta/spec.md --proposed "$F/proposed-bad.md"
  cp "$R/$B/spec.md" "$F/proposed-bc.md"; yq --front-matter=process -i '.blocked_condition="x"' "$F/proposed-bc.md"
  t "--proposed blocked_condition edit deny"  2 CW --cwd "$R" --path .workflow/specs/002-beta/spec.md --proposed "$F/proposed-bc.md"
}

spec_creation() {
  build_repo spec_creation
  echo "== spec.md creation at 0.1.4"
  mkdir -p "$R/.workflow/specs/005-new"
  t "step 0.1.6 before spec.md exists refused" 1 ST step .workflow/specs/005-new 0.1.6
  t "step 0.1.4 before spec.md exists"        0 ST step .workflow/specs/005-new 0.1.4
  eq "marker 0.1.4 written" "$(step 005-new)" 0.1.4
  t "step 0.1.4 needs the 0.1.3 folder"       1 ST step .workflow/specs/006-nofolder 0.1.4
  cp "$SRC/assets/spec.md" "$F/new-spec.md"
  t "create spec.md at 0.1.4 (Write)"         0 CW --cwd "$R" --path .workflow/specs/005-new/spec.md --proposed "$F/new-spec.md"
  cp "$SRC/assets/spec.md" "$F/new-spec-bad.md"; yq --front-matter=process -i '.status="ready-for-dev"' "$F/new-spec-bad.md"
  t "create spec.md with non-draft status deny" 2 CW --cwd "$R" --path .workflow/specs/005-new/spec.md --proposed "$F/new-spec-bad.md"
  t "create spec.md sub-agent deny"           2 CW --cwd "$R" --path .workflow/specs/005-new/spec.md --agent a1
  cp "$SRC/assets/spec.md" "$R/.workflow/specs/005-new/spec.md"
  t "status draft after creation"             0 ST status .workflow/specs/005-new draft
  yq --front-matter=process -i '.status="done"' "$R/.workflow/specs/005-new/spec.md"
}

tasks_md() {
  build_repo tasks_md
  echo "== check-write: tasks.md (set-task is the only record writer)"
  for s in 2.5 0.3.20; do ST step $B $s >/dev/null; t "tasks.md at $s allow" 0 CW --cwd "$R" --path .workflow/specs/002-beta/tasks.md; t "tasks.md at $s sub-agent deny" 2 CW --cwd "$WT" --path "$WT/.workflow/specs/002-beta/tasks.md" --agent impl; done
  for s in 3.1 0.6 2.4 4.7 0.1.6; do ST step $B $s >/dev/null; t "tasks.md at $s deny" 2 CW --cwd "$R" --path .workflow/specs/002-beta/tasks.md; done
  t "tasks.md deny points at set-task"        0 bash -c "CW --cwd '$R' --path .workflow/specs/002-beta/tasks.md 2>&1 | grep -q 'status-transition.sh set-task'"
  t "tasks.md no marker deny"                 2 CW --cwd "$R" --path .workflow/specs/007-x/tasks.md
  t "tasks.md from worktree, main, at 3.1 deny" 2 CW --cwd "$WT" --path "$WT/.workflow/specs/002-beta/tasks.md"
  t "set-task (Bash) unaffected by guard"     0 ST set-task $G T2 --status in-progress
}

work_backlog() {
  build_repo work_backlog
  delta_in_flight
  echo "== check-write: .workflow/specs/work-backlog"
  WB=.workflow/specs/work-backlog/006-delta.md
  ST step $D 00.26 >/dev/null
  t "backlog item at 00.26 allow"             0 CW --cwd "$R" --path $WB
  t "backlog item sub-agent deny"             2 CW --cwd "$R" --path $WB --agent impl
  t "backlog item worktree sub-agent deny"    2 CW --cwd "$WT" --path "$WT/$WB" --agent impl
  t "backlog item from worktree, main allow"  0 CW --cwd "$WT" --path "$WT/$WB"
  t "backlog case-insensitive class"          0 CW --cwd "$R" --path .Workflow/Specs/Work-Backlog/006-delta.md
  ST step $D 5.9 >/dev/null
  t "backlog item at 5.9 allow"               0 CW --cwd "$R" --path $WB
  for s in 3.1 3.4 4.4 00.21 00.25 00.27 5.7; do ST step $D $s >/dev/null; t "backlog item at $s deny" 2 CW --cwd "$R" --path $WB; done
  t "backlog deny message names 00.26"        0 bash -c "CW --cwd '$R' --path $WB 2>&1 | grep -q '00.26'"
  ST step $D 00.26 >/dev/null
  t "backlog misnamed item deny"              2 CW --cwd "$R" --path .workflow/specs/work-backlog/notes.md
  t "backlog nested path deny"                2 CW --cwd "$R" --path .workflow/specs/work-backlog/sub/006-delta.md
  t "backlog spec.md is not a spec file"      2 CW --cwd "$R" --path .workflow/specs/work-backlog/spec.md
  t "backlog tasks.md is not a spec file"     2 CW --cwd "$R" --path .workflow/specs/work-backlog/tasks.md
  t "backlog .step is not a marker (named msg)" 0 bash -c "CW --cwd '$R' --path .workflow/specs/work-backlog/.step 2>&1 | grep -q '<origin NNN-slug>.md'"
  t "backlog per-item file name deny"         2 CW --cwd "$R" --path .workflow/specs/work-backlog/006-delta-disc-001.md
  t "backlog origin without marker deny"      2 CW --cwd "$R" --path .workflow/specs/work-backlog/099-none.md
  t "backlog other origin's step not used"    2 CW --cwd "$R" --path .workflow/specs/work-backlog/002-beta.md
  t "backlog list deny message names the list" 0 bash -c "CW --cwd '$R' --path .workflow/specs/work-backlog/no-number.md 2>&1 | grep -q '<origin NNN-slug>.md'"
  ST step $D 00.26 >/dev/null
  t "backlog list of another spec deny"       2 CW --cwd "$R" --path .workflow/specs/work-backlog/002-beta.md
  t "backlog list without a number deny"      2 CW --cwd "$R" --path .workflow/specs/work-backlog/no-number.md
  t "backlog list nested deny"                2 CW --cwd "$R" --path .workflow/specs/work-backlog/006-delta/006-delta.md
  # A Done spec renamed with the old_ prefix keeps its backlog list as old_NNN-slug.md. The list-name rule is judged by its own
  # deny reason, the one a misnamed list gets, since no step lets anyone write a finished spec's list.
  LIST_NAME_RULE='<origin NNN-slug>.md'
  out_misnamed=$(CW --cwd "$R" --path .workflow/specs/work-backlog/no-number.md 2>&1)
  out_old=$(CW --cwd "$R" --path .workflow/specs/work-backlog/old_012-alpha.md 2>&1)
  check "JRN-012 (spec 00014) an old_NNN-slug.md backlog list passes the list-name rule a misnamed list fails" \
    'grep -qF "$LIST_NAME_RULE" <<<"$out_misnamed" && ! grep -qF "$LIST_NAME_RULE" <<<"$out_old"' "$out_old"
  for bad in old_.md old_x01-short.md old-012-alpha.md old_old_012-alpha.md; do
    out_bad=$(CW --cwd "$R" --path ".workflow/specs/work-backlog/$bad" 2>&1)
    check "JRN-012 (spec 00014) the backlog list name $bad still fails the list-name rule while old_012-alpha.md passes it" \
      '! grep -qF "$LIST_NAME_RULE" <<<"$out_old" && grep -qF "$LIST_NAME_RULE" <<<"$out_bad"' "$out_bad"
  done
  # The origin of an old_ list is the Done folder spec of that name, so its step marker is read there.
  OLD_DONE=.workflow/specs/done/old_012-alpha
  mkdir -p "$R/$OLD_DONE"
  for s in 00.26 5.9; do
    printf 'step: "%s"\nupdated_at: "2026-11-02T10:00:00Z"\n' "$s" >"$R/$OLD_DONE/.step"
    t "JRN-012 (spec 00014) backlog list old_012-alpha.md at its Done spec's $s allow" 0 CW --cwd "$R" --path .workflow/specs/work-backlog/old_012-alpha.md
  done
  printf 'step: "3.7"\nupdated_at: "2026-11-02T10:00:00Z"\n' >"$R/$OLD_DONE/.step"
  t "JRN-012 (spec 00014) backlog list old_012-alpha.md at its Done spec's 3.7 deny" 2 CW --cwd "$R" --path .workflow/specs/work-backlog/old_012-alpha.md
  t "JRN-012 (spec 00014) the old_ list deny names its Done spec" 0 bash -c "CW --cwd '$R' --path .workflow/specs/work-backlog/old_012-alpha.md 2>&1 | grep -qF 'origin spec $OLD_DONE is at step 3.7'"
  rm -rf "${R:?}/$OLD_DONE"
  t "JRN-012 (spec 00014) backlog list old_012-alpha.md without a Done spec marker deny" 2 CW --cwd "$R" --path .workflow/specs/work-backlog/old_012-alpha.md
  mkdir -p "$R/.workflow/specs/work-backlog"; printf -- '---\nstatus: draft\n---\n' > "$R/.workflow/specs/work-backlog/spec.md"
  yq --front-matter=process -i '.status="done"' "$R/$D/spec.md"
  t "in-flight scan ignores work-backlog"     0 bash -c "CW --cwd '$R' --path .workflow/rules.md | grep -q 'no feature in flight'"
  rm -f "$R/.workflow/specs/work-backlog/spec.md"
  yq --front-matter=process -i '.status="in-progress"' "$R/$D/spec.md"
}

done_folder() {
  build_repo done_folder
  delta_in_flight
  echo "== check-write: the Done folder .workflow/specs/done/** (JRN-004, spec 007)"
  DN=.workflow/specs/done
  # A stray marker in done/ itself would let done/spec.md through as a spec file at a writer step; the Done folder rule must win.
  mkdir -p "$R/$DN"
  printf 'step: "0.3.19"\nupdated_at: "2026-10-30T10:00:00Z"\n' >"$R/$DN/.step"
  ST step $D 5.3 >/dev/null
  t "control: .workflow/GLOSSARY.md at 5.3 allow"   0 CW --cwd "$R" --path .workflow/GLOSSARY.md
  for p in $DN/012-x/spec.md $DN/012-x/tasks.md $DN/012-x/tasks/T01-a.md $DN/012-x/design-log.md $DN/012-x/pr-body.md \
    $DN/012-x/report.md $DN/012-x/codebase-map.md $DN/012-x/artifacts/T1/implementation.yaml $DN/00010-five/spec.md \
    $DN/012-x/GLOSSARY.md $DN/spec.md $DN/README.md $DN/.step; do
    t "done/** main session deny: $p"          2 CW --cwd "$R" --path "$p"
    t "done/** sub-agent deny: $p"             2 CW --cwd "$R" --path "$p" --agent impl
  done
  t "done/** case-insensitive deny"           2 CW --cwd "$R" --path .Workflow/Specs/Done/012-x/design-log.md
  t "done/** absolute path deny"              2 CW --cwd "$R" --path "$R/$DN/012-x/pr-body.md"
  t "done/** from worktree, main session deny" 2 CW --cwd "$WT" --path "$WT/$DN/012-x/spec.md"
  t "done/** from worktree, sub-agent deny"   2 CW --cwd "$WT" --path "$WT/$DN/012-x/report.md" --agent impl
  t "done/** deny reason names the Done folder" 0 bash -c "CW --cwd '$R' --path $DN/012-x/design-log.md 2>&1 >/dev/null | grep -qi 'done folder'"
  for p in .workflow/specs/done-x/012-x/design-log.md .workflow/specs/012-done/design-log.md .workflow/specs/012-x/done/notes.md \
    .workflow/specs/donex.md docs/specs/done/012-x/spec.md; do
    t "done look-alike not guarded: $p"       0 CW --cwd "$R" --path "$p" --agent a1
  done
  rm -f "$R/$DN/.step"
}

done_backlog() {
  build_repo done_backlog
  delta_in_flight
  ST step $D 5.3 >/dev/null
  DN=.workflow/specs/done
  mkdir -p "$R/$DN" "$R/.workflow/specs/work-backlog"
  echo "== check-write: the backlog list of a done spec (00020 JRN-001 to JRN-003)"
  # Once 5.7 sets a spec done its step can no longer change, so a leftover the stakeholder keeps after that reaches the list
  # only as a main-session write that appends one well-formed line and changes nothing else.
  C=.workflow/specs/008-closed
  CB=.workflow/specs/work-backlog/008-closed.md
  mkdir -p "$R/$C"; cp "$SRC/assets/spec.md" "$R/$C/spec.md"
  yq --front-matter=process -i '.status="done"' "$R/$C/spec.md"
  printf 'step: "5.7"\nupdated_at: "2026-11-20T10:00:00Z"\n' >"$R/$C/.step"
  LIST_HEADING=$(sed -n '1s/<NNN-slug>/008-closed/p' "$SRC/assets/work-backlog.md")
  LINE_B1='- [open] B1 bug (4.4): The retry loop never stops. Evidence: tests/x.sh:12 hangs.'
  LINE_B2='- [open] B2 refactor (5.5): Two helpers repeat the path split. Evidence: scripts/a.sh:40 and scripts/b.sh:18.'
  LINE_B3='- [open] B3 bug (5.8): The merge leaves a stale branch. Evidence: git branch -a lists spec/008-closed.'
  LINE_B4='- [open] B4 refactor (5.8): The close step repeats a path. Evidence: scripts/c.sh:7 and scripts/c.sh:31.'
  LINE_B5='- [open] B5 bug (5.8): The merge leaves a stale branch. Evidence: git branch -a lists spec/008-closed.'
  LINE_B1_EDITED='- [open] B1 bug (4.4): The retry loop stops too late. Evidence: tests/x.sh:12 hangs.'
  LINE_B1_PROMOTED='- [promoted] B1 bug (4.4): The retry loop never stops. Evidence: tests/x.sh:12 hangs. -> .workflow/specs/009-retry'
  LINE_MALFORMED='- [open] B3 bug: the merge leaves a stale branch'
  # backlog_list FILE LINE... : write a backlog list of 008-closed holding these lines under its heading.
  backlog_list() {
    local list_file=$1
    shift
    { printf '%s\n\n' "$LIST_HEADING"; printf '%s\n' "$@"; } >"$list_file"
  }
  backlog_list "$R/$CB" "$LINE_B1" "$LINE_B2"
  # The template's own line check prefixes each line with grep -n's line number; drop that prefix to test a bare line.
  LINE_PATTERN=$(sed -n "s/.*grep -vE '\(.*\)'\$/\1/p" "$SRC/assets/work-backlog.md" | sed 's/^\^\[0-9\]+:/^/')
  # lines_break_pattern LINE... : true when any of the lines fails the template's line check.
  lines_break_pattern() { printf '%s\n' "$@" | grep -vqE "$LINE_PATTERN"; }
  check "fixture: the list lines match the template's line check and the malformed line does not" \
    '[[ -n $LIST_HEADING && -n $LINE_PATTERN ]] && ! lines_break_pattern "$LINE_B1" "$LINE_B2" "$LINE_B3" "$LINE_B4" "$LINE_B5" "$LINE_B1_EDITED" "$LINE_B1_PROMOTED" && lines_break_pattern "$LINE_MALFORMED"' \
    "heading=$LIST_HEADING pattern=$LINE_PATTERN"
  backlog_list "$F/late-append-b3.md" "$LINE_B1" "$LINE_B2" "$LINE_B3"
  backlog_list "$F/late-append-two.md" "$LINE_B1" "$LINE_B2" "$LINE_B3" "$LINE_B4"
  backlog_list "$F/late-edited.md" "$LINE_B1_EDITED" "$LINE_B2" "$LINE_B3"
  backlog_list "$F/late-removed.md" "$LINE_B1" "$LINE_B3"
  backlog_list "$F/late-promoted.md" "$LINE_B1_PROMOTED" "$LINE_B2" "$LINE_B3"
  backlog_list "$F/late-b5.md" "$LINE_B1" "$LINE_B2" "$LINE_B5"
  backlog_list "$F/late-malformed.md" "$LINE_B1" "$LINE_B2" "$LINE_MALFORMED"

  t "00020 JRN-001 a done spec at 5.7: appending one well-formed open line B3 is allowed" \
    0 CW --cwd "$R" --path $CB --proposed "$F/late-append-b3.md"
  t "00020 JRN-003 (guard) a done spec: the same append from a sub-agent is denied" \
    2 CW --cwd "$R" --path $CB --proposed "$F/late-append-b3.md" --agent impl
  t "00020 JRN-003 (guard) a done spec: a write without proposed content is denied" 2 CW --cwd "$R" --path $CB
  t "00020 JRN-003 (guard) a done spec: appending two lines is denied" 2 CW --cwd "$R" --path $CB --proposed "$F/late-append-two.md"
  t "00020 JRN-003 (guard) a done spec: editing an existing line while appending is denied" \
    2 CW --cwd "$R" --path $CB --proposed "$F/late-edited.md"
  t "00020 JRN-003 (guard) a done spec: removing a line while appending is denied" \
    2 CW --cwd "$R" --path $CB --proposed "$F/late-removed.md"
  t "00020 JRN-003 (guard) a done spec: marking a line promoted while appending is denied" \
    2 CW --cwd "$R" --path $CB --proposed "$F/late-promoted.md"
  t "00020 JRN-003 (guard) a done spec: appending B5 where B3 is next is denied" 2 CW --cwd "$R" --path $CB --proposed "$F/late-b5.md"
  t "00020 JRN-003 (guard) a done spec: appending a malformed line is denied" \
    2 CW --cwd "$R" --path $CB --proposed "$F/late-malformed.md"
  late_deny=$(CW --cwd "$R" --path $CB 2>&1 >/dev/null)
  check "00020 JRN-003 the deny for a done spec names the append rule and does not say to set step 00.26 or 5.9" \
    'grep -qi "append" <<<"$late_deny" && ! grep -q "status-transition.sh step" <<<"$late_deny"' "$late_deny"

  # After the 5.8 move the spec sits in the Done folder with no step marker; its list stays under work-backlog.
  mv "$R/$C" "$R/$DN/008-closed"
  rm -f "$R/$DN/008-closed/.step"
  t "00020 JRN-002 a done spec in the Done folder, no step marker: appending one well-formed open line B3 is allowed" \
    0 CW --cwd "$R" --path $CB --proposed "$F/late-append-b3.md"
  rm -f "$R/$CB"
  LINE_FIRST='- [open] B1 bug (5.8): The merge leaves a stale branch. Evidence: git branch -a lists spec/008-closed.'
  backlog_list "$F/late-new-list.md" "$LINE_FIRST"
  t "00020 JRN-002 a done spec in the Done folder with no list: creating it as the template heading plus one open B1 line is allowed" \
    0 CW --cwd "$R" --path $CB --proposed "$F/late-new-list.md"
  rm -rf "${R:?}/$DN/008-closed"
}

sections_run marker prefixes spec_md spec_creation tasks_md work_backlog done_folder done_backlog

shellcheck_files "shellcheck: scripts under test" "$SRC/scripts/check-write.sh" "$SRC/scripts/_done-backlog.sh"
finish
