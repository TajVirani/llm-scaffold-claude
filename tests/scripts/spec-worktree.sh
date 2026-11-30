#!/usr/bin/env bash
# Suite: spec-worktree.sh (feature-workflow/scripts) and two specs running side by side in one clone, each in its own spec worktree
#   with a task worktree nested inside it.
# Covers: create carries the draft spec folder and discovery's other workflow data (a glossary edit) onto the spec branch's first
#   commit, leaves the main checkout on main with nothing of that spec behind, moves .step into the worktree and prints the worktree
#   and the baseline; a second spec created while the first runs; next-spec-number.sh, the 0.1.1 call, counts both from a spec worktree; status-transition.sh, run-toolchain.sh, the implementation
#   brief's result-file path (its spec checkout taken from the worktree path), commit-workflow-data.sh, check-merge-artifacts.sh
#   and check-write.sh, each run from a spec worktree or its task worktree, read and write that spec's .step, artifacts and branch
#   only; session-start-resume.sh lists both specs from the main checkout and from a spec worktree, naming where each runs, and so does the router's
#   own listing (Find the state) from a spec worktree; the sign-off local merge run from a spec worktree lands on main in the main checkout; remove refuses an unmerged branch, a branch the main checkout's HEAD lacks and a nested
#   agent worktree, then removes the worktree and deletes the merged branch; create refusals (mid-merge, from another spec's
#   worktree, a checkout on the spec branch, no spec.md, usage) and a repeat create that changes nothing. JRN-002: with no setup
#   command and no copy list, create and worktree-setup.sh agent copy nothing and leave git status empty. JRN-006: a failing
#   worktree_setup makes create exit 1 with its message on stderr and the worktree registered, and create again once it is fixed
#   sets the worktree up. JRN-005: remove runs services_down in the spec worktree with its isolation values, and a failing one is
#   reported without stopping the removal, while a spec worktree with an untracked file is refused before services_down runs. The fixture's .gitignore is the block install.sh writes; shellcheck.
# shellcheck disable=SC2016  # check expressions are single-quoted and eval'd on purpose
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
# shellcheck source=../fixtures/result-briefs.sh
source "$TESTS_DIR/fixtures/result-briefs.sh"
preflight

new_workdir
P=$WORK/proj
make_fixture_repo "$P"
S=.agents/skills/feature-workflow/scripts
SW() { (cd "$P" && bash "$S/spec-worktree.sh" "$@"); }
# script NAME ARGS... : run a feature-workflow script from the main checkout's copy.
script() { local name=$1; shift; bash "$P/$S/$name" "$@"; }
step_of() { sed -n 's/^step: "\(.*\)"$/\1/p' "$1"; }

# The workflow block install.sh writes, a profile with a trivial toolchain and a committed glossary.
install_gitignore_lines >"$P/.gitignore"
mkdir -p "$P/.workflow/profiles" "$P/src"
printf '# Profile: shell\n## Toolchain\n\n```yaml\nlint: "true"\ntypecheck: ""\nformat: ""\nboundary: ""\ntest: "true"\n```\n' \
  >"$P/.workflow/profiles/shell.md"
printf '# Glossary\n' >"$P/.workflow/GLOSSARY.md"
echo 'code' >"$P/src/app.sh"
git_commit_all "$P" "fixture: project"
MAIN_HEAD=$(git -C "$P" rev-parse HEAD)
# A gitignored .env in the main checkout that a project with no copy list must not see copied anywhere.
echo '.env' >>"$P/.git/info/exclude"
echo 'SECRET=main' >"$P/.env"

# draft_spec NNN-SLUG STEP : a spec folder discovery left uncommitted in the main checkout, its .step at STEP.
draft_spec() {
  local d=.workflow/specs/$1
  mkdir -p "$P/$d"
  cp "$P/.agents/skills/feature-workflow/assets/spec.md" "$P/$d/spec.md"
  printf -- '---\ntasks:\n  - id: T1\n    title: "t"\n    status: pending\n    branch: task/%s/T01-a\n    work_type: shell\n---\n' "$1" \
    >"$P/$d/tasks.md"
  script status-transition.sh step "$d" "$2" --cwd "$P" >/dev/null 2>&1
}

