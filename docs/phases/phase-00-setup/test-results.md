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

## Run 3

| Item | Value |
|---|---|
| Date | 2026-12-02 |
| Tester | Project lead (VS Code connection); Claude Code through the SQLcl MCP server (queries, skills, APEXlang) |
| Environment | DEV (TIPLERP / WKSP_TIPLERP), APEX 26.1.5, Oracle Database 19c 19.33.0.1.0 |

| Id | Result | Notes |
|---|---|---|
| ENV-02 | PASS | The VS Code connection TIPLERP as WKSP_TIPLERP works (confirmed by the project lead). The saved connection TIPLERP also connected through the SQLcl MCP server many times today. DEF-00-01 closed. |
| ENV-03 | PASS | `select sys_context('USERENV','CURRENT_SCHEMA') from dual;` returned `WKSP_TIPLERP` through the TIPLERP connection (SQLcl MCP, 2026-12-02). |
| ENV-05 | PASS | `skills list` shows `apex` and `db` as INSTALLED (see raw output). No `skills sync` was needed. |
| ENV-06 | PASS | Test application generated from APEXlang, validated and imported as application 133. The project lead opened it in App Builder, logged in and it ran correctly (`/ords/r/tiplerp/dcm-setup-test/home`). Then removed: `apex_application_install.remove_application(133)`; `select count(*) from apex_applications` = 0; folder `apex/dcm-setup-test/` deleted. |

### ENV-05 raw output

```
SQLcl> skills list
+========+===========+========================================================+
+ Skill  + Status    + Agents                                                 +
+========+===========+========================================================+
| apex   | INSTALLED | claude-code, cline, codex, dexto, github-copilot, warp |
| db     | INSTALLED | claude-code, cline, codex, dexto, github-copilot, warp |
| fusion | AVAILABLE | none                                                   |
| graal  | AVAILABLE | none                                                   |
| oci    | AVAILABLE | none                                                   |
+--------+-----------+--------------------------------------------------------+
```

### ENV-06 steps and output

1. Followed the installed `apex` skill: router, then `apexlang-26-1-inventory` (release 26.1) and the `example-0`
   template of `apexlang-26-1-example-applications`.
2. Created `apex/dcm-setup-test/` from the template: application `DCM Setup Test`, alias `DCM-SETUP-TEST`, page 1
   `Home` (alias HOME, one static region), page 9999 `Login Page` (needed by the Oracle APEX Accounts
   authentication) and page 0. A new random checksum salt was generated.
3. Findings while generating: the app alias is the application identifier, and it must be upper case
   (`app DCM-SETUP-TEST (`); an `alias:` property is invalid on `app`. The alias is therefore stored upper case;
   links are not case sensitive.
4. `apex validate -input apex/dcm-setup-test` first returned `INVALID_PROPERTY: alias` and
   `INVALID_EXTERNAL_IDENTIFIER ... must be upper case`; after the two fixes: `Validation successful.`
5. Workspace had 0 applications before the import. `apex import -input apex/dcm-setup-test`:

```
Importing application ID: 133 into workspace: TIPLERP
Import successful.
API Last Extended:20260330   Your Current Version:20260330
COMPATIBLE (You should be able to run this import without issues.)
```

6. Check in the dictionary: `133 | DCM Setup Test | DCM-SETUP-TEST | TIPLERP | 3 pages | Oracle APEX Accounts`;
   pages 0 Global Page, 1 Home (HOME), 9999 Login Page (LOGIN).

7. Browser run by the project lead: login and home page worked.
8. Cleanup: application 133 removed from workspace TIPLERP (0 applications left) and `apex/dcm-setup-test/` deleted. The method
   is written down in `docs/04-environment-setup.md` section 7. The alias finding became D-017.

### Git item

| Check | Evidence |
|---|---|
| Remote | `origin` = https://github.com/nayan-dabhi-tipl/TIPLEERP.git (fetch and push) |
| Commits | `06cabbf` (Phase 00: repository layout, docs and phase 01 scripts; environment confirmed) and `f94fb41` (Phase 01: database foundation installed, tested (Run 4) and reviewed; phase closed) |
| Push state | Branch `main`; `git status -sb` shows `## main...origin/main` with no "ahead" count, so main is pushed |

### Defects

None. DEF-00-01 (no known password for WKSP_TIPLERP) no longer reproduces since Run 2.

### Phase 00 closing summary

| Id | Result | Run |
|---|---|---|
| ENV-01 | PASS | Run 1 |
| ENV-02 | PASS | Run 3 |
| ENV-03 | PASS | Run 3 |
| ENV-04 | PASS | Run 2 |
| ENV-05 | PASS | Run 3 |
| ENV-06 | PASS | Run 3 |

All 6 tests passed. Phase 00 closed on 2026-12-02.
