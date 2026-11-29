<!--
Reference for project-standards steps 3-6: the mandatory coverage list. The interview is not finished, and the ledger is not approved, until every item below that applies has an `H` answer (or the human delegated it).
-->

# Mandatory coverage

**Applies** on greenfield to every item; on brownfield, add-work-type and refresh to every item discovery left `Unknown`, `mixed` or `confidence: low`. Repeat the per-work-type items (C1, C3, C4, C6) for each agreed work type.

An item is **covered** when its baseline row's Evidence is `H human <date>` (the human picked or confirmed it) or `H delegated <date>` (the human said "you choose" for that item; you then pick and the row says so). `A` rows never cover an item. "Not needed" is a valid answer: it becomes a Deferred row with the human's reason.

## C1. Libraries per concern (per work type)

Ask for each concern the work type has, with 2-3 verified candidates from discovery ([../modules/discovery.md](../modules/discovery.md) "Library candidates"). The human picks one per concern; the profile records it with the alternatives it excludes.

| Work type kind | Concerns |
| --- | --- |
| Backend / API | runtime and version; framework or router; HTTP middleware (CORS, request logging, recovery); DB driver; ORM, query builder or raw SQL (and codegen such as sqlc); migrations tool and when they run; validation; config and secrets loading; logging (structured, levels); auth (identity provider, session or token library); background jobs (if any); testing (runner, assertions, fakes, DB in tests); lint and format |
| Frontend / UI | framework and version; build and dev server; routing; server state and data fetching; client/UI state; forms; validation (shared with backend?); styling; component kit; HTTP client or RPC; dates and i18n (if any); testing (unit, component, browser); lint and format |
| CLI, worker, library, data, infra | entry and argument parsing; I/O and persistence; config; logging; error reporting; testing; packaging or release; lint and format |
| Every work type | package manager; monorepo tool (or none); the tool and exact command for each Toolchain key (`lint`, `typecheck`, `format`, `boundary`, `test`, `e2e`, `serve`, `serve_ready`), which project-setup writes into the profile verbatim; for each work type with a `test` key, also how its runner excludes a list of tests (`test_scoped`, optional: the `test` command with `$WF_EXCLUDE_TESTS` or `$WF_EXCLUDE_TESTS_FILE` excluded, e.g. Vitest `--exclude`, Playwright `--grep-invert`; without it `test` runs on the whole suite and a red Phase 1 test fails the run unless a JUnit report, `test_report`, lets those failures be told apart). where its tests live when that differs from the size-budget defaults (`test_patterns`, optional: defaults `*.test.*`, `*.spec.*`, `__tests__/`, `tests/`, `test/`, `e2e/`, `*_test.go`, `test_*.py`, `*_test.py`; confirm them, ask only when the layout departs from them). TS/JS `boundary` is always dependency-cruiser (the boundary check runs it): state it, do not ask. For `test-harness` and `e2e-browser`, offer the example profiles (`.agents/skills/project-setup/assets/profiles/examples/`) as the candidate answer. Worktree setup: the one shell command that makes a new worktree ready to run and test, such as installing dependencies, goes to `worktree_setup` in the `## Workflow settings` block of `.workflow/rules.md` (empty when nothing is needed). The gitignored files a new worktree needs copied from the main checkout, such as `.env` files, go to `.worktreeinclude` at the repository root as gitignore-style patterns (absent or empty copies nothing). The commands that start and stop the services the tests need, such as a database container, go to `services_up` (run before a `test` or `e2e` key, so it must be safe to run when they are already up) and `services_down` (run when the spec worktree is removed) in the `## Workflow settings` block of `.workflow/rules.md` (empty when there are none). These three are project-wide: ask them once, not per work type. How ports, container names and database names derive from the isolation values (`WF_SLOT`, `WF_INSTANCE`, `WF_PORT_OFFSET` which is slot × 100, `WF_MAIN_ROOT`, `WF_SPEC_ROOT`), so two specs running at once never share one, goes to the work profile. That tests use a throwaway database, never the dev one, goes to the work profile |

## C2. Core decisions (project-wide, each with a rationale)

Paradigm (layered, hexagonal, ...); starter (or none); data store; ID scheme; timestamps and time zones; migrations policy; caching; search (if any); auth flow, session storage and authorization point; secrets handling; API style (REST, RPC, GraphQL) and shared contract source; real-time (if any); deployment target; logging destination.

## C3. Folder structure (per work type)

- **Methodology**: by feature or by layer; colocated tests and styles or a separate tree; the shared-code promotion rule (when code moves from a feature to a common parent, then to root-level shared folders); maximum depth; where config, env, assets, generated code and migrations live.
- **The concrete layout tree**: draft it from the methodology, show it, and get it confirmed. It is kept: it goes to the profile's File locations (one line per folder with what lives there and what never does), and the principle goes to rules or profile prose.

## C4. Naming per layer (per work type, each with an example)

Files (components, modules, tests); types and interfaces; functions and variables; constants; services and error types; DB tables, columns, foreign keys, indexes, enums; API routes, route params, query params; JSON and wire field casing; event or message names.

Comment style and descriptive naming are a fixed scaffold baseline, `.agents/skills/feature-workflow/references/readable-code.md`: every coding agent follows it and 3.7 and 4.1 check it. Do not ask about it. Record only what a project adds, such as a required docstring on public functions, as a row here.

## C5. Boundaries and layering

Module ownership and allowed dependencies; shared core paths; layering inside a module (for example handler → service → repository) and what each layer may import; type-only imports across workspaces; the one data access path; side-effect pipelines (sync or async, failure isolation).

## C6. Format and communication contracts (per work type that has them)

Success response shape (envelope or not); error shape and code scheme; list and pagination shape; date and time wire format; JSON casing; message or event envelope; frontend state split (what lives in server state vs client state).

## C7. Process patterns

Error handling per side (where caught, how reported, never swallowed); loading UI; auth flow steps; validation timing (client, server, both); retry and backoff; optimistic updates or auto-save (if any); styling rules. Ask only the ones the stack has; mark the others Deferred with "not in scope".

## C8. Bootstrap order

The ordered setup steps and every "A must exist before B" constraint (for example auth before any data route). Constraints become rules; the step list itself goes to the project baseline ADR.

## C9. Deferred list

What this baseline deliberately leaves open (CI/CD, monitoring, scaling, caches, ...), each with the reason it can wait. Ask explicitly; an empty list needs the human's "nothing deferred".
