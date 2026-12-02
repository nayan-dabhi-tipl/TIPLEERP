# Phase 00 - Test plan

| Id | Type | Steps | Expected result |
|---|---|---|---|
| ENV-01 | manual | In SQL Workshop or SQLcl run `select version_no from apex_release;` | 26.1.5 |
| ENV-02 | manual | In VS Code, create the TIPLERP cloud wallet connection as WKSP_TIPLERP and press Test | Test succeeds |
| ENV-03 | manual | Run `select sys_context('USERENV', 'CURRENT_SCHEMA') from dual;` in VS Code | WKSP_TIPLERP |
| ENV-04 | manual | Run `select banner_full from v$version;` | Version shown and recorded as D-012 |
| ENV-05 | manual | In SQLcl from VS Code run `skills list` | apex and db skills listed |
| ENV-06 | manual | Generate a test APEXlang application from the APEX folder of the connection, import it, open it, then delete it | Application imports, runs and is removed |