echo "== create: spec 001-alpha leaves the main checkout"
draft_spec 001-alpha 1.1
echo 'alpha: a term' >>"$P/.workflow/GLOSSARY.md"
draft_spec 002-beta 0.3.20
out=$(SW create .workflow/specs/001-alpha 2>&1); rc=$?
WA=$P/.workflow/.spec-worktrees/001-alpha
eq "create exits 0" "$rc" 0
eq "create prints the worktree" "$(sed -n 's/^worktree //p' <<<"$out")" "$WA"
eq "the baseline is the spec branch's first commit" "$(sed -n 's/^baseline //p' <<<"$out")" "$(git -C "$P" rev-parse spec/001-alpha)"
eq "the spec worktree is on spec/001-alpha" "$(git -C "$WA" branch --show-current)" spec/001-alpha
eq "the main checkout stays on main" "$(git -C "$P" branch --show-current)" main
eq "main's tip is unchanged" "$(git -C "$P" rev-parse HEAD)" "$MAIN_HEAD"
eq "the spec branch forks from main" "$(git -C "$P" rev-parse spec/001-alpha^)" "$MAIN_HEAD"
files=$(git -C "$P" show --name-only --format= spec/001-alpha)
check "the first commit holds the spec folder and the glossary edit" \
  'grep -qx .workflow/specs/001-alpha/spec.md <<<"$files" && grep -qx .workflow/GLOSSARY.md <<<"$files"' "$files"
check "the first commit leaves out .step and the other spec's draft" '! grep -q -e "\.step$" -e 002-beta <<<"$files"' "$files"
check "the spec folder is gone from the main checkout" '[ ! -e "$P/.workflow/specs/001-alpha" ]'
eq "the glossary edit moved with the spec" "$(git -C "$P" status --porcelain -- .workflow/GLOSSARY.md)" ""
eq ".step moved into the spec worktree" "$(step_of "$WA/.workflow/specs/001-alpha/.step")" 1.1
eq "the other spec's draft stays in the main checkout, untouched" "$(step_of "$P/.workflow/specs/002-beta/.step")" 0.3.20
out=$(SW create .workflow/specs/001-alpha 2>&1); rc=$?
check "a repeat create changes nothing and prints the same worktree" '[ $rc -eq 0 ] && grep -qx "worktree $WA" <<<"$out"' "rc=$rc $out"
out=$(cd "$WA" && bash "$S/spec-worktree.sh" create .workflow/specs/001-alpha 2>&1); rc=$?
check "a repeat create from inside the spec worktree prints it too" \
  '[ $rc -eq 0 ] && grep -qx "worktree $WA" <<<"$out" && [ "$(step_of "$WA/.workflow/specs/001-alpha/.step")" = 1.1 ]' "rc=$rc $out"

echo "== JRN-002: a project that declares no setup command and no copy list"
check "JRN-002 create copied no file into the spec worktree" '[ ! -e "$WA/.env" ]'
eq "JRN-002 the spec worktree holds no untracked file git does not ignore" "$(git -C "$WA" status --short 2>&1)" ""
PLAIN=$WA/.workflow/.worktrees/s001_plain
out=$(cd "$WA" && bash "$S/worktree-setup.sh" agent s001_plain task/001-alpha/plain 2>/dev/null); rc=$?
eq "JRN-002 worktree-setup.sh agent prints only the new worktree" "$rc:$out" "0:worktree $PLAIN"
check "JRN-002 the agent worktree holds no copied file and nothing git would list" \
  '[ -d "$PLAIN" ] && [ ! -e "$PLAIN/.env" ] && [ -z "$(git -C "$PLAIN" status --short 2>&1)" ]'
(cd "$WA" && bash "$S/worktree-setup.sh" remove s001_plain) >/dev/null 2>&1
git -C "$P" branch -q -D task/001-alpha/plain 2>/dev/null

