#!/usr/bin/env bash
# Suite: run-toolchain.sh (feature-workflow/scripts).
# Covers: toolchain key order and skipping, serve keys never run, --e2e, failure digest and --tail, evidence files,
#   missing profile / unclassified work type / usage errors, a key still set to a `TODO:` placeholder (refused before anything
#   runs, naming the profile and key; a skipped key is not checked), evidence in the checkout an agent worktree sits in, commands run in --cwd,
#   the tree hash (recorded, --tree-hash, untracked files, workflow data, the Tier A files nothing reads and the model map ignored, rules and profiles counted, a gitignored data folder present, and the orchestrator and sign-off describing it so),
#   --reuse hits and misses (whole records across profile files, single keys by command), --reuse-check, test_scoped on the own list alone,
#   reuse across trees (with no reuse_inert in the profile, comment-only and doc-only edits run the test key again),
#   and changed-file scoping (an agent worktree off the spec branch gets its committed, uncommitted, deleted and untracked changes
#   in WF_CHANGED_FILES, WF_CHANGED_FILES_FILE and WF_CHANGED_BASE and a `changed` count; the spec checkout, a worktree on the spec
#   branch, a missing spec branch or a profile without test_scoped runs `test` whole). JRN-005: run from a spec worktree or its
#   agent worktree, every key gets that spec's WF_SLOT, WF_INSTANCE and WF_PORT_OFFSET (0, main, 0 in the main checkout), and
#   services_up runs once in the spec worktree before the first test or e2e key that runs, never when both are skipped or on a
#   reuse hit; a failing services_up fails the run before test, with its output in the evidence. JRN-003: a link into the main
#   checkout fails the run, naming it, before any key, and writes no evidence; a link outside the repository passes. A failing
#   services_up skips both test and e2e after one call, and a worktree outside any spec worktree exits 2 with nothing run.
#   Spec 00022 (honest test results): JRN-001 a record's `selection` (own, excluded, changed, scoped, e2e, services_up) is part of
#   reuse: a gate re-run after a task is done, a task whose own selectors changed and a run without --e2e after one with it
#   do not reuse; JRN-002 a whole-record hit carries reused_from, reused_tree, reused_at and the selection; JRN-003 a test pass
#   crosses trees only when every changed path matches the profile's reuse_inert globs (a Markdown file outside them runs
#   the tests; the reused result gives a reuse_inert reason); JRN-004 with `test_report`, the stub runner's JUnit report and
#   exit give the test status pass, empty, interrupted (no report, exit 128 or more, a cut-off report), expected (failures
#   only in unfinished tasks' test ids), baseline (the rest in artifacts/baseline/test-failures.txt) or fail, with only
#   empty, interrupted and fail exiting 1, and `tests` lists ran, expected, baseline and failed ids (classname.name);
#   JRN-005 without `test_report` a failing test exits 1 as fail even with unfinished tasks excluded, and `unscoped` is in
#   neither the record, stderr nor the header; JRN-006 `--task-id baseline` writes the failing ids to
#   artifacts/baseline/test-failures.txt, leaving out ids a task's tests selector names, and a later gate failing only those
#   passes as baseline, naming them in the digest. A task's own red Phase 1 test and a done task's red Phase 1 test fail
#   the run even when the baseline list names them.
#   A run stopped by TERM exits non-zero and leaves no passing toolchain.json beside its partial toolchain.txt.
#   Done tasks: a done task's Phase 1 tests stay excluded (a failure there is expected) in a sibling task worktree cut before
#   its merge, and run and fail once the sibling branch merges the spec branch; a done task with no result file, a head commit
#   the repository does not hold or none recorded stays excluded everywhere; the spec checkout's gate runs a merged done task's tests.
#   Edge cases: sign-off's --reuse-check hits when every task is done; an exit of 0 with no report, a report of skipped tests
#   only and a nonzero exit with no failing test fail the run; a baseline run without test_report writes one `#` line; a
#   TODO: placeholder in test_report or reuse_inert is refused with exit 2, but not when the test key is skipped.
#   Every fixture setup step stops the suite with "setup failed: <step>" when it fails.
# shellcheck disable=SC2016,SC2329  # check expressions are single-quoted and eval'd on purpose; sections run through sections_run
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

