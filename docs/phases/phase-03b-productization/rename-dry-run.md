# rename_module report (DRY RUN, nothing changed)

## Replacements per rule
R1 DCM-MASTER/PORTAL                   19
R2 DCM-<CODE> -> DEMO-<CODE>           70
R2b DCM-<placeholder>                   2
R3c DCM\_ (escaped underscore in LIKE)     12
R3d LIKE DCM%                           2
R3e component names                    28
R3f DCM + object word                  13
R3g dcm + object word                   1
R3a dcm_                             2281
R3b DCM_                              134
R4 --dcm-                             514
R5 dcm-fin/inv                         12
R6 dcm-                              1376
R7 dcmPortal                            0

## Per file (replacements)
     7  apex/dcm-fin/application.apx
     1  apex/dcm-fin/pages/p00101-journal-voucher.apx
     1  apex/dcm-fin/pages/p00102-trial-balance.apx
     1  apex/dcm-fin/pages/p00103-chart-of-accounts.apx
     1  apex/dcm-fin/pages/p00104-financial-year.apx
     1  apex/dcm-fin/pages/p00105-voucher-series.apx
     1  apex/dcm-fin/pages/p00106-profit-and-loss.apx
     1  apex/dcm-fin/pages/p00107-cost-centres.apx
     1  apex/dcm-fin/pages/p00108-payment-voucher.apx
     1  apex/dcm-fin/pages/p00109-bank-accounts.apx
     1  apex/dcm-fin/pages/p00110-balance-sheet.apx
     1  apex/dcm-fin/pages/p00111-receipt-voucher.apx
     1  apex/dcm-fin/pages/p00112-party-ledgers.apx
     1  apex/dcm-fin/pages/p00113-ageing-analysis.apx
     1  apex/dcm-fin/pages/p00114-debit-credit-note.apx
     1  apex/dcm-fin/pages/p00115-bank-reconciliation.apx
     5  apex/dcm-fin/pages/p09998-change_password.apx
     5  apex/dcm-fin/pages/p09999-login.apx
     5  apex/dcm-fin/shared-components/app-computations.apx
     2  apex/dcm-fin/shared-components/app-items.apx
    20  apex/dcm-fin/shared-components/app-processes.apx
     7  apex/dcm-fin/shared-components/authentications.apx
     4  apex/dcm-fin/shared-components/authorizations.apx
     2  apex/dcm-fin/shared-components/build-options.apx
     2  apex/dcm-fin/shared-components/static-files.apx
   103  apex/dcm-fin/shared-components/static-files/dcm-login.1.2.3.min.css
    16  apex/dcm-fin/shared-components/static-files/dcm-theme.css
     7  apex/dcm-inv/application.apx
     1  apex/dcm-inv/pages/p00101-stock-ledger.apx
     1  apex/dcm-inv/pages/p00102-store-locations.apx
     1  apex/dcm-inv/pages/p00103-goods-receipt-note.apx
     1  apex/dcm-inv/pages/p00104-material-issue.apx
     1  apex/dcm-inv/pages/p00105-item-categories.apx
     1  apex/dcm-inv/pages/p00106-stock-valuation.apx
     1  apex/dcm-inv/pages/p00107-non-moving-items.apx
     1  apex/dcm-inv/pages/p00108-stock-transfer.apx
     1  apex/dcm-inv/pages/p00109-bin-master.apx
     1  apex/dcm-inv/pages/p00110-reorder-level-report.apx
     1  apex/dcm-inv/pages/p00111-physical-stock-count.apx
     5  apex/dcm-inv/pages/p09998-change_password.apx
     5  apex/dcm-inv/pages/p09999-login.apx
     5  apex/dcm-inv/shared-components/app-computations.apx
     2  apex/dcm-inv/shared-components/app-items.apx
    20  apex/dcm-inv/shared-components/app-processes.apx
     7  apex/dcm-inv/shared-components/authentications.apx
     4  apex/dcm-inv/shared-components/authorizations.apx
     2  apex/dcm-inv/shared-components/build-options.apx
     2  apex/dcm-inv/shared-components/static-files.apx
   103  apex/dcm-inv/shared-components/static-files/dcm-login.1.2.3.min.css
    16  apex/dcm-inv/shared-components/static-files/dcm-theme.css
     9  apex/dcm-master/application.apx
     1  apex/dcm-master/pages/p00001-home.apx
     5  apex/dcm-master/pages/p09998-change_password.apx
     6  apex/dcm-master/pages/p09999-login.apx
     4  apex/dcm-master/shared-components/app-computations.apx
     1  apex/dcm-master/shared-components/app-items.apx
    22  apex/dcm-master/shared-components/app-processes.apx
     6  apex/dcm-master/shared-components/authentications.apx
     6  apex/dcm-master/shared-components/authorizations.apx
     2  apex/dcm-master/shared-components/static-files.apx
   103  apex/dcm-master/shared-components/static-files/dcm-login.1.2.3.min.css
    16  apex/dcm-master/shared-components/static-files/dcm-theme.css
     9  apex/dcm-portal/application.apx
    20  apex/dcm-portal/pages/p00001-home.apx
     5  apex/dcm-portal/pages/p09998-change_password.apx
     6  apex/dcm-portal/pages/p09999-login.apx
     5  apex/dcm-portal/shared-components/app-computations.apx
     2  apex/dcm-portal/shared-components/app-items.apx
    28  apex/dcm-portal/shared-components/app-processes.apx
     7  apex/dcm-portal/shared-components/authentications.apx
     4  apex/dcm-portal/shared-components/authorizations.apx
     2  apex/dcm-portal/shared-components/build-options.apx
     1  apex/dcm-portal/shared-components/static-files.apx
   103  apex/dcm-portal/shared-components/static-files/dcm-login.1.2.3.min.css
   304  apex/dcm-portal/shared-components/static-files/portal.1.2.3.min.css
    15  apex/dcm-portal/shared-components/static-files/portal.1.2.3.min.js
   110  assets/css/dcm-login.css
    16  assets/css/dcm-theme.css
   311  assets/css/portal.css
   103  assets/dist/dcm-login.1.2.3.min.css
   304  assets/dist/portal.1.2.3.min.css
    15  assets/dist/portal.1.2.3.min.js
    17  assets/js/portal.js
    61  database/data/dcm_app_data.sql
     2  database/data/dcm_brand_asset_data.sql
    13  database/data/dcm_config_param_data.sql
     8  database/data/dcm_config_param_phase_02_data.sql
     2  database/data/dcm_config_param_phase_03_data.sql
     6  database/data/dcm_menu_category_data.sql
   561  database/data/dcm_menu_data.sql
     4  database/data/dcm_menu_display_data.sql
     4  database/data/dcm_menu_position_data.sql
   196  database/data/dcm_role_app_data.sql
     5  database/data/dcm_role_data.sql
    53  database/data/dcm_theme_token_data.sql
     5  database/data/dcm_theme_token_phase_03_data.sql
     5  database/data/dcm_user_data.sql
    13  database/data/dcm_user_role_data.sql
    23  database/ddl/changes/phase_02_dcm_user_login.sql
     4  database/ddl/constraints/dcm_ck_app_apex_app_alias.sql
     4  database/ddl/constraints/dcm_ck_app_home_page_alias.sql
     4  database/ddl/constraints/dcm_ck_menu_apex_page_alias.sql
    31  database/ddl/tables/dcm_activity_log.sql
    29  database/ddl/tables/dcm_app.sql
    23  database/ddl/tables/dcm_brand_asset.sql
    22  database/ddl/tables/dcm_config_param.sql
    17  database/ddl/tables/dcm_error_log.sql
    35  database/ddl/tables/dcm_menu.sql
    20  database/ddl/tables/dcm_menu_category.sql
    19  database/ddl/tables/dcm_menu_display.sql
    19  database/ddl/tables/dcm_menu_position.sql
    21  database/ddl/tables/dcm_role.sql
    28  database/ddl/tables/dcm_role_app.sql
    27  database/ddl/tables/dcm_theme_token.sql
    24  database/ddl/tables/dcm_user.sql
    42  database/ddl/tables/dcm_user_pref.sql
    28  database/ddl/tables/dcm_user_role.sql
     4  database/ddl/views/dcm_most_used_app_v.sql
     5  database/ddl/views/dcm_recent_page_v.sql
     5  database/ddl/views/dcm_user_app_v.sql
     4  database/ddl/views/dcm_user_menu_v.sql
     2  database/install/dev_remove_test_logo.sql
     6  database/install/dev_set_test_logo.sql
    76  database/install/install_phase_01.sql
    26  database/install/install_phase_02_db.sql
    14  database/install/install_phase_03_db.sql
     3  database/install/set_initial_passwords.sql
    33  database/install/uninstall_phase_01.sql
    52  database/packages/dcm_auth_pkg.pkb
    10  database/packages/dcm_auth_pkg.pks
    27  database/packages/dcm_config_pkg.pkb
     9  database/packages/dcm_config_pkg.pks
     7  database/packages/dcm_log_pkg.pkb
     7  database/packages/dcm_log_pkg.pks
   135  database/packages/dcm_portal_pkg.pkb
    40  database/packages/dcm_portal_pkg.pks
    72  database/packages/dcm_portal_ui_pkg.pkb
    16  database/packages/dcm_portal_ui_pkg.pks
    67  database/tests/phase_01_tests.sql
   162  database/tests/phase_02_db_tests.sql
    61  database/tests/phase_03_db_tests.sql
     6  database/tests/phase_03_xss_cleanup.sql
     6  database/tests/phase_03_xss_setup.sql
     2  docs/00-project-overview.md
    11  docs/01-phase-plan.md
    80  docs/02-architecture.md
    21  docs/03-coding-standards.md
     5  docs/04-environment-setup.md
    12  docs/05-functional-spec.md
     1  docs/change-requests.md
   115  docs/phases/phase-04-app-menu-shell/README.md
    11  docs/phases/phase-04-app-menu-shell/test-plan.md
     1  tools/backup/baseline_counts.sql
    13  tools/build-assets.sh
    10  tools/generate_placeholder_pages.py
     5  tools/logs/apex_import.log
     1  tools/test/README.md
     1  tools/test/counts.sh
    12  tools/test/run_smoke.js