echo "== create: spec 002-beta beside it"
out=$(SW create .workflow/specs/002-beta 2>&1); rc=$?
WB=$P/.workflow/.spec-worktrees/002-beta
eq "the second create exits 0" "$rc" 0
eq "spec/002-beta forks from main, not from the other spec" "$(git -C "$P" rev-parse spec/002-beta^)" "$MAIN_HEAD"
eq "the main checkout is clean once both specs moved out" "$(git -C "$P" status --porcelain)" ""
check "spec 002-beta's worktree holds no copy of spec 001-alpha" '[ ! -e "$WB/.workflow/specs/001-alpha" ]'
# Sign-off 5.9 seeds the next spec from inside a spec worktree, so the 0.1.1 numbering must count every spec from there too.
eq "next-spec-number.sh from the main checkout gives 00003" "$(script next-spec-number.sh --cwd "$P" 2>&1)" 00003
eq "next-spec-number.sh from spec 001's worktree also gives 00003" "$(script next-spec-number.sh --cwd "$WA" 2>&1)" 00003

echo "== each spec's task worktree nests in its spec worktree"
TA=$WA/.workflow/.worktrees/s001_t1
TB=$WB/.workflow/.worktrees/s002_t1
git -C "$WA" worktree add -q "$TA" -b task/001-alpha/T01-a spec/001-alpha
git -C "$WB" worktree add -q "$TB" -b task/002-beta/T01-a spec/002-beta
script status-transition.sh step .workflow/specs/001-alpha 3.4 --cwd "$TA" >/dev/null 2>&1
script status-transition.sh step .workflow/specs/002-beta 3.3 --cwd "$WB" >/dev/null 2>&1
eq "a step set from 001's task worktree lands in 001's spec worktree" "$(step_of "$WA/.workflow/specs/001-alpha/.step")" 3.4
eq "a step set from 002's spec worktree lands there" "$(step_of "$WB/.workflow/specs/002-beta/.step")" 3.3
check "no .step in either task worktree or the main checkout" \
  '[ ! -e "$TA/.workflow/specs/001-alpha/.step" ] && [ ! -e "$TB/.workflow/specs/002-beta/.step" ] && [ -z "$(find "$P/.workflow/specs" -name .step)" ]'

