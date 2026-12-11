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
-- module-v2b: two more client tables may be empty in DEV; each gets one test row nobody sees: an application logo of an
-- inactive application (not shown in any page) and one design token of a temporary inactive theme ZZ_UPG_THEME
insert into ptl_app_logo (app_code, variant_code, file_name, mime_type, content, image_width, image_height)
select min(a.app_code), 'LIGHT', 'zz-upg-proof.png', 'image/png', utl_raw.cast_to_raw('zz'), 1, 1
  from ptl_app a
 where a.is_active = 'N'
   and not exists (select null from ptl_app_logo l where l.app_code = a.app_code)
having min(a.app_code) is not null;
insert into ptl_theme (theme_code, theme_name, theme_origin_code, is_active, display_seq)
values ('ZZ_UPG_THEME', 'ZZ upgrade proof', 'CLIENT', 'N', 99999);
insert into ptl_theme_variant (theme_code, mode_code, logo_plate_code) values ('ZZ_UPG_THEME', 'LIGHT', 'NONE');
insert into ptl_theme_design_token (theme_code, mode_code, token_code, token_value)
select 'ZZ_UPG_THEME', 'LIGHT', min(dt.token_code), 'transparent' from ptl_design_token dt;
commit;
alter trigger ptl_brand_asset_biu disable;
update ptl_brand_asset set content = utl_raw.cast_to_raw(rpad('x', 1000, 'x')) where asset_code = 'HEADER_LOGO';
commit;
alter trigger ptl_brand_asset_biu enable;
create table acme_zz_client_probe (id number, v varchar2(10 char));
insert into acme_zz_client_probe values (1, 'a');
commit;
-- module-v2b: only the preference rows of the temporary user are counted (demo users may hold saved menu choices)
select 'SETUP rows: ' || (select count(*) from ptl_user_pref up join ptl_user u on u.id = up.user_id
                           where u.user_name = 'ZZ_UPG_USER') || ' preference row(s), logo bytes '
       || (select dbms_lob.getlength(content) from ptl_brand_asset where asset_code = 'HEADER_LOGO') from dual;
