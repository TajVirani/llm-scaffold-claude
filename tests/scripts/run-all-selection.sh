#!/usr/bin/env bash
# Suite: tests/run-all.sh suite selection and parallel runs.
# Covers: --only-file and --exclude-file (repo-relative and label selectors, F minus G, empty or missing files),
#   --covering-file (a suite whose text names the changed file's basename as a whole word, a changed suite itself, a
#   markdown file selecting the lint suites, an uncovered file named on stderr and selecting nothing, the union with
#   --only-file, minus --exclude-file, an empty or missing file adding no constraint, --suite and a missing path exiting 2),
#   unknown selectors and --suite conflicts exiting 2, repeated --suite (only the named suites, in glob order; one
#   unknown name exits 2), -j validation, concurrent runs by default and serial with -j 1 (judged by whether the
#   suites' recorded run times overlap, never by elapsed time), output in glob order identical to a serial run apart
#   from timings, largest-file-first start order with glob-order output, -v printing full logs and ending with a
#   failures block only when a suite failed (a failed suite with no FAIL line shows its RESULT line), exit codes 0 / 1,
#   a suite reading stdin getting end of file rather than the caller's input, and INT, TERM or HUP sent mid-run
#   (exit 130, 143 or 129, the suite and its child sleep stopped, the results directory removed; the INT case is
#   skipped when this suite itself started with SIGINT ignored).
#   JRN-007 (spec 00022): --junit FILE writes a JUnit report yq parses, one testcase per suite run named by the suite's
#   repo-relative path (tests/hooks/NAME.sh), a failure element on each failing suite's testcase and none on a passing run;
#   a report path in a missing folder creates the folder and writes the same testcases; --junit without a path exits 2
#   and the usage header documents it. Also: an empty --junit path exits 2, a suite with no RESULT line gets a failure
#   element, failure text with markup and control characters still parses, and a report that cannot be written (its
#   folder would sit under a regular file) makes the run exit 2 and is named on stderr after the summary.
# The runner is copied into a fixture tree with stub suites, so this suite never runs the real harness.
# shellcheck disable=SC2016  # check expressions are single-quoted so check evaluates them
# shellcheck source=../lib/common.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
preflight

new_workdir
FIXTURE_TESTS=$WORK/repo/tests
mkdir -p "$FIXTURE_TESTS/lib" "$FIXTURE_TESTS/scripts" "$FIXTURE_TESTS/hooks" "$FIXTURE_TESTS/lint"
cp "$TESTS_DIR/run-all.sh" "$FIXTURE_TESTS/run-all.sh"
cp "$TESTS_DIR/lib/common.sh" "$FIXTURE_TESTS/lib/common.sh"
RUNNER=$FIXTURE_TESTS/run-all.sh
MARKERS=$WORK/markers
mkdir -p "$MARKERS"

# stub_suite PATH SLEEP_SECONDS PASSED FAILED : a suite that sleeps, then prints its checks and the result footer.
# It writes its start and end times in epoch seconds to MARKERS/<name>.start and .end, so a test can tell whether
# two suites ran at the same time without timing the whole run.
stub_suite() {
  local path=$1 pause=$2 passed=$3 failed=$4 name
  name=$(basename "$path" .sh)
  {
    printf '#!/usr/bin/env bash\n'
    printf 'date +%%s >"%s/%s.start"\n' "$MARKERS" "$name"
    printf 'sleep %s\n' "$pause"
    printf 'date +%%s >"%s/%s.end"\n' "$MARKERS" "$name"
    printf 'echo "ok   %s check"\n' "$name"
    [ "$failed" -eq 0 ] || printf 'echo "FAIL %s check"; echo "       %s detail"\n' "$name" "$name"
    printf 'echo "xfail %s known (reason)"\n' "$name"
    printf 'printf "\\nRESULT passed=%s failed=%s skipped=0 xfail=1\\n"\n' "$passed" "$failed"
    printf 'exit %s\n' "$failed"
  } >"$path"
}

stub_suite "$FIXTURE_TESTS/scripts/alpha.sh" 2 3 0
stub_suite "$FIXTURE_TESTS/scripts/beta.sh" 2 2 0
stub_suite "$FIXTURE_TESTS/hooks/gamma.sh" 0 1 1
stub_suite "$FIXTURE_TESTS/lint/delta.sh" 0 4 0

