# Phase 00 - Test results

## Run 1

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Project lead |
| Environment | DEV (TIPLERP) |

| Id | Result | Notes |
|---|---|---|
| ENV-01 | PASS | 26.1.5, checked in APEX SQL Workshop |
| ENV-02 | FAIL | "The database username or password is incorrect". Defect DEF-00-01 |
| ENV-03 | BLOCKED | waits for ENV-02 |
| ENV-04 | BLOCKED | `v$instance` gave ORA-00942; test changed to `v$version` |
| ENV-05 | BLOCKED | waits for ENV-02 |
| ENV-06 | BLOCKED | waits for ENV-02 |

### Defects

| Defect | Test | Description | Fix | Retest result |
|---|---|---|---|---|
| DEF-00-01 | ENV-02 | Schema WKSP_TIPLERP has no known database password | Client administrator sets the password or grants proxy through ADMIN (docs/04 section 3.1) | |

## Run 2

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Project lead |
| Environment | DEV (TIPLERP) |

| Id | Result | Notes |
|---|---|---|
| ENV-02 | PASS | Connection TIPLERP as WKSP_TIPLERP succeeded (SQLcl MCP). DEF-00-01 no longer reproduces |
| ENV-04 | PASS | `select banner_full from v$version;` returned Oracle Database 19c Enterprise Edition 19.33.0.1.0; recorded as D-013 |
