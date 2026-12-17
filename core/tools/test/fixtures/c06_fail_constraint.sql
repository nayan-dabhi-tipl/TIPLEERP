-- expect-rule: alter-drop 5
-- expect-rule: alter-drop 7
-- expect-rule: alter-drop 9
-- module_version: 9.9.9
alter table ptl_install_version drop constraint ptl_ck_install_version_status;
-- c06-allow: constraint a client table is never allowed
alter table ptl_app drop constraint ptl_uk_app_code;
-- c06-allow: constraint only constraints, not columns
alter table ptl_install_version drop column notes;