# run_all ARGS... : run the fixture runner; sets OUT (stdout and stderr) and RC.
run_all() {
  OUT=$(bash "$RUNNER" "$@" 2>&1)
  RC=$?
}

# summary_labels : the suite labels of the summary rows in OUT, space-separated, in printed order.
summary_labels() {
  printf '%s\n' "$OUT" | sed -nE 's/^(PASS|FAIL) +([a-z]+\/[a-z]+) .*/\2/p' | tr '\n' ' ' | sed 's/ $//'
}

# without_timings : OUT with the per-suite seconds column removed, so two runs can be compared.
without_timings() { printf '%s\n' "$OUT" | sed 's/ [0-9][0-9]*s$//'; }

selector_file() {
  local file=$WORK/$1
  shift
  printf '%s\n' "$@" >"$file"
  printf '%s' "$file"
}

# --only-file
only=$(selector_file only-two tests/scripts/beta.sh tests/lint/delta.sh)
run_all --only-file "$only"
eq "--only-file runs exactly the suites it names" "$(summary_labels)" "scripts/beta lint/delta"
eq "--only-file run of passing suites exits 0" "$RC" 0

only=$(selector_file only-label hooks/gamma)
run_all --only-file "$only"
eq "--only-file accepts a suite label" "$(summary_labels)" "hooks/gamma"

# --exclude-file
exclude=$(selector_file exclude-two tests/scripts/alpha.sh tests/scripts/beta.sh)
run_all --exclude-file "$exclude"
eq "--exclude-file runs every suite except those it names" "$(summary_labels)" "hooks/gamma lint/delta"
eq "a failing suite makes the run exit 1" "$RC" 1

empty=$(selector_file only-empty "")
run_all --only-file "$empty" --exclude-file "$exclude"
eq "an empty --only-file with --exclude-file runs every suite not excluded" "$(summary_labels)" "hooks/gamma lint/delta"

run_all --only-file "$WORK/no-such-file" --exclude-file "$exclude"
eq "a missing --only-file with --exclude-file runs every suite not excluded" "$(summary_labels)" "hooks/gamma lint/delta"

only=$(selector_file only-three tests/scripts/alpha.sh tests/hooks/gamma.sh tests/lint/delta.sh)
exclude=$(selector_file exclude-gamma tests/hooks/gamma.sh)
run_all --only-file "$only" --exclude-file "$exclude"
eq "--only-file and --exclude-file together run F minus G" "$(summary_labels)" "scripts/alpha lint/delta"

only=$(selector_file only-all-excluded tests/hooks/gamma.sh)
run_all --only-file "$only" --exclude-file "$exclude"
eq "a selection left empty by exclusion runs nothing and exits 0" "$RC" 0