echo "== evidence and result files land in the spec checkout"
for pair in "001-alpha|$TA|$WA" "002-beta|$TB|$WB"; do
  IFS='|' read -r spec task spec_wt <<<"$pair"
  script run-toolchain.sh --spec-dir ".workflow/specs/$spec" --task-id T1 --cwd "$task" --work-type shell >/dev/null 2>&1
  check "$spec: run-toolchain from the task worktree files toolchain.json in its spec worktree" \
    '[ -f "$spec_wt/.workflow/specs/$spec/artifacts/T1/toolchain.json" ] && [ ! -e "$task/.workflow/specs/$spec/artifacts" ]'
  # The brief's rule: the spec checkout is the agent worktree path less its last three parts.
  spec_checkout=$(cd "$task/../../.." && pwd -P)
  eq "$spec: the brief's spec-checkout rule names the spec worktree" "$spec_checkout" "$spec_wt"
  result=$(brief_result_path "$P/.agents/agents/implementation.md" implementation.yaml)
  result=${result//<spec checkout>/$spec_checkout}
  result=${result//<spec_dir>/.workflow/specs/$spec}
  result=${result//<task_id>/T1}
  eq "$spec: the brief's result-file path lies in its spec worktree" "$result" "$spec_wt/.workflow/specs/$spec/artifacts/T1/implementation.yaml"
done
check "no evidence reached the main checkout" '[ ! -e "$P/.workflow/specs/001-alpha" ] && [ ! -e "$P/.workflow/specs/002-beta" ]'
check "no evidence crossed between the specs" '[ ! -e "$WA/.workflow/specs/002-beta" ] && [ ! -e "$WB/.workflow/specs/001-alpha" ]'

echo "== the write guard reads the step of the spec checkout that holds the path"
out=$(script check-write.sh --cwd "$WA" --path "$WA/.workflow/specs/001-alpha/spec.md" 2>&1); rc=$?
check "spec.md of 001 at 001's step 3.4 -> denied" '[ $rc -eq 2 ]' "rc=$rc $out"
script status-transition.sh step .workflow/specs/001-alpha 3.1 --cwd "$WA" >/dev/null 2>&1
out=$(script check-write.sh --cwd "$TA" --path "$WA/.workflow/specs/001-alpha/spec.md" 2>&1); rc=$?
check "spec.md of 001 at 001's step 3.1, from its task worktree -> allowed" '[ $rc -eq 0 ]' "rc=$rc $out"
out=$(script check-write.sh --cwd "$WA" --path "$WB/.workflow/specs/002-beta/spec.md" 2>&1); rc=$?
check "spec.md of 002 at 002's step 3.3, from 001's worktree -> denied by 002's own step" '[ $rc -eq 2 ] && grep -q 3.3 <<<"$out"' "rc=$rc $out"

echo "== commits land on each spec's own branch"
echo 'alpha change' >"$TA/src/app.sh"
git -C "$TA" commit -qam "feat: alpha change"
check "the artifacts gate passes 001's task branch from the spec worktree" \
  'script check-merge-artifacts.sh --spec-dir .workflow/specs/001-alpha --rev task/001-alpha/T01-a --cwd "$WA" >/dev/null 2>&1'
git -C "$WA" merge -q --no-ff -m "Merge T1: t" task/001-alpha/T01-a
git -C "$WA" worktree remove "$TA"
git -C "$WA" branch -q -d task/001-alpha/T01-a
beta_tip=$(git -C "$P" rev-parse spec/002-beta)
out=$(script commit-workflow-data.sh .workflow/specs/001-alpha -m "Workflow data for 001-alpha" --cwd "$WA" 2>&1); rc=$?
check "commit-workflow-data from 001's spec worktree commits on spec/001-alpha" '[ $rc -eq 0 ] && [[ "$out" == committed* ]]' "rc=$rc $out"
files=$(git -C "$WA" show --name-only --format= HEAD)
check "001's commit holds its evidence and no .step" \
  'grep -q "^.workflow/specs/001-alpha/artifacts/T1/toolchain.json$" <<<"$files" && ! grep -q "\.step$" <<<"$files"' "$files"
eq "spec/002-beta did not move" "$(git -C "$P" rev-parse spec/002-beta)" "$beta_tip"
eq "main did not move" "$(git -C "$P" rev-parse main)" "$MAIN_HEAD"
out=$(script commit-workflow-data.sh .workflow/specs/002-beta -m "Workflow data for 002-beta" --cwd "$TB" 2>&1); rc=$?
check "commit-workflow-data from 002's task worktree commits on spec/002-beta" \
  '[ $rc -eq 0 ] && [ "$(git -C "$P" rev-parse spec/002-beta)" != "$beta_tip" ] && [ "$(git -C "$TB" rev-parse HEAD)" = "$beta_tip" ]' "rc=$rc $out"

echo "== the resume offer finds both specs"
offer() { jq -cn --arg c "$1" '{cwd:$c,hook_event_name:"SessionStart",source:"startup"}' |
  SECONDS=$SESSION_START_CLOCK bash "$P/.agents/hooks/session-start-resume.sh" | jq -r '.hookSpecificOutput.additionalContext'; }
out=$(offer "$P")
check "from the main checkout: 001 listed as running in its spec worktree, with its step" \
  'grep -q "^- .workflow/specs/001-alpha (runs in $WA; continue the session there): status draft; current step 3.1" <<<"$out"' "$out"
check "from the main checkout: 002 listed as running in its spec worktree" 'grep -q "^- .workflow/specs/002-beta (runs in $WB" <<<"$out"' "$out"
out=$(offer "$WA")
check "from 001's spec worktree: 001 listed without a move, 002 with its worktree" \
  'grep -q "^- .workflow/specs/001-alpha: status draft" <<<"$out" && grep -q "^- .workflow/specs/002-beta (runs in $WB" <<<"$out"' "$out"
# Without the hook (Codex), the router's own listing in Find the state must find both specs from a spec worktree too.
LIST=$(awk '!armed && index($0, "**No hook offered one**") { armed = 1; next }
  armed && !infence && /^[[:space:]]*```bash[[:space:]]*$/ { infence = 1; match($0, /^[[:space:]]*/); indent = RLENGTH; next }
  infence && /^[[:space:]]*```[[:space:]]*$/ { exit } infence { print substr($0, indent + 1) }' "$P/.agents/skills/feature-workflow/SKILL.md")
out=$(cd "$WA" && bash -c "$LIST" 2>/dev/null)
check "the router's listing from 001's spec worktree names both specs" \
  'grep -q "specs/001-alpha/spec.md" <<<"$out" && grep -q "specs/002-beta/spec.md" <<<"$out"' "$out"

echo "== sign-off: the local merge from a spec worktree, then remove"
out=$(SW remove .workflow/specs/002-beta 2>&1); rc=$?
check "remove refuses an unmerged spec branch, exit 1" '[ $rc -eq 1 ] && grep -q "not merged" <<<"$out"' "rc=$rc $out"
check "the refused remove kept the worktree and the branch" '[ -d "$WB" ] && git -C "$P" show-ref -q --verify refs/heads/spec/002-beta'
mkdir -p "$WB/.workflow/specs/done/002-beta"
printf '## What changed\n\nBeta.\n' >"$WB/.workflow/specs/done/002-beta/pr-body.md"
git -C "$WB" add -A .workflow/specs/done && git -C "$WB" commit -qm "chore(workflow): pr body"
BLOCK=$(awk '/^<!-- 5\.8 publish commands -->$/ { armed = 1; next } armed && /^```bash$/ { infence = 1; next }
  infence && /^```$/ { exit } infence { print }' "$P/.agents/skills/feature-workflow/modules/sign-off.md")
LOCAL=$(grep -v -e "gh pr create" -e "glab mr create" <<<"$BLOCK")
beta_tip=$(git -C "$P" rev-parse spec/002-beta)
(cd "$WB" && env GIT_EDITOR=true SPEC_DIR=.workflow/specs/done/002-beta SPEC_BRANCH=spec/002-beta MAIN=main \
  SUBJECT="feat(beta): ship beta" bash -c "$LOCAL") >"$WORK/publish.out" 2>&1
eq "the 5.8 local merge run from the spec worktree lands on main" "$(git -C "$P" rev-parse -q --verify 'main^2')" "$beta_tip"
eq "the main checkout's working tree carries the merge" "$(git -C "$P" status --porcelain)" ""
out=$(SW remove .workflow/specs/done/002-beta 2>&1); rc=$?
check "remove refuses while an agent worktree is registered inside, exit 1" '[ $rc -eq 1 ] && grep -q "$TB" <<<"$out"' "rc=$rc $out"
git -C "$WB" worktree remove "$TB"
git -C "$P" switch -q -c before-merge "$MAIN_HEAD"
out=$(SW remove .workflow/specs/done/002-beta 2>&1); rc=$?
check "remove refuses while the main checkout's HEAD lacks the merge (branch -d would refuse), exit 1" \
  '[ $rc -eq 1 ] && grep -q "switch the main checkout to main" <<<"$out"' "rc=$rc $out"
check "that refused remove kept the worktree and the branch" '[ -d "$WB" ] && git -C "$P" show-ref -q --verify refs/heads/spec/002-beta'
git -C "$P" switch -q main
git -C "$P" branch -q -d before-merge
out=$(SW remove .workflow/specs/done/002-beta 2>&1); rc=$?
check "remove of the merged spec exits 0, naming what it removed" \
  '[ $rc -eq 0 ] && grep -qx "removed worktree $WB" <<<"$out" && grep -qx "deleted branch spec/002-beta" <<<"$out"' "rc=$rc $out"
check "the spec worktree and branch are gone" '[ ! -e "$WB" ] && ! git -C "$P" show-ref -q --verify refs/heads/spec/002-beta'
check "spec 001 still runs in its worktree" '[ "$(step_of "$WA/.workflow/specs/001-alpha/.step")" = 3.1 ]'

echo "== create refusals"
draft_spec 003-gamma 1.1
git -C "$P" rev-parse HEAD >"$P/.git/MERGE_HEAD"
out=$(SW create .workflow/specs/003-gamma 2>&1); rc=$?
check "mid-merge -> exit 1, nothing created" '[ $rc -eq 1 ] && ! git -C "$P" show-ref -q --verify refs/heads/spec/003-gamma' "rc=$rc $out"
rm -f "$P/.git/MERGE_HEAD"
out=$(cd "$WA" && bash "$S/spec-worktree.sh" create .workflow/specs/003-gamma 2>&1); rc=$?
check "from another spec's worktree -> exit 1" '[ $rc -eq 1 ] && grep -q "another spec" <<<"$out"' "rc=$rc $out"
eq "the refusals left spec 003 in the main checkout" "$(step_of "$P/.workflow/specs/003-gamma/.step")" 1.1
git -C "$P" switch -q -c spec/004-delta
out=$(SW create .workflow/specs/004-delta 2>&1); rc=$?
check "a checkout already on the spec branch -> exit 1" '[ $rc -eq 1 ] && grep -q "runs in that checkout" <<<"$out"' "rc=$rc $out"
git -C "$P" switch -q main
git -C "$P" branch -q -d spec/004-delta
out=$(SW create .workflow/specs/009-none 2>&1); rc=$?
check "no spec.md -> exit 2" '[ $rc -eq 2 ] && grep -q "spec.md not found" <<<"$out"' "rc=$rc $out"
t "no mode -> exit 2" 2 bash "$P/$S/spec-worktree.sh" .workflow/specs/003-gamma --cwd "$P"
t "an unknown mode -> exit 2" 2 bash "$P/$S/spec-worktree.sh" move .workflow/specs/003-gamma --cwd "$P"
t "not a spec folder -> exit 2" 2 bash "$P/$S/spec-worktree.sh" create docs/x --cwd "$P"
t "outside git -> exit 2" 2 bash "$P/$S/spec-worktree.sh" create .workflow/specs/003-gamma --cwd "$WORK"

echo "== a project that declares a setup command and services_down"
Q=$WORK/settings
make_fixture_repo "$Q"
SETUP_LOG=$WORK/setup.log
DOWN_LOG=$WORK/down.log
# The commands read flag files outside the project, so a test fixes or breaks them without a commit on the spec branch.
SETUP_FIXED=$WORK/setup-fixed
DOWN_FAILS=$WORK/down-fails
cat >"$WORK/setup-cmd.sh" <<M
#!/usr/bin/env bash
if [ ! -e '$SETUP_FIXED' ]; then echo 'setup failed: the database image is missing' >&2; exit 3; fi
echo "setup \$(pwd -P) \${WF_SLOT:-unset} \${WF_INSTANCE:-unset}" >>'$SETUP_LOG'
echo 'setup stdout'
M
cat >"$WORK/down-cmd.sh" <<M
#!/usr/bin/env bash
echo "down \$(pwd -P) \${WF_SLOT:-unset} \${WF_INSTANCE:-unset}" >>'$DOWN_LOG'
if [ -e '$DOWN_FAILS' ]; then echo 'services_down failed: a container is busy' >&2; exit 4; fi
M
{ install_gitignore_lines; echo .env; } >"$Q/.gitignore"
echo .env >"$Q/.worktreeinclude"
mkdir -p "$Q/.workflow"
printf '## Workflow settings\n\n```yaml\nworktree_setup: "bash %s"\nservices_down: "bash %s"\n```\n' \
  "$WORK/setup-cmd.sh" "$WORK/down-cmd.sh" >"$Q/.workflow/rules.md"
git_commit_all "$Q" "fixture: settings"
echo 'SECRET=main' >"$Q/.env"
SQ() { (cd "$Q" && bash "$S/spec-worktree.sh" "$@"); }
# draft_in_q NNN-SLUG : a spec folder discovery left uncommitted in the settings project's main checkout.
draft_in_q() { mkdir -p "$Q/.workflow/specs/$1" && cp "$Q/$S/../assets/spec.md" "$Q/.workflow/specs/$1/spec.md"; }

echo "== JRN-006: a failing setup command, then fixed"
draft_in_q 005-eps
# shellcheck disable=SC2034  # read inside the eval'd check strings below
WE=$Q/.workflow/.spec-worktrees/005-eps
out=$(SQ create .workflow/specs/005-eps 2>"$WORK/create.err"); rc=$?
eq "JRN-006 create exits 1 when worktree_setup fails" "$rc" 1
check "JRN-006 the setup command's message is on stderr" 'grep -q "the database image is missing" "$WORK/create.err"' "$(cat "$WORK/create.err")"
check "JRN-006 stdout holds nothing but the worktree and baseline lines" \
  '! grep -qv -e "^worktree " -e "^baseline " <<<"$out"' "$out"
check "JRN-006 the spec worktree is registered, so create can finish it" 'git -C "$Q" worktree list --porcelain | grep -qxF "worktree $WE"'
touch "$SETUP_FIXED"
out=$(SQ create .workflow/specs/005-eps 2>&1); rc=$?
check "JRN-006 create again exits 0 and prints the worktree" '[ $rc -eq 0 ] && grep -qx "worktree $WE" <<<"$out"' "rc=$rc $out"
check "JRN-006 the setup command's stdout does not reach create's stdout" '! grep -q "setup stdout" <<<"$out"' "$out"
check "JRN-006 the second create set the worktree up" \
  'grep -qx "setup $WE 1 s005" "$SETUP_LOG" 2>/dev/null && [ -f "$WE/.env" ] && [ ! -L "$WE/.env" ]' "$(cat "$SETUP_LOG" 2>/dev/null)"

echo "== JRN-005: remove runs services_down in the spec worktree"
git -C "$Q" merge -q --no-ff -m "Merge spec/005-eps" spec/005-eps
echo 'left behind' >"$WE/untracked.txt"
out=$(SQ remove .workflow/specs/005-eps 2>&1); rc=$?
check "remove refuses a spec worktree with an untracked file before services_down runs" \
  '[ $rc -eq 1 ] && [ -d "$WE" ] && [ ! -s "$DOWN_LOG" ]' "rc=$rc $out $(cat "$DOWN_LOG" 2>/dev/null)"
rm -f "$WE/untracked.txt"
out=$(SQ remove .workflow/specs/005-eps 2>&1); rc=$?
check "JRN-005 remove exits 0 and removes the spec worktree" '[ $rc -eq 0 ] && grep -qx "removed worktree $WE" <<<"$out"' "rc=$rc $out"
check "JRN-005 remove ran services_down in the spec worktree with its isolation values" \
  'grep -qx "down $WE 1 s005" "$DOWN_LOG" 2>/dev/null' "$(cat "$DOWN_LOG" 2>/dev/null)"
draft_in_q 006-zeta
# shellcheck disable=SC2034  # read inside the eval'd check strings below
WZ=$Q/.workflow/.spec-worktrees/006-zeta
SQ create .workflow/specs/006-zeta >/dev/null 2>&1
git -C "$Q" merge -q --no-ff -m "Merge spec/006-zeta" spec/006-zeta
touch "$DOWN_FAILS"
out=$(SQ remove .workflow/specs/006-zeta 2>&1); rc=$?
check "JRN-005 a failing services_down is reported and the removal goes on" \
  '[ $rc -eq 0 ] && [ ! -e "$WZ" ] && grep -q "a container is busy" <<<"$out"' "rc=$rc $out"

shellcheck_files "shellcheck: spec-worktree.sh" "$AGENTS_SRC/skills/feature-workflow/scripts/spec-worktree.sh"
check "spec-worktree.sh is executable" '[ -x "$AGENTS_SRC/skills/feature-workflow/scripts/spec-worktree.sh" ]'
finish
