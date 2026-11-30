# Data model: Keep e2e test output out of git

Spec: [spec.md](spec.md) · Placement: hooks

## Summary

| Part | Kind | Classification | Owning module |
| --- | --- | --- | --- |
| Evidence folder (the hook's destination under `artifacts/`) | entity | extend | hooks |
| Evidence folder `.gitignore` | field | create | hooks |
| Install gitignore block (`GI_ENTRIES`) | interface | extend | installer |
| Workflow-data commit | interface | unchanged | feature-workflow |
| Artifacts gate | interface | unchanged | feature-workflow |

## Entities

### Evidence folder (extend)

The folder under a spec's `artifacts/` that holds one run's **Browser-suite evidence**: `artifacts/<task-id>/` for a run-toolchain run, else `artifacts/e2e-<run-id>/`.

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| `.gitignore` | text file, one pattern per line | yes | Holds exactly `e2e-results.json`, `evidence-index.json`, `JRN-*/`, `untagged/` and itself; never `*`, so toolchain, audit and result files beside it stay tracked (CAP-NEW-untracked-e2e-output, D4) | create |
| `e2e-results.json`, `evidence-index.json`, `JRN-*/`, `untagged/` | files and folders | as today | Ignored by git; still on disk in the spec checkout (CAP-NEW-untracked-e2e-output) | unchanged layout |
| `toolchain.json`, `toolchain.txt`, `audit.json`, `audit-loop.json`, result files | files | as today | Still tracked (D4) | unchanged |

**Relationships:** an Evidence folder belongs to one spec (1:N); it moves with the spec folder at 5.8 (`mv`), ignored files included.

**State transitions:**

| From | Event | To | Guard |
| --- | --- | --- | --- |
| absent | browser-suite run filed | folder with `.gitignore`, then evidence | `.gitignore` written before the first evidence file |
| filed | re-run into the same folder | `.gitignore` rewritten, evidence replaced | as today's cleanup rule |

**Invalid states ruled out:** evidence files present while unignored: the ignore file is written first, so an interrupted run leaves only ignored files. Still representable: evidence committed before this change stays tracked (deferred: tracked-evidence-cleanup).

### Install gitignore block (extend)

The marker block `install.sh` writes into a target project's `.gitignore` from `GI_ENTRIES`.

| Field | Type | Required | Validation rule | Change |
| --- | --- | --- | --- | --- |
| `test-results/` | gitignore line | yes | Present after install and after an upgrade re-run (CAP-NEW-untracked-e2e-output) | create |
| `playwright-report/` | gitignore line | yes | as above | create |
| existing seven local-state lines | gitignore lines | yes | unchanged; this repo's block equals `GI_ENTRIES` (rules.md § Cross-cutting policy) | unchanged |

## Migrations

| # | Migration | Classification | Reversible | Depends on | Data handling |
| --- | --- | --- | --- | --- | --- |
| M1 | Add the two run-output lines to `GI_ENTRIES` and this repo's block | extend | yes (remove the lines) | - | existing projects get them on the next `install.sh` run; the upgrade summary names them |
| M2 | evidence-capture writes the evidence folder `.gitignore` | extend | yes | - | folders filed before the change keep their tracked files (deferred) |