# --covering-file: alpha names widget.sh and lib/common.sh in its text, the way a suite names the component it tests.
printf '# tests src/widget.sh; sources lib/common.sh\n' >>"$FIXTURE_TESTS/scripts/alpha.sh"
covering=$(selector_file covering-script src/widget.sh)
run_all --covering-file "$covering"
eq "--covering-file selects the suite whose text names the changed file's basename" "$(summary_labels)" "scripts/alpha"
eq "a covered run of a passing suite exits 0" "$RC" 0
covering=$(selector_file covering-word src/get.sh)
run_all --covering-file "$covering"
eq "the basename must match as a whole word" "$(summary_labels)" ""
check "the uncovered file is named on stderr" '[[ "$OUT" == *"run-all: no suite covers src/get.sh"* ]]' "$OUT"
eq "a covering file that covers nothing runs no suite and exits 0" "$RC" 0
covering=$(selector_file covering-md docs/notes.md)
run_all --covering-file "$covering"
eq "a changed markdown file selects the lint suites" "$(summary_labels)" "lint/delta"
covering=$(selector_file covering-suite ./tests/hooks/gamma.sh)
run_all --covering-file "$covering"
eq "a changed suite selects itself" "$(summary_labels)" "hooks/gamma"
covering=$(selector_file covering-lib tests/lib/common.sh)
run_all --covering-file "$covering"
eq "a changed lib selects every suite that names it" "$(summary_labels)" "scripts/alpha"
only=$(selector_file only-beta-for-covering tests/scripts/beta.sh)
covering=$(selector_file covering-union src/widget.sh docs/notes.md)
run_all --only-file "$only" --covering-file "$covering"
eq "--only-file and --covering-file select the union" "$(summary_labels)" "scripts/alpha scripts/beta lint/delta"
exclude=$(selector_file exclude-delta tests/lint/delta.sh)
run_all --only-file "$only" --covering-file "$covering" --exclude-file "$exclude"
eq "--exclude-file takes from the union" "$(summary_labels)" "scripts/alpha scripts/beta"
empty=$(selector_file covering-empty "")
run_all --covering-file "$empty" --exclude-file "$exclude"
eq "an empty --covering-file adds no constraint" "$(summary_labels)" "scripts/alpha scripts/beta hooks/gamma"
run_all --covering-file "$WORK/no-such-file" --only-file "$only"
eq "a missing --covering-file adds no constraint" "$(summary_labels)" "scripts/beta"
run_all --suite beta --covering-file "$covering"
eq "--suite with --covering-file exits 2" "$RC" 2
run_all --covering-file
eq "--covering-file without a path exits 2" "$RC" 2

# Unknown selectors and conflicting flags
only=$(selector_file only-unknown tests/scripts/beta.sh tests/scripts/omega.sh)
run_all --only-file "$only"
eq "an --only-file selector naming no suite exits 2" "$RC" 2
check "the unknown --only-file selector is named in the message" '[[ "$OUT" == *tests/scripts/omega.sh* ]]' "$OUT"

exclude=$(selector_file exclude-unknown tests/lint/omega.sh)
run_all --exclude-file "$exclude"
eq "an --exclude-file selector naming no suite exits 2" "$RC" 2
check "the unknown --exclude-file selector is named in the message" '[[ "$OUT" == *tests/lint/omega.sh* ]]' "$OUT"

only=$(selector_file only-beta tests/scripts/beta.sh)
run_all --suite beta --only-file "$only"
eq "--suite with --only-file exits 2" "$RC" 2
run_all --suite beta --exclude-file "$only"
eq "--suite with --exclude-file exits 2" "$RC" 2
run_all --only-file
eq "--only-file without a path exits 2" "$RC" 2

# Repeated --suite: the names are given out of glob order, by label and by basename.
run_all --suite lint/delta --suite alpha
eq "two --suite flags run both suites and only those, in glob order" "$(summary_labels)" "scripts/alpha lint/delta"
eq "a repeated --suite run of passing suites exits 0" "$RC" 0
run_all --suite alpha --suite omega --suite delta
eq "one unknown --suite name among several exits 2" "$RC" 2
check "the unknown --suite name is named in the message" '[[ "$OUT" == *"no suite named"*omega* ]]' "$OUT"
run_all --suite alpha --suite delta --only-file "$only"
eq "--suite twice with --only-file exits 2" "$RC" 2

# -j validation
for bad in 0 -1 two 1.5 ""; do
  run_all -j "$bad" --suite delta
  eq "-j '$bad' exits 2" "$RC" 2
done

# alpha_beta_overlap : print "overlap" when the recorded run times of alpha and beta overlap, else "apart", followed
# by the intervals so a failure shows them. Whole seconds are enough because each suite sleeps 2 seconds.
alpha_beta_overlap() {
  local a_start a_end b_start b_end verdict=apart
  a_start=$(cat "$MARKERS/alpha.start") a_end=$(cat "$MARKERS/alpha.end")
  b_start=$(cat "$MARKERS/beta.start") b_end=$(cat "$MARKERS/beta.end")
  if [ "$a_start" -lt "$b_end" ] && [ "$b_start" -lt "$a_end" ]; then verdict=overlap; fi
  printf '%s (alpha %s-%s, beta %s-%s)' "$verdict" "$a_start" "$a_end" "$b_start" "$b_end"
}

