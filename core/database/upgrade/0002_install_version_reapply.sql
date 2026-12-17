-- 0002_install_version_reapply.sql - the runner may apply replaceable code again (Phase 03c, DEF-03c-01).
-- module_version: 1.0.2
-- A package, view or trigger is applied again when its file differs from the LAST applied version, also when the file
-- goes back to an older text (a rollback). Every application is one row, so the business key becomes the script and
-- the time it was applied; rows of a version that was rolled back are kept and marked ROLLED_BACK (upgrade_core.py
-- --mark-rolled-back). Control table only (class C); no client data is touched. Status values now: OK, FAILED,
-- ROLLED_BACK; business key: script_name and applied_at.

-- c06-allow: constraint the status list gets ROLLED_BACK; the constraint is added again below
alter table ptl_install_version drop constraint ptl_ck_install_version_status;
alter table ptl_install_version add constraint ptl_ck_install_version_status
   check (status in ('OK', 'FAILED', 'ROLLED_BACK'));

-- c06-allow: constraint the same script and checksum may be applied more than once; replaced by script and time below
alter table ptl_install_version drop constraint ptl_uk_install_version_script;
alter table ptl_install_version add constraint ptl_uk_install_version_applied unique (script_name, applied_at);