new_workdir
setup_step "copy .agents/ into the scaffold copy" copy_agents "$WORK/scaffold"
RT="$WORK/scaffold/.agents/skills/feature-workflow/scripts/run-toolchain.sh"
T=$WORK/fx
mkdir -p "$T"
# Each section builds its own fixture repository under $T and names its own files there, so sections_run runs them side by
# side; none reads the process's working directory except main_repo, which enters its repository.
main_repo() {
  setup_step "create the fixture repository $T/repo" git_init_repo "$T/repo"
  cd "$T/repo" || { echo "setup failed: enter the fixture repository $T/repo"; exit 2; }
  mkdir -p .workflow/profiles .workflow/specs/001-x
  cat > .workflow/profiles/fake.md <<'P'
# Profile: fake
## Toolchain
```yaml
lint: "echo linting; true"
typecheck: "true"
format: ""
boundary: "echo boundary-ok"
e2e: "echo e2e-ran"
test: "echo test-ran"
serve: "touch SERVE_RAN"
serve_ready: "touch SERVE_READY_RAN"
config:
  lint: "x"
rule_set: ""
```
## Mini-review checklist
- [ ] x
P
  sed 's/typecheck: "true"/typecheck: "for i in 1 2 3; do echo err line $i; done; false"/' .workflow/profiles/fake.md > .workflow/profiles/bad.md
  printf -- '---\ntasks:\n  - id: T1\n    work_type: fake\n  - id: T2\n    work_type: null\n---\n' > .workflow/specs/001-x/tasks.md
  git_commit_all "$T/repo" i

  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id T1 --cwd . 2>/dev/null); rc=$?
  eq allpass-rc "$rc" 0
  eq allpass-status "$(jq -r .status <<<"$out")" pass
  eq skipped "$(jq -r '[.results[]|select(.status=="skipped")|.key]|join(",")' <<<"$out")" format
  eq ran "$(jq .ran <<<"$out")" 4
  eq order "$(jq -r '[.results[].key]|join(",")' <<<"$out")" "lint,typecheck,format,boundary,test"
  t test-key-ran 0 grep -q "test-ran" .workflow/specs/001-x/artifacts/T1/toolchain.txt
  t serve-never-run 0 test ! -e SERVE_RAN -a ! -e SERVE_READY_RAN
  t evidence 0 grep -q "linting" .workflow/specs/001-x/artifacts/T1/toolchain.txt
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id T1 --e2e 2>/dev/null)
  eq e2e-ran "$(jq .ran <<<"$out")" 5
  eq e2e-last "$(jq -r '.results[-1].key' <<<"$out")" e2e
  t serve-never-run-e2e 0 test ! -e SERVE_RAN
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id T3 --work-type bad --tail 2 2>"$T/err"); rc=$?
  eq fail-rc "$rc" 1
  eq fail-status "$(jq -r .status <<<"$out")" fail
  eq fail-others-ran "$(jq .ran <<<"$out")" 4
  eq digest-tail "$(jq -r .digest <<<"$out" | grep -c '^err line')" 2
  t stderr-digest 0 grep -q "typecheck" "$T/err"
  t digest-file 0 test -f .workflow/specs/001-x/artifacts/T3/toolchain-digest.txt
  # missing key (profile without lint)
  grep -v '^lint' .workflow/profiles/fake.md > .workflow/profiles/nolint.md
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id T4 --work-type nolint 2>/dev/null)
  eq missing-key "$(jq -r '.results[0].status' <<<"$out")" skipped
  # missing profile, unclassified task, usage
  t noprofile-rc 2 "$RT" --spec-dir .workflow/specs/001-x --task-id T1 --work-type nope
  t null-worktype-rc 2 "$RT" --spec-dir .workflow/specs/001-x --task-id T2
  t usage-rc 2 "$RT" --task-id T1
  # agent worktree: evidence goes to the checkout it sits in (kept out of git as the install block does)
  setup_step "keep the agent worktree folder out of git in $T/repo" exclude_from_git "$T/repo" '.workflow/.worktrees/'
  WT=$T/repo/.workflow/.worktrees/wt
  setup_step "add the agent worktree $WT" git -C "$T/repo" worktree add -q "$WT" -b wt
  rm -rf .workflow/specs/001-x/artifacts
  "$RT" --spec-dir .workflow/specs/001-x --task-id T1 --cwd "$WT" >/dev/null 2>&1
  eq wt-rc "$?" 0
  MAIN=$(pwd -P)
  t wt-evidence-main 0 test -f "$MAIN/.workflow/specs/001-x/artifacts/T1/toolchain.json"
  t wt-no-local 0 test ! -e "$WT/specs/001-x/artifacts"
  # commands run in the worktree
  sed 's/boundary: "echo boundary-ok"/boundary: "pwd"/' .workflow/profiles/fake.md > .workflow/profiles/pwd.md
  git_commit_all "$T/repo" p
  (cd "$WT" && git merge -q main 2>/dev/null)
  "$RT" --spec-dir .workflow/specs/001-x --task-id T5 --work-type pwd --cwd "$WT" >/dev/null 2>&1
  t runs-in-cwd 0 grep -q "$(cd "$WT" && pwd -P)" .workflow/specs/001-x/artifacts/T5/toolchain.txt
  grep -v '^test' .workflow/profiles/fake.md > .workflow/profiles/notest.md
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id T6 --work-type notest 2>/dev/null)
  eq missing-test-skipped "$(jq -r '.results[]|select(.key=="test")|.status' <<<"$out")" skipped
  # --skip: repeatable, reported as skipped by caller; unknown key is a usage error
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id T7 --work-type fake --skip test --skip lint 2>/dev/null)
  eq skip-ran "$(jq .ran <<<"$out")" 2
  eq skip-keys "$(jq -r '[.results[]|select(.status=="skipped")|.key]|join(",")' <<<"$out")" "lint,format,test"
  eq skip-reason "$(jq -r '.results[]|select(.key=="test")|.reason' <<<"$out")" "skipped by caller"
  t skip-not-run 0 grep -q "typecheck" .workflow/specs/001-x/artifacts/T7/toolchain.txt
  t skip-test-absent 1 grep -q "test-ran" .workflow/specs/001-x/artifacts/T7/toolchain.txt
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id T7 --work-type fake --e2e --skip e2e 2>/dev/null)
  eq skip-e2e "$(jq -r '.results[-1]|.key+":"+.reason' <<<"$out")" "e2e:skipped by caller"
  t skip-unknown-rc 2 "$RT" --spec-dir .workflow/specs/001-x --task-id T7 --work-type fake --skip serve
  t skip-novalue-rc 2 "$RT" --spec-dir .workflow/specs/001-x --task-id T7 --work-type fake --skip

  # tree hash: recorded in toolchain.json, stable, changed by an untracked file, not by workflow data
  check tree-recorded 'jq -r .tree .workflow/specs/001-x/artifacts/T7/toolchain.json | grep -Eqx "[0-9a-f]{40}"'
  h1=$("$RT" --tree-hash --cwd "$T/repo"); h2=$("$RT" --tree-hash --cwd "$T/repo")
  check tree-hash-stable 'grep -Eqx "[0-9a-f]{40}" <<<"$h1" && [ "$h1" = "$h2" ]' "$h1 $h2"
  eq tree-hash-matches-record "$(jq -r .tree .workflow/specs/001-x/artifacts/T7/toolchain.json)" "$h1"
  mkdir -p .workflow/specs/001-x/notes && echo x > .workflow/specs/001-x/notes/new.md
  eq tree-hash-ignores-specs "$("$RT" --tree-hash --cwd "$T/repo")" "$h1"
  # Sign-off and the retrospective edit Tier A files and the model map that no command reads; the rules, the profiles and other workflow files count.
  mkdir -p .workflow/decisions/adr
  for f in capabilities.md review-lessons.md GLOSSARY.md decisions/adr/0001-x.md model-map.yaml; do echo tier-a > ".workflow/$f"; done
  eq tree-hash-ignores-tier-a "$("$RT" --tree-hash --cwd "$T/repo")" "$h1"
  echo rules > .workflow/rules.md
  check tree-hash-counts-rules '[ "$("$RT" --tree-hash --cwd "$T/repo")" != "$h1" ]'
  rm -f .workflow/rules.md
  cp .workflow/profiles/fake.md "$T/fake.md.orig" && echo edited >> .workflow/profiles/fake.md
  check tree-hash-counts-profiles '[ "$("$RT" --tree-hash --cwd "$T/repo")" != "$h1" ]'
  mv "$T/fake.md.orig" .workflow/profiles/fake.md
  mkdir -p .workflow/tools && echo x > .workflow/tools/config.txt
  check tree-hash-counts-other-workflow-files '[ "$("$RT" --tree-hash --cwd "$T/repo")" != "$h1" ]'
  rm -rf .workflow/tools .workflow/decisions .workflow/model-map.yaml .workflow/capabilities.md .workflow/review-lessons.md .workflow/GLOSSARY.md
  echo x > untracked.txt
  check tree-hash-untracked '[ "$("$RT" --tree-hash --cwd "$T/repo")" != "$h1" ]'
  rm -f untracked.txt
  h3=$("$RT" --tree-hash --cwd "$WT")
  echo y > "$WT/untracked.txt"
  check tree-hash-worktree 'grep -Eqx "[0-9a-f]{40}" <<<"$h3" && [ "$("$RT" --tree-hash --cwd "$WT")" != "$h3" ]' "$h3"
  rm -f "$WT/untracked.txt"
  printf '.workflow/.handoff/\n' > .gitignore && mkdir -p .workflow/.handoff
  h4=$("$RT" --tree-hash --cwd "$T/repo" 2>/dev/null)
  echo x > .workflow/.handoff/h.md
  check tree-hash-ignored-data-folder 'grep -Eqx "[0-9a-f]{40}" <<<"$h4" && [ "$("$RT" --tree-hash --cwd "$T/repo" 2>/dev/null)" = "$h4" ]' "$h4"
  rm -rf .gitignore .workflow/.handoff
  mkdir -p "$T/nogit"
  t tree-hash-no-repo-rc 2 "$RT" --tree-hash --cwd "$T/nogit"
  t run-no-repo-rc 2 "$RT" --spec-dir .workflow/specs/001-x --task-id T1 --work-type fake --cwd "$T/nogit"

  # A toolchain value that still reads TODO: stops the run before any command, naming the profile file and the key.
  TM=$T/todo-marker
  cat > .workflow/profiles/todo.md <<P
