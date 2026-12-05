# Demo ready - Test results

Runs are added by the tasks (Run D0, D1, ...). Suite R runs through `tools/test/run_suite_r.sh` (DEF-03c-03).

## Run D0 - safe point and baseline (T01, 2026-12-05)
| Check | Result |
|---|---|
| tag `before-demo` | on `93fc37b` |
| backup `~/dcm-backups/20261205-172447` (`backup_all.sh ptl`) | 252 files, manifest verified (`sha256sum -c`), `RESTORE.md`, mode 700; a first call without the prefix used the old default `dcm` and wrote only an empty DDL folder: renamed `20261205-172307.incomplete` |
| counts snapshot `demo0` | written |
| `run_suite_r.sh --selftest` | PASS |
| baseline of the tests | Run P18 of Phase 03c (same code, 15:01 to 16:05) |
