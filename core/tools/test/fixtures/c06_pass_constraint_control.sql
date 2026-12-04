-- expect: PASS
-- module_version: 9.9.9
-- c06-allow: constraint the status list of the control table gets one more value
alter table ptl_install_version drop constraint ptl_ck_install_version_status;
alter table ptl_install_version add constraint ptl_ck_install_version_status check (status in ('OK', 'FAILED', 'ROLLED_BACK'));