## Files and folders renamed (62)
apex/dcm-fin -> apex/demo-fin
apex/dcm-fin/shared-components/static-files/dcm-login.1.2.3.min.css -> apex/dcm-fin/shared-components/static-files/ptl-login.1.2.3.min.css
apex/dcm-fin/shared-components/static-files/dcm-theme.css -> apex/dcm-fin/shared-components/static-files/ptl-theme.css
apex/dcm-inv -> apex/demo-inv
apex/dcm-inv/shared-components/static-files/dcm-login.1.2.3.min.css -> apex/dcm-inv/shared-components/static-files/ptl-login.1.2.3.min.css
apex/dcm-inv/shared-components/static-files/dcm-theme.css -> apex/dcm-inv/shared-components/static-files/ptl-theme.css
apex/dcm-master -> apex/ptl-master
apex/dcm-master/shared-components/static-files/dcm-login.1.2.3.min.css -> apex/dcm-master/shared-components/static-files/ptl-login.1.2.3.min.css
apex/dcm-master/shared-components/static-files/dcm-theme.css -> apex/dcm-master/shared-components/static-files/ptl-theme.css
apex/dcm-portal -> apex/ptl-portal
apex/dcm-portal/shared-components/static-files/dcm-login.1.2.3.min.css -> apex/dcm-portal/shared-components/static-files/ptl-login.1.2.3.min.css
assets/css/dcm-login.css -> assets/css/ptl-login.css
assets/css/dcm-theme.css -> assets/css/ptl-theme.css
assets/dist/dcm-login.1.2.3.min.css -> assets/dist/ptl-login.1.2.3.min.css
database/data/dcm_app_data.sql -> database/data/ptl_app_data.sql
database/data/dcm_brand_asset_data.sql -> database/data/ptl_brand_asset_data.sql
database/data/dcm_config_param_data.sql -> database/data/ptl_config_param_data.sql
database/data/dcm_config_param_phase_02_data.sql -> database/data/ptl_config_param_phase_02_data.sql
database/data/dcm_config_param_phase_03_data.sql -> database/data/ptl_config_param_phase_03_data.sql
database/data/dcm_menu_category_data.sql -> database/data/ptl_menu_category_data.sql
database/data/dcm_menu_data.sql -> database/data/ptl_menu_data.sql
database/data/dcm_menu_display_data.sql -> database/data/ptl_menu_display_data.sql
database/data/dcm_menu_position_data.sql -> database/data/ptl_menu_position_data.sql
database/data/dcm_role_app_data.sql -> database/data/ptl_role_app_data.sql
database/data/dcm_role_data.sql -> database/data/ptl_role_data.sql
database/data/dcm_theme_token_data.sql -> database/data/ptl_theme_token_data.sql
database/data/dcm_theme_token_phase_03_data.sql -> database/data/ptl_theme_token_phase_03_data.sql
database/data/dcm_user_data.sql -> database/data/ptl_user_data.sql
database/data/dcm_user_role_data.sql -> database/data/ptl_user_role_data.sql
database/ddl/changes/phase_02_dcm_user_login.sql -> database/ddl/changes/phase_02_ptl_user_login.sql
database/ddl/constraints/dcm_ck_app_apex_app_alias.sql -> database/ddl/constraints/ptl_ck_app_apex_app_alias.sql
database/ddl/constraints/dcm_ck_app_home_page_alias.sql -> database/ddl/constraints/ptl_ck_app_home_page_alias.sql
database/ddl/constraints/dcm_ck_menu_apex_page_alias.sql -> database/ddl/constraints/ptl_ck_menu_apex_page_alias.sql
database/ddl/tables/dcm_activity_log.sql -> database/ddl/tables/ptl_activity_log.sql
database/ddl/tables/dcm_app.sql -> database/ddl/tables/ptl_app.sql
database/ddl/tables/dcm_brand_asset.sql -> database/ddl/tables/ptl_brand_asset.sql
database/ddl/tables/dcm_config_param.sql -> database/ddl/tables/ptl_config_param.sql
database/ddl/tables/dcm_error_log.sql -> database/ddl/tables/ptl_error_log.sql
database/ddl/tables/dcm_menu.sql -> database/ddl/tables/ptl_menu.sql
database/ddl/tables/dcm_menu_category.sql -> database/ddl/tables/ptl_menu_category.sql
database/ddl/tables/dcm_menu_display.sql -> database/ddl/tables/ptl_menu_display.sql
database/ddl/tables/dcm_menu_position.sql -> database/ddl/tables/ptl_menu_position.sql
database/ddl/tables/dcm_role.sql -> database/ddl/tables/ptl_role.sql
database/ddl/tables/dcm_role_app.sql -> database/ddl/tables/ptl_role_app.sql
database/ddl/tables/dcm_theme_token.sql -> database/ddl/tables/ptl_theme_token.sql
database/ddl/tables/dcm_user.sql -> database/ddl/tables/ptl_user.sql
database/ddl/tables/dcm_user_pref.sql -> database/ddl/tables/ptl_user_pref.sql
database/ddl/tables/dcm_user_role.sql -> database/ddl/tables/ptl_user_role.sql
database/ddl/views/dcm_most_used_app_v.sql -> database/ddl/views/ptl_most_used_app_v.sql
database/ddl/views/dcm_recent_page_v.sql -> database/ddl/views/ptl_recent_page_v.sql
database/ddl/views/dcm_user_app_v.sql -> database/ddl/views/ptl_user_app_v.sql
database/ddl/views/dcm_user_menu_v.sql -> database/ddl/views/ptl_user_menu_v.sql
database/packages/dcm_auth_pkg.pkb -> database/packages/ptl_auth_pkg.pkb
database/packages/dcm_auth_pkg.pks -> database/packages/ptl_auth_pkg.pks
database/packages/dcm_config_pkg.pkb -> database/packages/ptl_config_pkg.pkb
database/packages/dcm_config_pkg.pks -> database/packages/ptl_config_pkg.pks
database/packages/dcm_log_pkg.pkb -> database/packages/ptl_log_pkg.pkb
database/packages/dcm_log_pkg.pks -> database/packages/ptl_log_pkg.pks
database/packages/dcm_portal_pkg.pkb -> database/packages/ptl_portal_pkg.pkb
database/packages/dcm_portal_pkg.pks -> database/packages/ptl_portal_pkg.pks
database/packages/dcm_portal_ui_pkg.pkb -> database/packages/ptl_portal_ui_pkg.pkb
database/packages/dcm_portal_ui_pkg.pks -> database/packages/ptl_portal_ui_pkg.pks

