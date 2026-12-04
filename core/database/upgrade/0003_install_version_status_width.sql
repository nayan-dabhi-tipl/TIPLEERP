-- 0003_install_version_status_width.sql - room for the status ROLLED_BACK (Phase 03c, DEF-03c-01; 0002 added the value).
-- module_version: 1.0.2
-- Control table only (class C); the column only gets wider.

-- c06-allow: widen status from 10 to 20 characters for ROLLED_BACK (11 characters)
alter table ptl_install_version modify (status varchar2(20 char));