## Toolchain
\`\`\`yaml
lint: "echo lint >> '$TM'"
test: "  TODO: the command that runs the tests"
\`\`\`
P
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id TD1 --work-type todo 2>&1); rc=$?
  eq todo-rc "$rc" 2
  check todo-names-profile-and-key 'grep -qF ".workflow/profiles/todo.md" <<<"$out" && grep -qF "key '"'"'test'"'"'" <<<"$out"' "$out"
  check todo-runs-nothing '[ ! -e "$TM" ] && [ ! -e .workflow/specs/001-x/artifacts/TD1/toolchain.json ]' "$out"
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id TD2 --work-type todo --skip test 2>&1); rc=$?
  eq todo-key-skipped-runs "$rc:$(cat "$TM" 2>/dev/null)" "0:lint"
  rm -f .workflow/profiles/todo.md "$TM"

  # --reuse: a passing record of the same tree, profile and keys is copied instead of running anything
  M=$T/marker
  cat > .workflow/profiles/mark.md <<P
## Toolchain
\`\`\`yaml
lint: "true"
test: "echo run >> '$M'"
\`\`\`
P
  sed 's/lint: "true"/lint: "echo other"/' .workflow/profiles/mark.md > .workflow/profiles/mark2.md
  printf 'echo run >> %s; exit 1\n' "'$M'" > "$T/fail.sh"
  sed "s|test: .*|test: \"bash '$T/fail.sh'\"|" .workflow/profiles/mark.md > .workflow/profiles/markfail.md
  # The profiles are part of the tree, so every one the reuse checks name exists before the first run.
  cp .workflow/profiles/mark.md .workflow/profiles/markcopy.md
  sed 's/lint: "true"/lint: "echo third"/' .workflow/profiles/mark.md > .workflow/profiles/mark3.md
  git_commit_all "$T/repo" mark
  EVR=.workflow/specs/001-x/artifacts
  # lines : how many test commands have appended to the marker so far
  lines() { if [ -f "$M" ]; then wc -l < "$M" | tr -d ' '; else echo 0; fi; }
  "$RT" --spec-dir .workflow/specs/001-x --task-id R1 --work-type mark --reuse >/dev/null 2>&1
  eq reuse-first-runs "$(lines)" 1
  check reuse-first-no-reused-from '[ "$(jq -r ".reused_from // \"none\"" $EVR/R1/toolchain.json)" = none ]'
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id R1 --work-type mark --reuse 2>/dev/null); rc=$?
  eq reuse-hit-rc "$rc" 0
  eq reuse-hit-ran-nothing "$(lines)" 1
  eq reuse-hit-self "$(jq -r .reused_from "$EVR"/R1/toolchain.json)" R1
  eq reuse-hit-stdout "$(jq -r '.status + ":" + .reused_from' <<<"$out")" pass:R1
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id R2 --work-type mark --reuse 2>/dev/null); rc=$?
  eq reuse-copy-rc "$rc" 0
  eq reuse-copy-ran-nothing "$(lines)" 1
  check reuse-copy-files 'cmp -s $EVR/R1/toolchain.txt $EVR/R2/toolchain.txt && [ "$(jq -r ".reused_from + \":\" + .task_id" $EVR/R2/toolchain.json)" = R1:R2 ]'
  "$RT" --spec-dir .workflow/specs/001-x --task-id R3 --work-type mark >/dev/null 2>&1
  eq reuse-off-runs "$(lines)" 2
  # misses: changed tree, failing candidate, skipped key, scoped record of another task
  echo change > changed.txt
  "$RT" --spec-dir .workflow/specs/001-x --task-id R4 --work-type mark --reuse >/dev/null 2>&1
  eq reuse-miss-tree "$(lines)" 3
  check reuse-miss-tree-no-stamp '[ "$(jq -r ".reused_from // \"none\"" $EVR/R4/toolchain.json)" = none ]'
  rm -f changed.txt
  # another profile file with the same commands is a whole-record hit
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id R6 --work-type markcopy --reuse 2>/dev/null)
  eq reuse-hit-other-profile-file "$(lines)" 3
  eq reuse-hit-other-profile-stamp "$(jq -r '.reused_from + ":" + .work_type' <<<"$out")" R3:markcopy
  # another profile whose test command matches and lint differs: test is not run again, lint runs
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id R5 --work-type mark2 --reuse 2>/dev/null); rc=$?
  eq reuse-key-rc "$rc" 0
  eq reuse-key-test-not-run "$(lines)" 3
  eq reuse-key-test-stamp "$(jq -r '.results[] | select(.key=="test") | .status + ":" + .reused_from' <<<"$out")" pass:R3
  eq reuse-key-lint-ran "$(jq -r '[.ran, (.results[] | select(.key=="lint") | .reused_from // "none")] | map(tostring) | join(":")' <<<"$out")" 1:none
  check reuse-key-no-record-stamp '[ "$(jq -r ".reused_from // \"none\"" <<<"$out")" = none ] && grep -q "^other" $EVR/R5/toolchain.txt' "$out"
  t reuse-key-txt-names-source 0 grep -q "not run: passed on this tree in .*R3/toolchain.txt" "$EVR"/R5/toolchain.txt
  # --reuse-check reports a whole-record hit and writes nothing
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id post-merge --work-type mark --reuse-check 2>/dev/null); rc=$?
  eq reuse-check-hit "$rc:$out" 0:R3
  t reuse-check-hit-no-evidence 0 test ! -e "$EVR"/post-merge
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id post-merge --work-type mark3 --reuse-check 2>/dev/null); rc=$?
  eq reuse-check-key-hit-is-a-miss "$rc:$out:$(lines)" 1::3
  echo other change > changed2.txt
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id post-merge --work-type mark --reuse-check 2>/dev/null); rc=$?
  eq reuse-check-miss "$rc:$out:$(lines)" 1::3
  t reuse-check-miss-no-evidence 0 test ! -e "$EVR"/post-merge
  rm -f changed2.txt
  t reuse-check-with-reuse-rc 2 "$RT" --spec-dir .workflow/specs/001-x --task-id post-merge --work-type mark --reuse-check --reuse
  rm -rf "$EVR"
  "$RT" --spec-dir .workflow/specs/001-x --task-id F1 --work-type markfail --reuse >/dev/null 2>&1
  eq reuse-fail-first "$(lines)" 4
  "$RT" --spec-dir .workflow/specs/001-x --task-id F1 --work-type markfail --reuse >/dev/null 2>&1
  eq reuse-miss-failing "$(lines)" 5
  t reuse-miss-failing-digest 0 test -f "$EVR"/F1/toolchain-digest.txt
  rm -rf "$EVR"
  "$RT" --spec-dir .workflow/specs/001-x --task-id S1 --work-type mark --skip test >/dev/null 2>&1
  eq reuse-skip-first "$(lines)" 5
  "$RT" --spec-dir .workflow/specs/001-x --task-id S2 --work-type mark --reuse >/dev/null 2>&1
  eq reuse-miss-skipped "$(lines)" 6
  "$RT" --spec-dir .workflow/specs/001-x --task-id S3 --work-type mark --skip test --reuse >/dev/null 2>&1
  eq reuse-skipped-key-not-needed "$(jq -r .reused_from "$EVR"/S3/toolchain.json)" S1
  rm -rf "$EVR"
  "$RT" --spec-dir .workflow/specs/001-x --task-id P1 --work-type mark >/dev/null 2>&1
  jq '(.results[] | select(.key == "test")) += {scoped: true, own: 1, excluded: 0}' "$EVR"/P1/toolchain.json > "$T/p1.json"
  mv "$T/p1.json" "$EVR"/P1/toolchain.json
  "$RT" --spec-dir .workflow/specs/001-x --task-id P2 --work-type mark --reuse >/dev/null 2>&1
  eq reuse-miss-scoped-other-task "$(lines)" 8
  rm -rf "$EVR"

  # scoping: the task's own selectors alone switch to test_scoped; neither list runs test
  cat > .workflow/profiles/scope.md <<P
## Toolchain
\`\`\`yaml
test: "echo full >> '$M'"
test_scoped: "echo scoped >> '$M'; cat \"\$WF_TASK_TESTS_FILE\" > '$T/own.txt'"
\`\`\`
P
  printf -- '---\ntasks:\n  - {id: T1, status: done, work_type: scope, tests: [tests/scripts/a.sh, tests/scripts/b.sh]}\n  - {id: T2, status: in-progress, work_type: scope}\n  - {id: T3, status: done, work_type: scope, tests: [tests/scripts/c.sh]}\n---\n' > .workflow/specs/001-x/tasks.md
  # A done task's tests run only where its recorded head commit is in the checkout's history, so each done task records the fixture's commit.
  setup_step "record the done tasks' head commits in their result files" bash -c 'for id in T1 T3; do
      mkdir -p "$1/$id" && printf "head_commit: \"%s\"\n" "$2" > "$1/$id/implementation.yaml" || exit 1
    done' _ "$EVR" "$(git rev-parse HEAD)"
  : > "$M"
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id T1 2>/dev/null)
  eq scope-own-only-scoped "$(tail -n 1 "$M")" scoped
  eq scope-own-only-flags "$(jq -c '.results[] | select(.key=="test") | [.scoped, .own, .excluded]' <<<"$out")" '[true,2,0]'
  eq scope-own-file "$(tr '\n' ' ' < "$T/own.txt")" "tests/scripts/a.sh tests/scripts/b.sh "
  out=$("$RT" --spec-dir .workflow/specs/001-x --task-id T2 2>/dev/null)
  eq scope-none-full "$(tail -n 1 "$M")" full
  eq scope-none-no-flags "$(jq -c '.results[] | select(.key=="test") | has("scoped")' <<<"$out")" false

}
nocode_reuse() {
  echo "== --reuse across trees: with no reuse_inert in the profile, a test key runs again after any change, docs and comments included"
  N=$T/nocode
  setup_step "create the no-code fixture repository $N" git_init_repo "$N"
  mkdir -p "$N/.workflow/profiles" "$N/.workflow/specs/002-n" "$N/src"
  M2=$T/marker2
  cat > "$N/.workflow/profiles/nc.md" <<P
## Toolchain
\`\`\`yaml
lint: "echo lint >> '$M2'"
test: "echo test >> '$M2'"
\`\`\`
P
  printf -- '---\ntasks:\n  - {id: N1, status: in-progress, work_type: nc}\n---\n' > "$N/.workflow/specs/002-n/tasks.md"
  printf '#!/usr/bin/env bash\n# the old reason\necho hi\n' > "$N/src/s.sh"
  printf '# Title\n\nold text\n' > "$N/doc.md"
  git_commit_all "$N" init
  # marks WORD : how many times WORD has been appended to the second marker
  marks() { if [ -f "$M2" ]; then grep -c "^$1\$" "$M2"; else echo 0; fi; }
  NC() { "$RT" --spec-dir .workflow/specs/002-n --cwd "$N" --work-type nc "$@"; }
  NC --task-id N1 --reuse >/dev/null 2>&1
  eq nocode-first-run "$(marks lint):$(marks test)" 1:1
  out=$(NC --task-id N1 --reuse 2>/dev/null); rc=$?
  eq "an unchanged tree is still a whole-record hit" "$rc:$(marks lint):$(marks test):$(jq -r '.reused_from // "none"' <<<"$out")" 0:1:1:N1
  printf '#!/usr/bin/env bash\n# the new reason\n\necho hi\n' > "$N/src/s.sh"
  printf '# Title\n\nnew text\n' > "$N/doc.md"
  out=$(NC --task-id N1 --reuse 2>/dev/null); rc=$?
  eq "a comment-only and doc-only change runs lint and test again when the profile declares no reuse_inert" \
    "$rc:$(marks lint):$(marks test)" 0:2:2
  eq "the test result after a comment and doc change is not stamped as reused" \
    "$(jq -r '.results[] | select(.key=="test") | .reused_from // "none"' <<<"$out")" none
  NC --task-id N1 >/dev/null 2>&1
  eq nocode-without-reuse-runs "$(marks test)" 3
  rm -f "$M2"

}
changed_files() {
  echo "== changed-file scoping: an agent worktree gets the files changed since its branch left the spec branch"
  C=$T/changed
  setup_step "create the changed-file fixture repository $C" git_init_repo "$C"
  mkdir -p "$C/.workflow/profiles" "$C/.workflow/specs/003-c"
  M3=$T/marker3
  cat > "$C/.workflow/profiles/chg.md" <<P
## Toolchain
\`\`\`yaml
test: "echo full >> '$M3'"
test_scoped: "echo scoped >> '$M3'; cat \"\$WF_CHANGED_FILES_FILE\" > '$T/changed.txt'; echo \"[\$WF_CHANGED_FILES] \$WF_CHANGED_BASE\" > '$T/changed-env.txt'"
\`\`\`
P
  printf '## Toolchain\n```yaml\ntest: "echo plain >> %s"\n```\n' "'$M3'" > "$C/.workflow/profiles/plain.md"
  printf -- '---\ntasks:\n  - {id: T1, status: in-progress, work_type: chg}\n  - {id: T2, status: in-progress, work_type: plain}\n---\n' > "$C/.workflow/specs/003-c/tasks.md"
  printf 'a\n' > "$C/a.sh"; printf 'b\n' > "$C/b.txt"; printf 'c\n' > "$C/c.txt"
  git_commit_all "$C" init
  setup_step "keep the agent worktree folder out of git in $C" exclude_from_git "$C" '.workflow/.worktrees/'
  setup_step "create the spec branch spec/003-c" git -C "$C" branch -q spec/003-c
  SPEC_TIP=$(git -C "$C" rev-parse spec/003-c)
  CW=$C/.workflow/.worktrees/s003_t1
  setup_step "add the agent worktree $CW" git -C "$C" worktree add -q "$CW" -b task/003-c/T1-x spec/003-c
  printf 'a changed\n' > "$CW/a.sh"
  git -C "$CW" rm -q b.txt
  git -C "$CW" commit -q -m "task work"
  printf 'later\n' >> "$CW/c.txt"
  printf 'new\n' > "$CW/new.txt"
  CH() { "$RT" --spec-dir .workflow/specs/003-c "$@"; }
  : > "$M3"
  out=$(CH --task-id T1 --cwd "$CW" 2>/dev/null); rc=$?
  eq changed-rc "$rc" 0
  eq changed-scoped "$(tail -n 1 "$M3")" scoped
  eq changed-flags "$(jq -c '.results[] | select(.key=="test") | [.scoped, .own, .excluded, .changed]' <<<"$out")" '[true,0,0,4]'
  eq changed-file "$(tr '\n' ' ' < "$T/changed.txt")" "a.sh b.txt c.txt new.txt "
  eq changed-env "$(cat "$T/changed-env.txt")" "[a.sh b.txt c.txt new.txt] $SPEC_TIP"
  eq changed-evidence-copy "$(tr '\n' ' ' < "$C/.workflow/specs/003-c/artifacts/T1/changed-files.txt")" "a.sh b.txt c.txt new.txt "
  out=$(CH --task-id T1 --cwd "$C" 2>/dev/null)
  eq spec-checkout-runs-full "$(tail -n 1 "$M3"):$(jq -c '.results[] | select(.key=="test") | has("changed")' <<<"$out")" full:false
  setup_step "add a worktree on the spec branch" git -C "$C" worktree add -q "$C/.workflow/.worktrees/onspec" spec/003-c
  out=$(CH --task-id T1 --cwd "$C/.workflow/.worktrees/onspec" 2>/dev/null)
  eq worktree-on-spec-branch-runs-full "$(tail -n 1 "$M3")" full
  git -C "$C" worktree remove --force "$C/.workflow/.worktrees/onspec"
  out=$(CH --task-id T2 --cwd "$CW" 2>/dev/null); rc=$?
  eq changed-no-test-scoped-runs-test "$rc:$(tail -n 1 "$M3"):$(jq -c '.results[] | select(.key=="test") | [has("scoped"), .status]' <<<"$out")" '0:plain:[false,"pass"]'
  git -C "$C" branch -q -D spec/003-c
  out=$(CH --task-id T1 --cwd "$CW" 2>/dev/null)
  eq no-spec-branch-runs-full "$(tail -n 1 "$M3"):$(jq -c '.results[] | select(.key=="test") | has("changed")' <<<"$out")" full:false

}
services() {
  echo "== JRN-003 and JRN-005: the link check, the isolation values and services_up, run from a spec worktree"
  V=$T/svc
  setup_step "build the services fixture repository $V" make_fixture_repo "$V"
  SVC_LOG=$T/svc.log
  # The service command reads a flag file outside the project, so a test breaks it without changing the tree the reuse check hashes.
  UP_FAILS=$T/up-fails
  cat >"$T/key.sh" <<M
#!/usr/bin/env bash
echo "\$1 \${WF_SLOT:-unset} \${WF_INSTANCE:-unset} \${WF_PORT_OFFSET:-unset}" >>'$SVC_LOG'
M
  cat >"$T/up-cmd.sh" <<M
#!/usr/bin/env bash
echo "up \$(pwd -P) \${WF_SLOT:-unset} \${WF_INSTANCE:-unset} \${WF_PORT_OFFSET:-unset}" >>'$SVC_LOG'
if [ -e '$UP_FAILS' ]; then echo 'services_up failed: port 5432 is taken' >&2; exit 5; fi
M
  { install_gitignore_lines; echo .env; } >"$V/.gitignore"
  mkdir -p "$V/.workflow/profiles" "$V/.workflow/specs/007-svc"
  printf '## Toolchain\n```yaml\nlint: "bash %s lint"\ntest: "bash %s test"\ne2e: "bash %s e2e"\n```\n' "$T/key.sh" "$T/key.sh" "$T/key.sh" \
    >"$V/.workflow/profiles/svc.md"
  printf '## Workflow settings\n\n```yaml\nservices_up: "bash %s"\n```\n' "$T/up-cmd.sh" >"$V/.workflow/rules.md"
  git_commit_all "$V" "fixture: services"
  echo 'SECRET=main' >"$V/.env"
  echo 'outside' >"$T/outside.env"
  echo '# Spec' >"$V/.workflow/specs/007-svc/spec.md"
  setup_step "create the spec worktree for 007-svc" \
    bash -c 'cd "$1" && bash .agents/skills/feature-workflow/scripts/spec-worktree.sh create .workflow/specs/007-svc' _ "$V"
  WV=$V/.workflow/.spec-worktrees/007-svc
  # RV CWD ARGS... : run the toolchain for spec 007-svc under the svc profile from CWD, with a fresh call log.
  RV() { local cwd=$1; shift; rm -f "$SVC_LOG"; "$RT" --spec-dir .workflow/specs/007-svc --work-type svc --cwd "$cwd" "$@"; }
  # calls : the logged key and service calls of the last run, joined by |.
  calls() { if [ -f "$SVC_LOG" ]; then tr '\n' '|' <"$SVC_LOG"; fi; }
  SVC_EV=$WV/.workflow/specs/007-svc/artifacts

  RV "$V" --task-id M1 --skip test >/dev/null 2>&1
  eq "the main checkout's keys get slot 0, instance main and offset 0" "$(calls)" "lint 0 main 0|"
  out=$(RV "$WV" --task-id V1 2>/dev/null); rc=$?
  eq "JRN-005 services_up runs once, in the spec worktree, after lint and before test, and every key gets the isolation values" \
    "$rc:$(calls)" "0:lint 1 s007 100|up $WV 1 s007 100|test 1 s007 100|"
  t "JRN-005 the services_up run is in the evidence" 0 grep -q services_up "$SVC_EV/V1/toolchain.txt"
  RV "$WV" --task-id V2 --e2e --skip test >/dev/null 2>&1
  eq "JRN-005 services_up runs before e2e when test is skipped" "$(calls)" "lint 1 s007 100|up $WV 1 s007 100|e2e 1 s007 100|"
  RV "$WV" --task-id V3 --e2e >/dev/null 2>&1
  eq "JRN-005 one services_up call serves both test and e2e" "$(calls)" "lint 1 s007 100|up $WV 1 s007 100|test 1 s007 100|e2e 1 s007 100|"
  RV "$WV" --task-id V4 --skip test >/dev/null 2>&1
  eq "JRN-005 no services_up when test is skipped and e2e is not asked for" "$(calls)" "lint 1 s007 100|"
  out=$(RV "$WV" --task-id V1 --reuse 2>/dev/null)
  check "JRN-005 no services_up on a reuse hit" '[ -n "$(jq -r ".reused_from // empty" <<<"$out")" ] && [ -z "$(calls)" ]' "$(calls) $out"
  AV=$WV/.workflow/.worktrees/s007_t1
  setup_step "add the agent worktree $AV" git -C "$WV" worktree add -q "$AV" -b task/007-svc/T1 spec/007-svc
  RV "$AV" --task-id V5 >/dev/null 2>&1
  eq "JRN-005 from an agent worktree, services_up runs in its spec worktree and the keys get the spec's values" \
    "$(calls)" "lint 1 s007 100|up $WV 1 s007 100|test 1 s007 100|"
  git -C "$WV" worktree remove --force "$AV"
  touch "$UP_FAILS"
  out=$(RV "$WV" --task-id V6 2>/dev/null); rc=$?
  check "JRN-005 a failing services_up fails the run and the test key does not run" \
    '[ $rc -eq 1 ] && [ "$(jq -r .status <<<"$out")" = fail ] && ! grep -q "^test " "$SVC_LOG"' "rc=$rc $(calls)"
  t "JRN-005 the failing services_up output is in the evidence" 0 grep -q "port 5432 is taken" "$SVC_EV/V6/toolchain.txt"
  rm -f "$UP_FAILS"
  rm -f "$WV/.env"
  ln -s "$V/.env" "$WV/.env"
  out=$(RV "$WV" --task-id V7 2>&1); rc=$?
  check "JRN-003 a link into the main checkout fails the run, naming the link, before any key runs" \
    '[ $rc -eq 1 ] && grep -q "\.env" <<<"$out" && [ -z "$(calls)" ]' "rc=$rc calls=$(calls) $out"
  rm -f "$WV/.env"
  ln -s "$T/outside.env" "$WV/.env"
  out=$(RV "$WV" --task-id V8 2>&1); rc=$?
  eq "JRN-003 a link to a file outside the repository passes" "$rc" 0
  t "a refused link check writes no evidence" 0 test ! -e "$SVC_EV/V7/toolchain.json"
  rm -f "$WV/.env"
  touch "$UP_FAILS"
  out=$(RV "$WV" --task-id V9 --e2e 2>/dev/null); rc=$?
  eq "a failing services_up is tried once and neither test nor e2e runs" "$rc:$(calls)" "1:lint 1 s007 100|up $WV 1 s007 100|"
  eq "a failing services_up is a failed result and the keys that need it are skipped" \
    "$(jq -c '[.results[] | select(.key == "services_up" or .key == "test" or .key == "e2e") | [.key, .status]]' <<<"$out")" \
    '[["services_up","fail"],["test","skipped"],["e2e","skipped"]]'
  rm -f "$UP_FAILS"
  setup_step "add a worktree outside any spec worktree" git -C "$V" worktree add -q "$T/svc-loose" -b loose
  out=$(RV "$T/svc-loose" --task-id V10 2>&1); rc=$?
  check "a worktree outside any spec worktree has no isolation values, so nothing runs and the exit is 2" \
    '[ $rc -eq 2 ] && [ -z "$(calls)" ]' "rc=$rc calls=$(calls) $out"
  git -C "$V" worktree remove --force "$T/svc-loose"

}
selection_reuse() {
  echo "== JRN-001 to JRN-003: a reused result carries the selection that produced it, and crosses trees only for reuse_inert paths"
  REUSE_REPO=$T/honest-reuse
  SEL_MARK=$T/selection-marker
  setup_step "create the reuse fixture repository $REUSE_REPO" git_init_repo "$REUSE_REPO"
  setup_step "create the reuse fixture folders" mkdir -p "$REUSE_REPO/.workflow/profiles" "$REUSE_REPO/.workflow/specs/010-sel" \
    "$REUSE_REPO/.workflow/specs/011-rec" "$REUSE_REPO/.workflow/specs/012-inert" "$REUSE_REPO/docs"
  cat > "$REUSE_REPO/.workflow/profiles/sel.md" <<P
## Toolchain
\`\`\`yaml
test: "echo full >> '$SEL_MARK'"
test_scoped: "echo scoped >> '$SEL_MARK'"
e2e: "echo e2e >> '$SEL_MARK'"
\`\`\`
P
  cat > "$REUSE_REPO/.workflow/profiles/inert.md" <<P
## Toolchain
\`\`\`yaml
test: "echo inert >> '$SEL_MARK'"
reuse_inert: ["README.md", "notes/**"]
\`\`\`
P
  printf '# Readme\n\nfirst\n' > "$REUSE_REPO/README.md"
  printf '# Guide\n\nfirst\n' > "$REUSE_REPO/docs/guide.md"
  cat > "$REUSE_REPO/.workflow/specs/010-sel/tasks.md" <<'TASKS'
---
tasks:
  - {id: T1, status: done, work_type: sel, tests: [sel/a]}
  - {id: T2, status: pending, work_type: sel, tests: [sel/b]}
  - {id: T3, status: pending, work_type: sel, tests: [sel/c]}
---
TASKS
  setup_step "commit the reuse fixture" git_commit_all "$REUSE_REPO" init
  # A done task's tests run only where its recorded head commit is in the checkout's history, so each task records the fixture's commit.
  setup_step "record each task's head commit in its result file" bash -c 'for id in T1 T2 T3; do
      mkdir -p "$1/artifacts/$id" && printf "head_commit: \"%s\"\n" "$2" > "$1/artifacts/$id/implementation.yaml" || exit 1
    done' _ "$REUSE_REPO/.workflow/specs/010-sel" "$(git -C "$REUSE_REPO" rev-parse HEAD)"
  # runs_of WORD : how many times a toolchain command has appended WORD to the selection marker.
  runs_of() { if [ -f "$SEL_MARK" ]; then grep -c "^$1\$" "$SEL_MARK"; else echo 0; fi; }
  # edit_tasks YQ_EXPR : change spec 010-sel's task records the way status-transition.sh would. tasks.md is workflow data,
  # which the tree hash leaves out, so the checkout's tree stays the same and only the selection changes.
  # shellcheck disable=SC2329  # called through setup_step, which shellcheck cannot see into
  edit_tasks() { yq --front-matter=process -i "$1" "$REUSE_REPO/.workflow/specs/010-sel/tasks.md"; }
  SEL() { "$RT" --spec-dir .workflow/specs/010-sel --cwd "$REUSE_REPO" --work-type sel "$@"; }
  GATE() { SEL --task-id gate-3.9-w1 --exclude-unfinished --reuse; }

  out=$(GATE 2>/dev/null)
  eq "JRN-001 the first gate run runs test_scoped" "$(runs_of scoped)" 1
  eq "JRN-001 the gate record's selection lists the unfinished tasks' selectors as excluded, sorted" \
    "$(jq -c '.selection.excluded' <<<"$out")" '["sel/b","sel/c"]'
  eq "JRN-001 the gate record's selection says test_scoped ran" "$(jq -c '.selection.scoped' <<<"$out")" true
  setup_step "mark T2 done" edit_tasks '(.tasks[] | select(.id == "T2")).status = "done"'
  out=$(GATE 2>/dev/null)
  eq "JRN-001 after T2 is done the same gate on the same tree runs its tests again instead of reusing" \
    "$(runs_of scoped):$(jq -r '.reused_from // "none"' <<<"$out")" 2:none
  eq "JRN-001 the new gate record excludes only the selector of the task still unfinished" \
    "$(jq -c '.selection.excluded' <<<"$out")" '["sel/c"]'
  setup_step "mark T3 done" edit_tasks '(.tasks[] | select(.id == "T3")).status = "done"'
  out=$(GATE 2>/dev/null)
  eq "JRN-001 with every task done the gate runs the whole test command" "$(runs_of full)" 1
  eq "JRN-001 with every task done the gate record's selection lists no excluded selector" \
    "$(jq -c '.selection.excluded' <<<"$out")" '[]'
  SEL --task-id T1 --reuse >/dev/null 2>&1
  scoped_runs=$(runs_of scoped)
  setup_step "give T1 another selector" edit_tasks '(.tasks[] | select(.id == "T1")).tests += ["sel/x"]'
  out=$(SEL --task-id T1 --reuse 2>/dev/null)
  eq "JRN-001 a task whose own selectors changed runs its tests again on the same tree" "$(runs_of scoped)" $((scoped_runs + 1))
  eq "JRN-001 the task record's selection lists its own selectors, sorted" "$(jq -c '.selection.own' <<<"$out")" '["sel/a","sel/x"]'
  SEL --task-id E1 --e2e >/dev/null 2>&1
  out=$(SEL --task-id E1 --reuse 2>/dev/null)
  eq "JRN-001 a run without --e2e does not take over the record of a run with --e2e" \
    "$(jq -c '[.selection.e2e, ([.results[].key] | index("e2e"))]' <<<"$out")" '[false,null]'
  full_runs=$(runs_of full)
  SEL --task-id sign-off-5.4 --reuse >/dev/null 2>&1
  out=$(SEL --task-id post-merge --reuse-check 2>/dev/null); rc=$?
  check "with every task done, sign-off's run and its --reuse-check after an unchanged merge select the same tests, so neither runs them" \
    '[ $rc -eq 0 ] && [ -n "$out" ] && [ "$(runs_of full)" = "$full_runs" ]' "rc=$rc out=$out full=$(runs_of full) before=$full_runs"

  REC() { "$RT" --spec-dir .workflow/specs/011-rec --cwd "$REUSE_REPO" --work-type sel "$@"; }
  REC --task-id R1 >/dev/null 2>&1
  full_runs=$(runs_of full)
  out=$(REC --task-id R2 --reuse 2>/dev/null); rc=$?
  eq "JRN-002 a run with the same tree, commands and selection runs nothing" "$rc:$(runs_of full)" "0:$full_runs"
  r1_tree=$(jq -r .tree "$REUSE_REPO/.workflow/specs/011-rec/artifacts/R1/toolchain.json" 2>/dev/null)
  eq "JRN-002 the reused record names the run that produced it and that run's tree" \
    "$(jq -r '[.reused_from, .reused_tree] | map(. // "missing") | join(" ")' <<<"$out")" "R1 $r1_tree"
  check "JRN-002 the reused record says when the supplying run ran" \
    'jq -e ".reused_at | type == \"string\" and test(\"^[0-9]{4}-[0-9]{2}-[0-9]{2}T\")" <<<"$out" >/dev/null' "$out"
  eq "JRN-002 the reused record carries the selection it was produced with" \
    "$(jq -c '.selection | [.own, .excluded, .changed, .scoped, .e2e, .services_up]' <<<"$out")" '[[],[],[],false,false,""]'

  INERT() { "$RT" --spec-dir .workflow/specs/012-inert --cwd "$REUSE_REPO" --work-type inert --task-id I1 --reuse; }
  INERT >/dev/null 2>&1
  eq "JRN-003 the first run of the reuse_inert profile runs the tests" "$(runs_of inert)" 1
  printf '# Guide\n\nsecond\n' > "$REUSE_REPO/docs/guide.md"
  INERT >/dev/null 2>&1
  eq "JRN-003 a Markdown change outside reuse_inert runs the tests again" "$(runs_of inert)" 2
  printf '# Readme\n\nsecond\n' > "$REUSE_REPO/README.md"
  out=$(INERT 2>/dev/null)
  eq "JRN-003 a change only to a reuse_inert path runs no tests" "$(runs_of inert)" 2
  check "JRN-003 the reused test result names its source run and gives the reuse_inert reason" \
    'jq -e ".results[] | select(.key == \"test\") | .reused_from == \"I1\" and (.reason // \"\" | test(\"reuse_inert\"))" <<<"$out" >/dev/null' "$out"

}
junit_outcomes() {
  echo "== JRN-004 to JRN-006: test outcomes from a JUnit report, a failure without one, and the baseline list"
  JUNIT_REPO=$T/honest-junit
  JUNIT_STUB=$T/junit-stub.sh
  setup_step "create the JUnit fixture repository $JUNIT_REPO" git_init_repo "$JUNIT_REPO"
  setup_step "create the JUnit fixture folders" mkdir -p "$JUNIT_REPO/.workflow/profiles" "$JUNIT_REPO/.workflow/specs/013-out" "$JUNIT_REPO/.workflow/specs/014-base"
  cat > "$JUNIT_REPO/.workflow/profiles/junit.md" <<P
## Toolchain
\`\`\`yaml
test: "bash '$JUNIT_STUB'"
test_report: "out/report.xml"
\`\`\`
P
  cat > "$JUNIT_REPO/.workflow/profiles/noreport.md" <<P
## Toolchain
\`\`\`yaml
test: "bash '$JUNIT_STUB'"
\`\`\`
P
  printf 'out/\n' > "$JUNIT_REPO/.gitignore"
  printf -- '---\ntasks:\n  - {id: T1, status: done, work_type: junit, tests: [suite.a_test]}\n  - {id: T2, status: pending, work_type: junit, tests: [suite.b_test]}\n---\n' \
    > "$JUNIT_REPO/.workflow/specs/013-out/tasks.md"
  printf -- '---\ntasks:\n  - {id: T1, status: pending, work_type: junit, tests: [suite.own_test]}\n---\n' > "$JUNIT_REPO/.workflow/specs/014-base/tasks.md"
  setup_step "commit the JUnit fixture" git_commit_all "$JUNIT_REPO" init

  # junit_report CASE... : a JUnit report with one testcase of classname "suite" per CASE: NAME passes, NAME:fail fails.
  junit_report() {
    local case_spec name testcases="" failures=0
    for case_spec in "$@"; do
      name=${case_spec%:fail}
      if [ "$name" != "$case_spec" ]; then
        failures=$((failures + 1))
        testcases+="<testcase classname=\"suite\" name=\"$name\"><failure message=\"boom\">boom</failure></testcase>"
      else
        testcases+="<testcase classname=\"suite\" name=\"$name\"/>"
      fi
    done
    printf '<?xml version="1.0" encoding="UTF-8"?>\n<testsuites tests="%s" failures="%s"><testsuite name="suite" tests="%s" failures="%s">%s</testsuite></testsuites>\n' \
      "$#" "$failures" "$#" "$failures" "$testcases"
  }
  # junit_stub EXIT [REPORT] : make the profiles' test command remove any earlier report, write REPORT to out/report.xml when
  # one is given, and exit with EXIT.
  junit_stub() {
    {
      printf '#!/usr/bin/env bash\nrm -f out/report.xml\n'
      [ -z "${2:-}" ] || printf 'mkdir -p out\ncat > out/report.xml <<'"'"'XML'"'"'\n%s\nXML\n' "$2"
      printf 'exit %s\n' "$1"
    } > "$JUNIT_STUB"
  }
  # run_junit_case ARGS... : run the toolchain under the junit profile on the JUnit fixture; sets OUT_JSON and OUTCOME ("exit:test status").
  run_junit_case() {
    OUT_JSON=$("$RT" --cwd "$JUNIT_REPO" --work-type junit "$@" 2>/dev/null)
    OUTCOME="$?:$(jq -r '.results[] | select(.key == "test") | .status' <<<"$OUT_JSON" 2>/dev/null)"
  }
  # test_detail JQ_PATH : JQ_PATH read from the test result of the last run_junit_case run, as compact JSON.
  test_detail() { jq -c ".results[] | select(.key == \"test\") | $1" <<<"$OUT_JSON" 2>/dev/null; }
  OUTCOME_SPEC_DIR=.workflow/specs/013-out

  junit_stub 0 "$(junit_report a_test b_test)"
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J1
  eq "JRN-004 every test passing is the pass outcome and exit 0" "$OUTCOME" 0:pass
  eq "JRN-004 the test result counts the tests the report holds" "$(test_detail .tests.ran)" 2
  junit_stub 0 "$(junit_report)"
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J2
  eq "JRN-004 a report with zero tests is the empty outcome and fails the run" "$OUTCOME" 1:empty
  junit_stub 137
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J3
  eq "JRN-004 exit 137 with no report is the interrupted outcome and fails the run" "$OUTCOME" 1:interrupted
  junit_stub 130 "$(junit_report a_test)"
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J3
  eq "JRN-004 an exit of 128 or more is interrupted even with a passing report" "$OUTCOME" 1:interrupted
  junit_stub 1 '<testsuites><testsuite name="suite"><testcase'
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J3
  eq "JRN-004 a report cut off mid-write is the interrupted outcome" "$OUTCOME" 1:interrupted
  junit_stub 1 "$(junit_report a_test b_test:fail)"
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id gate-3.9-w1 --exclude-unfinished
  eq "JRN-004 failures only in an unfinished task's tests are the expected outcome and exit 0" "$OUTCOME" 0:expected
  eq "JRN-004 the expected outcome lists the unfinished task's failing test ids" "$(test_detail .tests.expected)" '["suite.b_test"]'
  junit_stub 1 "$(junit_report b_test:fail d_test:fail)"
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id gate-3.9-w1 --exclude-unfinished
  eq "JRN-004 a new failure beside an unfinished task's failure is the fail outcome" "$OUTCOME" 1:fail
  setup_step "write the baseline list of spec 013-out" \
    bash -c 'mkdir -p "$1/artifacts/baseline" && printf "suite.c_test\n" > "$1/artifacts/baseline/test-failures.txt"' _ "$JUNIT_REPO/$OUTCOME_SPEC_DIR"
  junit_stub 1 "$(junit_report a_test c_test:fail)"
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J5
  eq "JRN-004 failures only in baseline ids are the baseline outcome and exit 0" "$OUTCOME" 0:baseline
  eq "JRN-004 the baseline outcome lists the baseline failures" "$(test_detail .tests.baseline)" '["suite.c_test"]'
  junit_stub 1 "$(junit_report b_test:fail c_test:fail)"
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id gate-3.9-w1 --exclude-unfinished
  eq "JRN-004 failures split between an unfinished task and the baseline are the baseline outcome" "$OUTCOME" 0:baseline
  junit_stub 1 "$(junit_report a_test d_test:fail)"
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J6
  eq "JRN-004 a failure that is neither expected nor baseline is the fail outcome and exit 1" "$OUTCOME" 1:fail
  eq "JRN-004 the fail outcome lists the new failure" "$(test_detail '.tests.failed | index("suite.d_test") != null')" true

  junit_stub 1
  out=$("$RT" --cwd "$JUNIT_REPO" --work-type noreport --spec-dir "$OUTCOME_SPEC_DIR" --task-id gate-noreport --exclude-unfinished 2>"$T/noreport.err"); rc=$?
  eq "JRN-005 with no test_report and unfinished tasks excluded, a failing test exits 1 with the fail outcome" \
    "$rc:$(jq -r '.results[] | select(.key == "test") | .status' <<<"$out")" 1:fail
  check "JRN-005 neither the record nor stderr mentions unscoped" \
    '! grep -q unscoped <<<"$out" && ! grep -q unscoped "$T/noreport.err" && ! grep -q unscoped "$JUNIT_REPO/$OUTCOME_SPEC_DIR/artifacts/gate-noreport/toolchain.json"' \
    "$out $(cat "$T/noreport.err")"
  # shellcheck disable=SC2034  # read inside the eval'd check strings below
  rt_help=$("$RT" -h)
  check "JRN-005 the run-toolchain.sh header no longer mentions unscoped" '! grep -q unscoped <<<"$rt_help"'
  check "JRN-005 the run-toolchain.sh header documents the test_report and reuse_inert profile keys" \
    'grep -q test_report <<<"$rt_help" && grep -q reuse_inert <<<"$rt_help"'

  BASELINE_LIST=$JUNIT_REPO/.workflow/specs/014-base/artifacts/baseline/test-failures.txt
  junit_stub 1 "$(junit_report ok_test base_test:fail)"
  "$RT" --cwd "$JUNIT_REPO" --work-type junit --spec-dir .workflow/specs/014-base --task-id baseline >/dev/null 2>&1
  eq "JRN-006 the baseline capture lists the test failing at the base" "$(cat "$BASELINE_LIST" 2>/dev/null)" suite.base_test
  run_junit_case --spec-dir .workflow/specs/014-base --task-id gate-3.9-w1 --exclude-unfinished
  eq "JRN-006 a gate where only that test fails passes with the baseline outcome" "$OUTCOME" 0:baseline
  check "JRN-006 the gate's digest names the baseline failure" 'jq -e ".digest | contains(\"suite.base_test\")" <<<"$OUT_JSON" >/dev/null' "$OUT_JSON"

  PHASE1_SPEC_DIR=.workflow/specs/016-phase1
  PHASE1_LIST=$JUNIT_REPO/$PHASE1_SPEC_DIR/artifacts/baseline/test-failures.txt
  setup_step "create the task records of spec 016-phase1" bash -c 'mkdir -p "$1" && printf -- "---\ntasks:\n  - {id: T1, status: done, work_type: junit, tests: [suite.done_test]}\n  - {id: T2, status: pending, work_type: junit, tests: [suite.own_test]}\n  - {id: T3, status: pending, work_type: junit, tests: [suite.other_test]}\n---\n" > "$1/tasks.md"' \
    _ "$JUNIT_REPO/$PHASE1_SPEC_DIR"
  setup_step "record the done task's head commit in its result file" \
    bash -c 'mkdir -p "$1/artifacts/T1" && printf "head_commit: \"%s\"\n" "$2" > "$1/artifacts/T1/implementation.yaml"' \
    _ "$JUNIT_REPO/$PHASE1_SPEC_DIR" "$(git -C "$JUNIT_REPO" rev-parse HEAD)"
  junit_stub 1 "$(junit_report done_test:fail own_test:fail other_test:fail base_test:fail)"
  "$RT" --cwd "$JUNIT_REPO" --work-type junit --spec-dir "$PHASE1_SPEC_DIR" --task-id baseline >/dev/null 2>&1
  eq "JRN-006 the baseline capture leaves out failing tests that a task's tests selector names" "$(cat "$PHASE1_LIST" 2>/dev/null)" suite.base_test
  setup_step "list the Phase 1 tests of spec 016-phase1 in its baseline list" \
    bash -c 'printf "suite.done_test\nsuite.own_test\nsuite.other_test\nsuite.base_test\n" > "$1"' _ "$PHASE1_LIST"
  junit_stub 1 "$(junit_report own_test:fail)"
  run_junit_case --spec-dir "$PHASE1_SPEC_DIR" --task-id T2
  eq "JRN-004 a task's own still-red Phase 1 test fails its run even when the baseline list names it" "$OUTCOME" 1:fail
  junit_stub 1 "$(junit_report done_test:fail)"
  run_junit_case --spec-dir "$PHASE1_SPEC_DIR" --task-id gate-3.9-w2 --exclude-unfinished
  eq "JRN-004 a done task's red Phase 1 test fails the gate even when the baseline list names it" "$OUTCOME" 1:fail
  junit_stub 1 "$(junit_report other_test:fail base_test:fail)"
  run_junit_case --spec-dir "$PHASE1_SPEC_DIR" --task-id T2
  eq "JRN-004 an unfinished task's red test is expected and an untasked listed test is baseline in another task's run" \
    "$OUTCOME:$(test_detail '[.tests.expected, .tests.baseline]')" '0:baseline:[["suite.other_test"],["suite.base_test"]]'

  echo "== edge cases: a report the run cannot trust, a baseline run without a report, and placeholders in the descriptive keys"
  junit_stub 0
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J7
  eq "an exit of 0 that leaves no report at the test_report path is interrupted, so a wrong path fails visibly" "$OUTCOME" 1:interrupted
  junit_stub 0 '<testsuites><testsuite name="suite"><testcase classname="suite" name="skipped_test"><skipped/></testcase></testsuite></testsuites>'
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J8
  eq "a report whose only test was skipped is the empty outcome" "$OUTCOME" 1:empty
  junit_stub 1 "$(junit_report a_test)"
  run_junit_case --spec-dir "$OUTCOME_SPEC_DIR" --task-id J9
  eq "a nonzero exit with no failing test in the report is the fail outcome" "$OUTCOME" 1:fail
  NOREPORT_BASELINE=$JUNIT_REPO/.workflow/specs/015-noreport/artifacts/baseline/test-failures.txt
  junit_stub 1
  "$RT" --cwd "$JUNIT_REPO" --work-type noreport --spec-dir .workflow/specs/015-noreport --task-id baseline >/dev/null 2>&1
  check "a baseline run without test_report writes a single # line naming the missing key instead of test ids" \
    '[ "$(grep -c . "$NOREPORT_BASELINE")" = 1 ] && grep -q "^# .*test_report" "$NOREPORT_BASELINE"' "$(cat "$NOREPORT_BASELINE" 2>/dev/null)"
  printf '## Toolchain\n```yaml\ntest: "true"\ntest_report: "TODO: the JUnit report path"\n```\n' > "$JUNIT_REPO/.workflow/profiles/todo-report.md"
  printf '## Toolchain\n```yaml\ntest: "true"\nreuse_inert: ["docs/**", "TODO: the paths no test reads"]\n```\n' > "$JUNIT_REPO/.workflow/profiles/todo-inert.md"
  out=$("$RT" --cwd "$JUNIT_REPO" --work-type todo-report --spec-dir "$OUTCOME_SPEC_DIR" --task-id TD3 2>&1); rc=$?
  check "a test_report still set to a TODO: placeholder is refused with exit 2, naming the key, before anything runs" \
    '[ $rc -eq 2 ] && grep -qF "key '"'"'test_report'"'"'" <<<"$out" && [ ! -e "$JUNIT_REPO/$OUTCOME_SPEC_DIR/artifacts/TD3" ]' "rc=$rc $out"
  out=$("$RT" --cwd "$JUNIT_REPO" --work-type todo-inert --spec-dir "$OUTCOME_SPEC_DIR" --task-id TD4 2>&1); rc=$?
  check "a reuse_inert list holding a TODO: placeholder is refused with exit 2, naming the key" \
    '[ $rc -eq 2 ] && grep -qF "key '"'"'reuse_inert'"'"'" <<<"$out"' "rc=$rc $out"
  out=$("$RT" --cwd "$JUNIT_REPO" --work-type todo-report --spec-dir "$OUTCOME_SPEC_DIR" --task-id TD5 --skip test 2>&1); rc=$?
  eq "a test_report placeholder is not refused when the test key is skipped" "$rc" 0

  echo "== a run stopped by a signal leaves no passing record behind"
  SIG_JSON=$JUNIT_REPO/$OUTCOME_SPEC_DIR/artifacts/SIG/toolchain.json
  SLOW_STARTED=$T/slow-started
  SLOW_PID=$T/slow-pid
  junit_stub 0 "$(junit_report a_test)"
  "$RT" --cwd "$JUNIT_REPO" --work-type junit --spec-dir "$OUTCOME_SPEC_DIR" --task-id SIG >/dev/null 2>&1
  eq "the run before the signal leaves a passing record" "$(jq -r .status "$SIG_JSON" 2>/dev/null)" pass
  cat > "$JUNIT_STUB" <<STUB
#!/usr/bin/env bash
sleep 5 &
echo \$! > '$SLOW_PID'
touch '$SLOW_STARTED'
wait
STUB
  # wait_for_path PATH : true once PATH exists, false after about 30 seconds without it (a loaded machine is slow to start the run).
  wait_for_path() {
    local tries=0
    while [ ! -e "$1" ]; do
      [ "$tries" -lt 300 ] || return 1
      sleep 0.1
      tries=$((tries + 1))
    done
  }
  "$RT" --cwd "$JUNIT_REPO" --work-type junit --spec-dir "$OUTCOME_SPEC_DIR" --task-id SIG >/dev/null 2>&1 &
  rt_pid=$!
  if ! wait_for_path "$SLOW_STARTED"; then
    kill -KILL "$rt_pid" 2>/dev/null
    echo "setup failed: the slow test command did not start within 30 seconds"
    exit 2
  fi
  kill -TERM "$rt_pid" 2>/dev/null
  # A run that ignores TERM is killed after 20 seconds, so the suite never hangs on it.
  tries=0
  while kill -0 "$rt_pid" 2>/dev/null && [ "$tries" -lt 200 ]; do
    sleep 0.1
    tries=$((tries + 1))
  done
  kill -KILL "$rt_pid" 2>/dev/null
  wait "$rt_pid"
  sig_rc=$?
  check "a run stopped by TERM exits non-zero" '[ "$sig_rc" -ne 0 ]' "rc=$sig_rc"
  check "a run stopped by TERM leaves no passing toolchain.json beside its partial toolchain.txt" \
    '[ ! -f "$SIG_JSON" ] || [ "$(jq -r .status "$SIG_JSON" 2>/dev/null)" != pass ]' "$(cat "$SIG_JSON" 2>/dev/null)"
  [ ! -s "$SLOW_PID" ] || kill "$(cat "$SLOW_PID")" 2>/dev/null
}
# done_task_merge : run the done-task scenarios in a fixture repository and check which of their failing tests the toolchain expects or fails.
done_task_merge() {
  echo "== a done task's Phase 1 tests stay excluded until the tested checkout holds its head commit"
  DM=$T/done-merge
  DM_STUB=$T/done-merge-stub.sh
  DM_SPEC=.workflow/specs/017-dm
  setup_step "create the done-task fixture repository $DM" git_init_repo "$DM"
  setup_step "create the done-task fixture folders" mkdir -p "$DM/.workflow/profiles" "$DM/$DM_SPEC"
  cat > "$DM/.workflow/profiles/dm.md" <<P
## Toolchain
\`\`\`yaml
test: "bash '$DM_STUB'"
test_report: "out/report.xml"
\`\`\`
P
  printf 'out/\n' > "$DM/.gitignore"
  cat > "$DM/$DM_SPEC/tasks.md" <<'TASKS'
---
tasks:
  - {id: T1, status: done, work_type: dm, tests: [suite.t1_test]}
  - {id: T2, status: in-progress, work_type: dm, tests: [suite.t2_test]}
  - {id: T3, status: done, work_type: dm, tests: [suite.t3_test]}
  - {id: T4, status: done, work_type: dm, tests: [suite.t4_test]}
  - {id: T5, status: done, work_type: dm, tests: [suite.t5_test]}
---
TASKS
  setup_step "commit the done-task fixture" git_commit_all "$DM" init
  setup_step "keep the agent worktree folder out of git in $DM" exclude_from_git "$DM" '.workflow/.worktrees/'
  setup_step "check out the spec branch spec/017-dm" git -C "$DM" checkout -q -b spec/017-dm
  DM_T2=$DM/.workflow/.worktrees/s017_t2
  setup_step "cut T2's worktree before T1 is merged" git -C "$DM" worktree add -q "$DM_T2" -b task/017-dm/T2 spec/017-dm
  setup_step "branch T1 off the spec branch" git -C "$DM" branch -q task/017-dm/T1 spec/017-dm
  DM_T1=$DM/.workflow/.worktrees/s017_t1
  setup_step "add T1's worktree" git -C "$DM" worktree add -q "$DM_T1" task/017-dm/T1
  printf 'T1 work\n' > "$DM_T1/t1.txt"
  setup_step "commit T1's work" git_commit_all "$DM_T1" "T1 work"
  T1_HEAD=$(git -C "$DM_T1" rev-parse HEAD)
  setup_step "remove T1's worktree" git -C "$DM" worktree remove "$DM_T1"
  setup_step "merge T1 into the spec branch" git -C "$DM" merge -q --no-ff -m "Merge T1" task/017-dm/T1
  # write_result_file TASK_ID BODY : write BODY as TASK_ID's result file in the spec checkout, where the implementer leaves it.
  write_result_file() { mkdir -p "$DM/$DM_SPEC/artifacts/$1" && printf '%s\n' "$2" > "$DM/$DM_SPEC/artifacts/$1/implementation.yaml"; }
  setup_step "record T1's head commit in its result file" write_result_file T1 "status: done
head_commit: \"$T1_HEAD\""
  setup_step "record a head commit the repository does not hold for T4" write_result_file T4 'status: done
head_commit: "0123456789abcdef0123456789abcdef01234567"'
  setup_step "write a result file with no head commit for T5" write_result_file T5 'status: done'

  # dm_stub FAILING_TEST... : make the test command write a JUnit report in which every suite.t<n>_test runs and each
  # FAILING_TEST fails, and exit 1 when any test fails.
  dm_stub() {
    local name testcases="" failing=" $* "
    for name in t1_test t2_test t3_test t4_test t5_test; do
      case "$failing" in
        *" $name "*) testcases+="<testcase classname=\"suite\" name=\"$name\"><failure message=\"boom\">boom</failure></testcase>" ;;
        *) testcases+="<testcase classname=\"suite\" name=\"$name\"/>" ;;
      esac
    done
    {
      printf '#!/usr/bin/env bash\nmkdir -p out\ncat > out/report.xml <<'"'"'XML'"'"'\n'
      printf '<testsuites><testsuite name="suite">%s</testsuite></testsuites>\nXML\n' "$testcases"
      printf 'exit %s\n' "$(( $# > 0 ))"
    } > "$DM_STUB"
  }
  # run_dm ARGS... : run the toolchain on spec 017-dm under the dm profile; sets DM_JSON and DM_OUTCOME ("exit:test status").
  run_dm() {
    DM_JSON=$("$RT" --spec-dir "$DM_SPEC" --work-type dm "$@" 2>/dev/null)
    DM_OUTCOME="$?:$(jq -r '.results[] | select(.key == "test") | .status' <<<"$DM_JSON" 2>/dev/null)"
  }
  # dm_detail JQ_PATH : JQ_PATH read from the test result of the last run_dm run, as compact JSON.
  dm_detail() { jq -c ".results[] | select(.key == \"test\") | $1" <<<"$DM_JSON" 2>/dev/null; }

  dm_stub t1_test
  run_dm --task-id T2 --cwd "$DM_T2"
  eq "a done task's failing test is expected in a sibling worktree cut before its merge" "$DM_OUTCOME" 0:expected
  eq "the sibling worktree's run lists the done task's failing test as expected" "$(dm_detail .tests.expected)" '["suite.t1_test"]'
  eq "the sibling worktree's selection excludes the unmerged done task's selector" \
    "$(jq -c '.selection.excluded | index("suite.t1_test") != null' <<<"$DM_JSON")" true

  setup_step "merge the spec branch into T2's branch" git -C "$DM_T2" merge -q --no-edit spec/017-dm
  run_dm --task-id T2 --cwd "$DM_T2"
  eq "once the sibling branch holds the done task's merge, its failing test fails the run" "$DM_OUTCOME" 1:fail
  eq "the merged sibling's run counts the done task's failing test as failed" "$(dm_detail .tests.failed)" '["suite.t1_test"]'

  dm_stub t3_test t4_test t5_test
  run_dm --task-id T2 --cwd "$DM_T2"
  eq "done tasks with no result file, an unknown head commit or no head commit keep their failing tests expected" \
    "$DM_OUTCOME:$(dm_detail .tests.expected)" '0:expected:["suite.t3_test","suite.t4_test","suite.t5_test"]'

  dm_stub t1_test
  run_dm --task-id gate-3.9-w1 --cwd "$DM" --exclude-unfinished
  eq "the spec checkout's gate runs a merged done task's tests, so its failing test fails the gate" "$DM_OUTCOME" 1:fail
  eq "the gate excludes the unfinished task and the done tasks with no usable head commit, not the merged one" \
    "$(jq -c '.selection.excluded' <<<"$DM_JSON")" '["suite.t2_test","suite.t3_test","suite.t4_test","suite.t5_test"]'

  setup_step "write a result file yq cannot parse for T3" write_result_file T3 'head_commit: ['
  dm_stub t3_test
  dm_err=$("$RT" --spec-dir "$DM_SPEC" --work-type dm --task-id gate-3.9-w2 --cwd "$DM" --exclude-unfinished 2>&1 >/dev/null); rc=$?
  check "a done task's unreadable result file stops the gate with exit 2, naming the file, instead of excluding its tests" \
    '[ $rc -eq 2 ] && grep -qF "artifacts/T3/implementation.yaml" <<<"$dm_err"' "rc=$rc $dm_err"
}

sections_run main_repo nocode_reuse changed_files services selection_reuse junit_outcomes done_task_merge

# The modules that read `tree` describe it as the script builds it: rules.md and the profiles count, so a 5.3 edit to them re-runs.
# shellcheck disable=SC2034  # read inside the eval'd check strings below
FW="$AGENTS_SRC/skills/feature-workflow/modules"
check docs-gates-tree-counts-rules-and-profiles \
  'grep -F "toolchain.json\` records \`tree\`" "$FW/implementation-gates.md" | grep -qF "\`rules.md\` and the profiles stay in"'
# 5.4 runs before the 5.3 edits, so its description names only the workflow-data commits as leaving the tree unchanged.
check docs-sign-off-tree-ignores-workflow-data 'grep -F -B 3 -- "--task-id sign-off-5.4" "$FW/sign-off.md" | grep -qF "(workflow-data commits do not change it)"'

shellcheck_files "shellcheck: run-toolchain.sh" "$RT"
finish
