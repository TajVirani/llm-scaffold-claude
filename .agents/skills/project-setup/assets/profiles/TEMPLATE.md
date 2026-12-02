<!--
File: Template for .workflow/profiles/TEMPLATE.md and every .workflow/profiles/<work-type>.md. Copy it, fill every section, delete this comment.
Contract: the five headings below and the yaml keys under Toolchain (command keys lint, typecheck, format, boundary, test, e2e, optional test_scoped; descriptive keys serve, serve_ready, e2e_report, config, rule_set, test_patterns) are extracted by scripts (resolve-launch.sh, run-toolchain.sh, evidence-capture.sh, budget-check.sh) and the mini-review agent. Keep the heading text and key names exactly.
Injection: the whole file is prepended to the implementing agent's launch (00.20); only "Mini-review checklist" goes to the mini-review.
Line test: a line stays only if removing it would change what the agent does. A prohibition names the permitted alternative. Anything that would appear identically in every profile belongs in .workflow/rules.md.
-->
# Profile: {work-type}

## File locations

- {Kind of artifact}: `{path}`. Never in `{path}`.

## Approved libraries per concern

- {Concern, e.g. validation}: {library}. Do not add another.

## Language and style rules

- {Strictness setting, banned construct and its alternative, naming, error handling}

## Toolchain

```yaml
# Command keys, run by run-toolchain.sh at 3.5 in this order: lint, typecheck, format, boundary, test. Exact command per key; "" when not applicable. e2e is not run at 3.5: the orchestrator runs it at 3.10 via run-toolchain.sh `--e2e` (or the suite command); evidence-capture only collects the artifacts.
# test and e2e use a throwaway database, never the dev one, on the ports, container names and database names derived from $WF_PORT_OFFSET and $WF_INSTANCE. The services_up setting starts what they need before the first of them runs.
lint: ""        # e.g. oxlint -c .oxlintrc.json
typecheck: ""   # e.g. tsc --noEmit
format: ""      # a check command, e.g. prettier --check .
boundary: ""    # e.g. depcruise --config .workflow/tools/boundaries/dependency-cruiser.cjs src (config generated from .workflow/rules.md)
test: ""        # REQUIRED (never ""); the unit/integration suite, also the 3.9 harness gate, e.g. npx vitest run --coverage
test_scoped: "" # optional; runs in place of test in an agent worktree and while Phase 1 tests of unfinished tasks are excluded: $WF_EXCLUDE_TESTS / $WF_EXCLUDE_TESTS_FILE hold their selectors (space-separated / one per line), $WF_TASK_TESTS / $WF_TASK_TESTS_FILE this task's own, $WF_CHANGED_FILES / $WF_CHANGED_FILES_FILE the files changed in the worktree (empty in the spec checkout; $WF_CHANGED_BASE the merge-base), plus $WF_TASK_ID and $WF_IMPL_BASE. Without it test runs on the whole suite and a failing test fails the run, unless test_report lets the run tell the red tests of unfinished tasks apart. e.g. npx vitest run $(sed "s/^/--exclude /" "$WF_EXCLUDE_TESTS_FILE")
e2e: ""         # run at 3.10 by the orchestrator (run-toolchain.sh --e2e); empty outside e2e work types, e.g. npx playwright test
# Descriptive keys (not commands; run-toolchain.sh never runs them):
serve: ""       # start command for the built app, used by review-targets when it measures targets (4.3) and in its preflight, which checks each target's command at 1.1, before any feature code exists, and again at 1.2 and 3.16, e.g. npm run start
serve_ready: "" # URL polled until the app answers, e.g. http://localhost:3000
# e2e_report: "test-results/e2e-results.json"  # e2e work types only: path to the Playwright JSON report (json reporter outputFile), relative to the run directory; read by evidence-capture
# test_report: "test-results/junit.xml"  # optional: path of the JUnit XML report the test command writes, relative to the run directory. run-toolchain.sh reads it to count the tests that ran and to report failing tests of unfinished tasks as expected and failures already present at the spec's base as baseline, not as failures; a missing or unreadable report is interrupted and a report with no test that ran is empty, both failures. Without it any nonzero exit fails test. Keep the path gitignored: an untracked report changes the tree hash, so reuse never hits
# reuse_inert: ["*.md", "docs/**"]  # optional: git glob pathspecs (relative to the repository top; * stays in one folder, ** crosses folders) whose changes cannot affect test or e2e. With --reuse, a passing test or e2e result from an earlier tree is reused when every path changed since then matches one of them
config:         # config file path per tool
  lint: ""
  typecheck: ""
rule_set: ""    # name the rules in force, e.g. vendored anti-slop rules plus project rules
test_patterns: [] # which paths are tests, kept out of the size-budget file count (budget-check.sh). [] or absent: the defaults
                  # ["*.test.*", "*.spec.*", "__tests__/", "tests/", "test/", "e2e/", "*_test.go", "test_*.py", "*_test.py"]. A list replaces them
                  # for this profile. "dir/" matches that folder at any depth; a pattern with another / matches the repo-relative path; else the file name.
```

## Mini-review checklist

<!-- Only what the toolchain cannot express and a reader must judge. One line each. Delete a line once a tool rule covers it. The comment and naming lines of feature-workflow/references/readable-code.md are added to every mini-review; do not repeat them here. -->

- [ ] {Judgement item, e.g. error path matches how this domain reports failures}
