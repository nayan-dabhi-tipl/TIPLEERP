# Module v1 - capture DEV, repair themes, 13 DCM applications, 7 themes, Admin Console

| Item | Value |
|---|---|
| Status | In progress since 2026-12-09 |
| Branch | `module-v1` (from `demo-ready` HEAD 2ba9340); never pushed or merged by Claude Code |
| Safe point | tag `before-module-v1` (HEAD before this phase) and backup `~/dcm-backups/20261209-102455` (DDL, data of every `ptl_` table, APEXlang export of all 33 workspace applications, the other agent's uncommitted files) |
| Task list | `tasks.md` (STEP 0 to STEP 6, run continuously, one local commit per step) |
| Rules | DEV is also the demo system: after every step that changes the database or an application, the demo check runs (`tools/test/check_demo.js`); a step that breaks it and cannot be fixed is undone. Decisions taken without the project lead are marked **PROPOSED (autonomous)** in `docs/decision-log.md` |

## Steps
| Step | Goal |
|---|---|
| 0 | Full verified backup, tag `before-module-v1` |
| 1 | Export every application from DEV, compare with the repository, bring the project lead's manual App Builder changes into the source |
| 2 | Audit and repair the other agent's work since tag `demo-ready` (`audit-other-agent.md`) |
| 3 | Keep 13 DCM applications, remove the other 17 cleanly; new access for the five demo users |
| 4 | Exactly 7 themes x Light/Dark with full Universal Theme coverage, switcher, coverage page and automated check |
| 5 | Admin Console `PTL-ADMIN` (ERP admin only) |
| 6 | Full regression, docs, tag `module-v1-ready`, `final-browser-checklist.md` |

Results per step are added below by the steps.

## STEP 1 - live DEV state captured (2026-12-09)
Method: every application exported from DEV with SQLcl 26.3.2 (APEXlang, backup `20261209-102455`), compared (1) export
against the other agent's last export (backup `20261207-155110`, taken after its last import) and (2) export against the
repository with `tools/dev/apx_semantic_diff.py` (parses APEXlang into a sorted tree; ignores export noise: property order,
quoting, `executionMappingIdentifier`, defaults the export omits, the export file name `p09998-change-password.apx`, the
deployment id and subscription lines). Static files compared byte by byte, the CSS after whitespace normalisation.

| Application | Difference DEV vs repository | Who | Taken into the source |
|---|---|---|---|
| 1101 PTL-PORTAL | static file `portal.1.4.0.min.css` edited in App Builder (pretty-printed) with 3 value changes: strip arrows `.arr` `top` 50% -> 40%; laptop fit mode (>= 961 x 600 px) greeting `min-height` 56 -> 50 px; tiles `height` 104 -> 120 px and `gap` 4 -> 5 px | project lead (App Builder; the application shows `last_updated_by NAYAN`; changed after the other agent's last backup 2026-12-07 15:51; no agent import of 1101 after that) | yes: in `core/assets/css/portal.css` (the editable source; a change made only in the minified file is lost at the next build, CLAUDE.md section 7), rebuilt `dist/portal.1.4.0.min.css` and the portal static file; the rebuilt file equals DEV after normalisation |
| 1101 PTL-PORTAL | empty substitution `APP_NAME` and the default supporting-objects setting (App Builder side effect, no behaviour) | project lead (App Builder) | yes, exactly as exported (`core/apex/ptl-portal/supporting-objects/`) |
| 1100, 1103, 1110 to 1139 | none (export noise only) | - | - |

No other application changed in DEV since the other agent's last import. The other agent's own changes are all in the
repository (committed as found in STEP 0a) and are audited in STEP 2.

## STEP 2 - audit and repair of the other agent's work (2026-12-09)
Audit: [audit-other-agent.md](audit-other-agent.md) (every item with keep / fix / replace / remove and the reason). Main
findings: F-01 a theme colours only header, footer and portal parts (Universal Theme components are never mapped), F-02 19
themes instead of the 7 now wanted, F-03 the live theme package and portal UI body existed only inside generated upgrade
scripts. Repaired here: F-03 (D-144: manifest section `# after_upgrades`, packages as normal files, generator removed),
`check_upgrade_core.sh` no longer applies pending scripts. F-01 and F-02 are replaced by STEP 4. Demo check after the
repair: SUMMARY all PASS (5 access groups), counts `mv1-s2-demo` unchanged.

## STEP 3 - 13 DCM applications, new access (2026-12-09)
Kept: IDEA, HWD, CMIS, RNRSS, VMS, VEHMS, ILMS, TPMS, PAMA, RNRAPP, CMA, DPID, MOC (ids, aliases and menus unchanged).
Removed cleanly (D-146): the other 17 DCM applications - `clients/dcm/migration/remove_apps_module_v1.sql` deletes their
`ptl_app`, `ptl_menu`, `ptl_role_app`, `ptl_user_pref` and 12 `ptl_activity_log` rows in one transaction; APEX applications
1123 to 1139 removed (id and alias checked before each removal); source folders `clients/dcm/apex/dcm-*` of the 17 removed;
their icon rows removed from `clients/dcm/data/ptl_app_icon_dcm_data.sql`. The load sheets `apps.csv` (13 rows) and
`users.csv` (new access) were then loaded with `core/tools/load_client_lists.py --client dcm --apply`.

New access (verified in DEV and by the demo check):

| User | Applications |
|---|---|
| DEMO_ADMIN | all 13 + Admin Console (`ERP_ADMIN`, new `admin` column of `users.csv`, D-145) |
| DEMO_PLANT | DPID, MOC, ILMS, TPMS, CMIS, HWD, VEHMS, CMA |
| DEMO_HR | IDEA, RNRSS, RNRAPP, VMS, PAMA, VEHMS |
| DEMO_SAFETY | ILMS, MOC, TPMS, HWD, CMA |
| DEMO_EMP | IDEA, RNRSS, VMS, PAMA |

Passwords unchanged. Loader tests: `core/tools/test/test_load_client_lists.py` 26 PASS (new: admin value refused when not
Y/N, admin plan). Demo check: SUMMARY all PASS (5 access groups, each portal links exactly its granted applications);
counts `mv1-s3-demo` unchanged.