## Uncovered lines (0): still contain "dcm", no rule and no allow-list entry covers them

## Binary files skipped (29)
apex/dcm-fin/shared-components/static-files/Inter-latin-wght.woff2
apex/dcm-fin/shared-components/static-files/Montserrat-latin-wght.woff2
apex/dcm-fin/shared-components/static-files/icons/app-icon-144-rounded.png
apex/dcm-fin/shared-components/static-files/icons/app-icon-192.png
apex/dcm-fin/shared-components/static-files/icons/app-icon-256-rounded.png
apex/dcm-fin/shared-components/static-files/icons/app-icon-32.png
apex/dcm-fin/shared-components/static-files/icons/app-icon-512.png
apex/dcm-inv/shared-components/static-files/Inter-latin-wght.woff2
apex/dcm-inv/shared-components/static-files/Montserrat-latin-wght.woff2
apex/dcm-inv/shared-components/static-files/icons/app-icon-144-rounded.png
apex/dcm-inv/shared-components/static-files/icons/app-icon-192.png
apex/dcm-inv/shared-components/static-files/icons/app-icon-256-rounded.png
apex/dcm-inv/shared-components/static-files/icons/app-icon-32.png
apex/dcm-inv/shared-components/static-files/icons/app-icon-512.png
apex/dcm-master/shared-components/static-files/Inter-latin-wght.woff2
apex/dcm-master/shared-components/static-files/Montserrat-latin-wght.woff2
apex/dcm-master/shared-components/static-files/icons/app-icon-144-rounded.png
apex/dcm-master/shared-components/static-files/icons/app-icon-192.png
apex/dcm-master/shared-components/static-files/icons/app-icon-256-rounded.png
apex/dcm-master/shared-components/static-files/icons/app-icon-32.png
apex/dcm-master/shared-components/static-files/icons/app-icon-512.png
apex/dcm-portal/shared-components/static-files/Inter-latin-wght.woff2
apex/dcm-portal/shared-components/static-files/Montserrat-latin-wght.woff2
apex/dcm-portal/shared-components/static-files/icons/app-icon-144-rounded.png
apex/dcm-portal/shared-components/static-files/icons/app-icon-192.png
apex/dcm-portal/shared-components/static-files/icons/app-icon-256-rounded.png
apex/dcm-portal/shared-components/static-files/icons/app-icon-32.png
apex/dcm-portal/shared-components/static-files/icons/app-icon-512.png
docs/standards/oracle-plsql-apex-coding-standards.pdf

## Applied (task T14, 2026-12-03)
`python3 tools/rename_module.py --apply` printed the same counts as this dry run (4,464 replacements in 159 files, 62 renames, 0 uncovered lines); a second dry run after it reports 0 files, 0 renames, 0 uncovered lines (idempotent). Then: `assets/VERSION` 1.2.3 -> 1.3.0, `tools/build-assets.sh` rebuilt `assets/dist/*.1.3.0.min.*` and copied them into the four applications, the old 1.2.3 files were removed and the file references in the `application.apx` and `static-files.apx` files updated. Safe-point tag `before-rename` was set before the change. Folders: `apex/ptl-master`, `apex/ptl-portal`, `apex/demo-fin`, `apex/demo-inv`.