# Parallel and serial runs: alpha and beta each sleep 2 seconds. Concurrency is judged by whether their recorded
# run times overlap, not by how long the whole run took, so a loaded machine cannot fail these checks.
only=$(selector_file only-sleepers tests/scripts/alpha.sh tests/scripts/beta.sh tests/hooks/gamma.sh)
rm -f "$MARKERS"/*
run_all --only-file "$only"
parallel_out=$(without_timings)
intervals=$(alpha_beta_overlap)
check "with no -j, suites run concurrently" '[[ $intervals == overlap* ]]' "$intervals"

rm -f "$MARKERS"/*
run_all -j 1 --only-file "$only"
serial_out=$(without_timings)
intervals=$(alpha_beta_overlap)
check "-j 1 runs one suite at a time" '[[ $intervals == apart* ]]' "$intervals"

eq "a parallel run prints the same report as a serial run, apart from timings" "$parallel_out" "$serial_out"
expected_report='== scripts/alpha
xfail alpha known (reason)
== scripts/beta
xfail beta known (reason)
== hooks/gamma
FAIL gamma check
       gamma detail
xfail gamma known (reason)

== summary'
eq "suite output appears in glob order with failure and xfail detail" "${parallel_out:0:${#expected_report}}" "$expected_report"
check "the summary rows and totals follow in glob order" \
  '[[ "$parallel_out" == *"TOTAL passed=6 failed=1 skipped=0 xfail=3 (3 suites)
FAILED suites: hooks/gamma" ]]' "$parallel_out"
check "the default output has no failures block" '[[ "$parallel_out" != *"== failures"* ]]' "$parallel_out"

# -v prints each suite's full log in glob order.
only=$(selector_file only-verbose tests/hooks/gamma.sh tests/lint/delta.sh)
run_all -v --only-file "$only"
check "-v prints each suite's full log in glob order" \
  '[[ "$OUT" == "== hooks/gamma
ok   gamma check
FAIL gamma check"*"== lint/delta
ok   delta check
xfail delta known (reason)"* ]]' "$OUT"

# -v with a failed suite ends with a failures block: each failed suite's FAIL lines and their detail.
check "-v ends with a failures block holding the failed suite's FAIL line and detail" \
  '[[ "$OUT" == *"FAILED suites: hooks/gamma

== failures
-- hooks/gamma
FAIL gamma check
       gamma detail" ]]' "$OUT"
check "the failures block leaves out ok and xfail lines" \
  '[[ "${OUT##*== failures}" != *"ok   gamma"* && "${OUT##*== failures}" != *xfail* ]]' "$OUT"
eq "a failed -v run still exits 1" "$RC" 1

run_all -v --suite delta
check "-v with no failed suite prints no failures block" '[[ "$OUT" != *"== failures"* ]]' "$OUT"
eq "a passing -v run exits 0" "$RC" 0

# A suite that dies before its footer still fails and its log is shown.
printf '#!/usr/bin/env bash\necho "crashed early"\nexit 3\n' >"$FIXTURE_TESTS/lint/broken.sh"
only=$(selector_file only-broken tests/lint/broken.sh)
run_all --only-file "$only"
eq "a suite without a result footer makes the run exit 1" "$RC" 1
check "the log of a suite without a footer is printed indented" '[[ "$OUT" == *"   crashed early"* ]]' "$OUT"
run_all -v --only-file "$only"
check "-v lists a suite without a footer in the failures block with its log indented" \
  '[[ "$OUT" == *"== failures
-- lint/broken
   crashed early" ]]' "$OUT"

# A suite that prints its footer and exits non-zero without a FAIL line shows its RESULT line in the failures block.
printf '#!/usr/bin/env bash\necho "ok   quiet check"\nprintf "\\nRESULT passed=1 failed=0 skipped=0 xfail=0\\n"\nexit 1\n' \
  >"$FIXTURE_TESTS/lint/quiet.sh"
only=$(selector_file only-quiet tests/lint/quiet.sh)
run_all -v --only-file "$only"
check "-v shows the RESULT line of a failed suite that has no FAIL line" \
  '[[ "$OUT" == *"== failures
-- lint/quiet
       RESULT passed=1 failed=0 skipped=0 xfail=0" ]]' "$OUT"

# Start order: the larger suite starts first, but output stays in glob order. late.sh is padded so it is the
# larger file although its name sorts last; -j 1 makes the start order observable through a shared log.
starts=$WORK/start-order
for name in early late; do
  {
    printf '#!/usr/bin/env bash\n'
    printf 'echo %s >>"%s"\n' "$name" "$starts"
    printf 'printf "\\nRESULT passed=1 failed=0 skipped=0 xfail=0\\n"\n'
  } >"$FIXTURE_TESTS/lint/$name.sh"
done
for _ in 1 2 3 4 5 6 7 8; do printf '# padding so this stub is the larger file\n' >>"$FIXTURE_TESTS/lint/late.sh"; done
run_all -j 1 --suite lint/early --suite lint/late
eq "suites start largest file first" "$(tr '\n' ' ' <"$starts")" "late early "
eq "output stays in glob order when the start order differs" "$(summary_labels)" "lint/early lint/late"

# Suite stdin: a suite reading stdin must get end of file, never the caller's input, even when the runner's stdin is
# a pipe holding data. From a terminal such a read would stop the whole run.
{
  printf '#!/usr/bin/env bash\n'
  printf 'if IFS= read -r line; then printf "read %%s\\n" "$line"; else echo "end of file"; fi >"%s/reader.stdin"\n' \
    "$MARKERS"
  printf 'printf "\\nRESULT passed=1 failed=0 skipped=0 xfail=0\\n"\n'
} >"$FIXTURE_TESTS/lint/reader.sh"
OUT=$(printf 'caller input\n' | bash "$RUNNER" --suite lint/reader 2>&1)
eq "a suite reading stdin gets end of file while the runner's stdin is a pipe with data" \
  "$(cat "$MARKERS/reader.stdin")" "end of file"

# Interrupts. The sleeper suite backgrounds a long sleep and records its own pid and the sleep's pid. The sleep is a
# grandchild of the runner's suite launcher, so a runner that stops only the suites' own processes leaves it running.
{
  printf '#!/usr/bin/env bash\n'
  printf 'echo "$$" >"%s/suite.pid"\n' "$MARKERS"
  printf 'sleep 30 &\n'
  printf 'echo "$!" >"%s/sleep.pid"\n' "$MARKERS"
  printf 'wait\n'
} >"$FIXTURE_TESTS/lint/sleeper.sh"

# wait_for_file FILE : true once FILE exists and is not empty, false after about 30 seconds without it. Starting the runner
# and its suite takes several seconds on a machine loaded by a full parallel run.
wait_for_file() {
  local tries=0
  while [ ! -s "$1" ]; do
    [ "$tries" -lt 300 ] || return 1
    sleep 0.1
    tries=$((tries + 1))
  done
}

# process_gone PID : true once PID is no longer alive, false while it still is after about 2 seconds. The wait
# covers the moment between a killed process's death and its parent reaping it.
# shellcheck disable=SC2329  # run through t, which shellcheck cannot see into
process_gone() {
  local tries=0
  while kill -0 "$1" 2>/dev/null; do
    [ "$tries" -lt 20 ] || return 1
    sleep 0.1
    tries=$((tries + 1))
  done
}

# start_in_own_group CMD... : start CMD in the background in its own process group and set STARTED_PID. A plain
# background job of a non-interactive shell starts with SIGINT ignored, and bash cannot trap a signal that was ignored
# when it started; a job started with job control on keeps SIGINT deliverable.
start_in_own_group() {
  set -m
  "$@" &
  STARTED_PID=$!
  set +m
}

# sigint_reaches_new_jobs : true when a job started by start_in_own_group can trap SIGINT. It cannot when this suite
# itself was started with SIGINT ignored, because every job it starts inherits that.
sigint_reaches_new_jobs() {
  start_in_own_group bash -c 'trap "exit 7" INT; kill -INT "$$"; exit 0'
  wait "$STARTED_PID"
  [ $? -eq 7 ]
}

# results_dirs TMP : the runner results directories under TMP, one per line.
results_dirs() { find "$1" -maxdepth 1 -name 'scaffold-tests.*' -type d; }

# interrupt_runner SIGNAL : start the fixture runner on the sleeper suite with TMPDIR inside the work dir, send SIGNAL
# to the runner once the sleep is running, and set INTERRUPT_RC, SUITE_PID, SLEEP_PID, RESULTS_DURING and
# RESULTS_AFTER. A runner still alive 10 seconds after the signal is killed with its process group so the suite moves on.
interrupt_runner() {
  local signal=$1 tmp=$WORK/tmp-$1 tries=0
  mkdir -p "$tmp"
  rm -f "$MARKERS"/*
  SUITE_PID="" SLEEP_PID=""
  start_in_own_group env TMPDIR="$tmp" bash "$RUNNER" --suite lint/sleeper
  if wait_for_file "$MARKERS/sleep.pid"; then
    SUITE_PID=$(cat "$MARKERS/suite.pid")
    SLEEP_PID=$(cat "$MARKERS/sleep.pid")
  fi
  RESULTS_DURING=$(results_dirs "$tmp")
  kill -"$signal" "$STARTED_PID"
  while kill -0 "$STARTED_PID" 2>/dev/null && [ "$tries" -lt 100 ]; do
    sleep 0.1
    tries=$((tries + 1))
  done
  # Only a runner that ignored the signal is killed here: killing its group after it exited could stop suite
  # processes the runner left behind and hide them from the checks.
  if kill -0 "$STARTED_PID" 2>/dev/null; then kill -KILL -- "-$STARTED_PID" 2>/dev/null; fi
  wait "$STARTED_PID"
  INTERRUPT_RC=$?
  RESULTS_AFTER=$(results_dirs "$tmp")
}

# check_interrupt SIGNAL WANT_RC : one interrupt case and its checks.
check_interrupt() {
  local signal=$1 want=$2
  interrupt_runner "$signal"
  eq "$signal to the runner while a suite runs exits $want" "$INTERRUPT_RC" "$want"
  t "the sleeper suite was running when $signal was sent" 0 test -n "$SLEEP_PID"
  t "after $signal the suite's process is gone" 0 process_gone "$SUITE_PID"
  t "after $signal the suite's child sleep is gone" 0 process_gone "$SLEEP_PID"
  t "the runner's results directory existed while the suite ran ($signal case)" 0 test -n "$RESULTS_DURING"
  eq "after $signal the runner's results directory is gone" "$RESULTS_AFTER" ""
  # A failed case must not leave its 30-second sleep behind.
  kill -KILL ${SUITE_PID:+"$SUITE_PID"} ${SLEEP_PID:+"$SLEEP_PID"} 2>/dev/null
}

if sigint_reaches_new_jobs; then
  check_interrupt INT 130
else
  skip "INT to the runner while a suite runs" "this suite started with SIGINT ignored, so no job it starts can trap it"
fi
check_interrupt TERM 143
check_interrupt HUP 129

echo "== JRN-007 --junit writes a JUnit report with one testcase per suite run"
# junit_cases FILE : every testcase element of the JUnit report FILE as a JSON array, wherever it is nested; nothing when
# FILE is missing or does not parse.
junit_cases() {
  yq -p xml -o json '.' "$1" 2>/dev/null |
    jq -c '[.. | objects | select(has("testcase")) | .testcase | if type == "array" then .[] else . end]' 2>/dev/null
}
# junit_ids JQ_FILTER FILE : the id (classname.name, or name alone) of each testcase JQ_FILTER selects, sorted, space-separated.
junit_ids() {
  junit_cases "$2" |
    jq -r "[.[] | select($1) | ((if .\"+@classname\" then .\"+@classname\" + \".\" else \"\" end) + .\"+@name\")] | sort | join(\" \")" 2>/dev/null
}
JUNIT=$WORK/junit/f.xml
mkdir -p "$WORK/junit"
run_all --suite hooks/gamma --suite lint/delta --junit "$JUNIT"
eq "JRN-007 a --junit run with a failing suite exits 1" "$RC" 1
check "JRN-007 the --junit file parses with yq" 'yq -p xml -o json . "$JUNIT" >/dev/null 2>&1' "$OUT"
eq "JRN-007 the report has one testcase per suite run" "$(junit_cases "$JUNIT" | jq length 2>/dev/null)" 2
eq "JRN-007 each testcase is named by its suite's repo-relative path, the form tasks.md selectors use" \
  "$(junit_ids true "$JUNIT")" "tests/hooks/gamma.sh tests/lint/delta.sh"
eq "JRN-007 only the failing suite's testcase holds a failure element" \
  "$(junit_ids 'has("failure")' "$JUNIT")" "tests/hooks/gamma.sh"
# A fresh checkout has no folder for the report, so the runner makes it.
JUNIT_IN_NEW_DIR=$WORK/missing-dir/f.xml
run_all --suite hooks/gamma --suite lint/delta --junit "$JUNIT_IN_NEW_DIR"
eq "JRN-007 --junit into a missing folder creates it and writes the same testcases" \
  "$RC:$(junit_ids true "$JUNIT_IN_NEW_DIR"):$(junit_ids 'has("failure")' "$JUNIT_IN_NEW_DIR")" \
  "1:tests/hooks/gamma.sh tests/lint/delta.sh:tests/hooks/gamma.sh"
check "JRN-007 the report written into the new folder parses with yq" \
  'yq -p xml -o json . "$JUNIT_IN_NEW_DIR" >/dev/null 2>&1' "$OUT"
rm -f "$JUNIT"
run_all --suite lint/delta --junit "$JUNIT"
eq "JRN-007 a passing --junit run exits 0 and its report holds no failure" \
  "$RC:$(junit_ids true "$JUNIT"):$(junit_ids 'has("failure")' "$JUNIT")" "0:tests/lint/delta.sh:"
run_all --junit
eq "JRN-007 --junit without a path exits 2" "$RC" 2
run_all --junit ""
eq "--junit with an empty path exits 2" "$RC" 2

rm -f "$JUNIT"
run_all --suite lint/broken --junit "$JUNIT"
eq "a suite with no RESULT line gets a failure element in the report" "$(junit_ids 'has("failure")' "$JUNIT")" \
  "tests/lint/broken.sh"

# A failure line holding XML markup and a terminal colour code, which XML 1.0 cannot hold raw.
cat >"$FIXTURE_TESTS/lint/markup.sh" <<'STUB'
#!/usr/bin/env bash
printf 'FAIL markup <b & "c"> \033[31mcoloured\033[0m\n'
printf '\nRESULT passed=0 failed=1 skipped=0 xfail=0\n'
exit 1
STUB
rm -f "$JUNIT"
run_all --suite lint/markup --junit "$JUNIT"
check "a report whose failure text holds markup and control characters parses with yq" \
  'yq -p xml -o json . "$JUNIT" >/dev/null 2>&1' "$(cat "$JUNIT" 2>/dev/null)"
failure_text=$(junit_cases "$JUNIT" | jq -r '.[0].failure["+content"] // empty' 2>/dev/null)
check "the failure element holds the suite's FAIL line with its markup intact" \
  '[[ "$failure_text" == *"FAIL markup <b & \"c\">"* ]]' "$failure_text"

# A folder cannot be made under a regular file, so this report path can never be written.
touch "$WORK/plain-file"
run_all --suite lint/delta --junit "$WORK/plain-file/sub/f.xml"
eq "a --junit file that cannot be written makes the run exit 2" "$RC" 2
check "the unwritable report is named on stderr after the summary" \
  '[[ "$OUT" == *"TOTAL passed=4"*"run-all: cannot write the JUnit report to $WORK/plain-file/sub/f.xml"* ]]' "$OUT"

# Help
run_all --help
check "the usage header documents --only-file, --exclude-file and -j" \
  '[[ "$OUT" == *--only-file* && "$OUT" == *--exclude-file* && "$OUT" == *"-j N"* ]]' "$OUT"
check "JRN-007 the usage header documents --junit" '[[ "$OUT" == *"--junit"* ]]' "$OUT"
check "the usage text documents the interrupt exit codes" \
  '[[ "$OUT" == *"130, 143 or 129 interrupted by INT, TERM or HUP"* ]]' "$OUT"

shellcheck_files "run-all.sh and this suite are shellcheck clean" "$TESTS_DIR/run-all.sh" "${BASH_SOURCE[0]}"

finish
