-- proof_setup.sql - TEST ONLY: prepares the upgrade proof (Phase 03b T41). Run as the portal schema, stdin closed.
-- Saves the audit state of the two rows the proof will touch, adds a temporary user with a preference row, a disabled
-- test hook and a change log row (so that every
-- client table holds a row), and stores a 1 KB test logo in ptl_brand_asset (the audit trigger is disabled for that one
-- statement so that the audit columns stay as they are). proof_cleanup.sql undoes all of it exactly.
set define off
set feedback off
whenever sqlerror exit failure rollback
-- Autonomous Database may run DML in parallel (ORA-12838 on a second statement on the same table)
alter session disable parallel dml;
create table zz_upg_proof_save (
   what        varchar2(30 char) primary key,
   param_value varchar2(4000 char),
   row_version number,
   updated_by  varchar2(255 char),
   updated_at  timestamp with local time zone
);
insert into zz_upg_proof_save (what, param_value, row_version, updated_by, updated_at)
select 'PARAM', cp.param_value, cp.row_version, cp.updated_by, cp.updated_at
  from ptl_config_param cp where cp.param_code = 'RECENT_PAGE_COUNT';
insert into zz_upg_proof_save (what, row_version, updated_by, updated_at)
select 'LOGO', ba.row_version, ba.updated_by, ba.updated_at
  from ptl_brand_asset ba where ba.asset_code = 'HEADER_LOGO';
commit;
insert into ptl_user (user_name, full_name) values ('ZZ_UPG_USER', 'Upgrade proof user');
insert into ptl_user_pref (user_id, app_id, position_code, display_code)
select u.id, null, 'TOP', 'ICON_LABEL' from ptl_user u where u.user_name = 'ZZ_UPG_USER';
commit;
-- module-v1 STEP 6: the two client tables of upgrade 0009 that are empty in DEV get one test row each: a disabled hook
-- (never run; check C-08 looks at enabled hooks only) and one change log row
insert into ptl_hook (hook_point_code, procedure_name, run_seq, is_enabled)
values ('POST_AUTH', 'zz_upg_probe_pkg.noop', 99999, 'N');
insert into ptl_change_log (changed_by, source_code, table_name, business_key, action_code)
values ('ZZ_UPG_USER', 'ZZ_UPG_PROOF', 'PTL_HOOK', 'ZZ_UPG_PROOF', 'CREATE');
commit;
alter trigger ptl_brand_asset_biu disable;
update ptl_brand_asset set content = utl_raw.cast_to_raw(rpad('x', 1000, 'x')) where asset_code = 'HEADER_LOGO';
commit;
alter trigger ptl_brand_asset_biu enable;
create table acme_zz_client_probe (id number, v varchar2(10 char));
insert into acme_zz_client_probe values (1, 'a');
commit;
select 'SETUP rows: ' || (select count(*) from ptl_user_pref) || ' preference row(s), logo bytes '
       || (select dbms_lob.getlength(content) from ptl_brand_asset where asset_code = 'HEADER_LOGO') from dual;
