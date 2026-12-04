# Phase 03b - Baseline (state before productization)

Recorded 2026-12-03 on branch `phase-03b` (tag `before-productization`), schema WKSP_TIPLERP, with `tools/backup/baseline_counts.sql`
(read-only; hash = sum of `ora_hash` over the scalar columns of every row, LOB columns excluded).
The same script is run again at the end of the phase and the numbers are compared (renamed `dcm_` to `ptl_` tables must show the same rows and hashes).

## Inventory (output of the script, before and after the three test scripts: identical)

```
== TABLES (name | rows | hash) ==
DCM_ACTIVITY_LOG                         |       50 | 109322198380
DCM_APP                                  |       30 | 66575240953
DCM_BRAND_ASSET                          |        1 | 4046701319
DCM_CONFIG_PARAM                         |       22 | 43037517497
DCM_ERROR_LOG                            |        2 | 3980817574
DCM_MENU                                 |      280 | 620993385508
DCM_MENU_CATEGORY                        |        5 | 11964451630
DCM_MENU_DISPLAY                         |        3 | 5731909799
DCM_MENU_POSITION                        |        3 | 4501637277
DCM_ROLE                                 |        4 | 8696889307
DCM_ROLE_APP                             |       65 | 141241777043
DCM_THEME_TOKEN                          |       26 | 44097148786
DCM_USER                                 |        4 | 7985009713
DCM_USER_PREF                            |        0 | 0
DCM_USER_ROLE                            |        4 | 3255637966
== OBJECTS BY TYPE ==
INDEX                                    |       48
LOB                                      |        7
PACKAGE                                  |        5
PACKAGE BODY                             |        5
SEQUENCE                                 |       16
TABLE                                    |       16
TRIGGER                                  |       13
VIEW                                     |        4
INVALID OBJECTS: 0
APEX APPLICATIONS: 4

```

Note: the schema holds 16 tables; the 16th is the SQLcl tool table `DBTOOLS$MCP_LOG`, which is never touched and not listed above.

## Existing database test scripts

| Script | Result |
|---|---|
| `database/tests/phase_01_tests.sql` | 24 PASS, 0 FAIL |
| `database/tests/phase_02_db_tests.sql` | 48 PASS, 0 FAIL |
| `database/tests/phase_03_db_tests.sql` | 26 PASS, 0 FAIL |

Counts and hashes before and after the three scripts are identical; 0 invalid objects.

**Discrepancy to know (not a defect):** the Phase 03 test results quote "30 of 30 PASS" for `phase_03_db_tests.sql`. The script (unchanged since commit `83822bc`)
contains 26 distinct checks (PO-01a to e, PO-02a to c, PO-03a, PO-04a, PO-05a to m, PO-06, PO-18a, b) and prints 26 PASS lines; the figure 30 in the old record
was a miscount. The regression baseline for suite R is therefore **24 + 48 + 26 = 98 PASS**, plus the tests added in this phase.
