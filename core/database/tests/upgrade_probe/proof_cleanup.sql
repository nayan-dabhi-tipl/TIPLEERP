-- proof_cleanup.sql - TEST ONLY: undoes the upgrade proof exactly (Phase 03b T41). Safe to run twice, also after an
-- interrupted proof. Run as the portal schema, stdin closed. The audit triggers of the touched tables and the
-- insert-only
-- trigger of ptl_install_version are disabled only inside this script and enabled again at the end, also after an
-- error.
-- The one allowed deletion in ptl_install_version: rows whose script name starts with zz_probe/.
set define off
set serveroutput on size unlimited
set feedback off
declare
   l_failed boolean := false;
   l_error  varchar2(500 char);
   l_exists pls_integer;

   procedure triggers(p_state in varchar2) is
   begin
      for t in (select trigger_name from user_triggers
                 where trigger_name in ('PTL_INSTALL_VERSION_BUD', 'PTL_CONFIG_PARAM_BIU', 'PTL_BRAND_ASSET_BIU',
                                        'PTL_USER_PREF_BIU', 'PTL_USER_BIU', 'PTL_USER_ROLE_BIU'))
      loop
         execute immediate 'alter trigger ' || dbms_assert.simple_sql_name(t.trigger_name) || ' ' || p_state;
      end loop;
   end triggers;

   procedure drop_if_exists(p_table in varchar2) is
   begin
      select count(*) into l_exists from user_tables where table_name = upper(p_table);
      if l_exists > 0 then
         execute immediate 'drop table ' || dbms_assert.simple_sql_name(p_table) || ' purge';
      end if;
   end drop_if_exists;
begin
   triggers('disable');
   begin
      delete from ptl_install_version where script_name like 'zz\_probe/%' escape '\';
      delete from ptl_config_param where param_code = 'ZZ_PROBE';
      select count(*) into l_exists from user_tables where table_name = 'ZZ_UPG_PROOF_SAVE';
      if l_exists > 0 then
         execute immediate 'update ptl_config_param cp'
            || ' set (cp.param_value, cp.row_version, cp.updated_by, cp.updated_at) ='
            || ' (select s.param_value, s.row_version, s.updated_by, s.updated_at'
            || ' from zz_upg_proof_save s where s.what = ''PARAM'')'
            || ' where cp.param_code = ''RECENT_PAGE_COUNT'''
            || ' and exists (select null from zz_upg_proof_save e where e.what = ''PARAM'')';
         execute immediate 'update ptl_brand_asset ba set ba.content = null,'
            || ' (ba.row_version, ba.updated_by, ba.updated_at) ='
            || ' (select s.row_version, s.updated_by, s.updated_at'
            || ' from zz_upg_proof_save s where s.what = ''LOGO'')'
            || ' where ba.asset_code = ''HEADER_LOGO'''
            || ' and exists (select null from zz_upg_proof_save e where e.what = ''LOGO'')';
      end if;
      delete from ptl_user_pref up where up.user_id in (select u.id from ptl_user u where u.user_name = 'ZZ_UPG_USER');
      delete from ptl_user_role ur where ur.user_id in (select u.id from ptl_user u where u.user_name = 'ZZ_UPG_USER');
      delete from ptl_user u where u.user_name = 'ZZ_UPG_USER';
      delete from ptl_hook h where h.procedure_name = 'zz_upg_probe_pkg.noop';
      delete from ptl_change_log cl where cl.source_code = 'ZZ_UPG_PROOF';
      -- module-v2b: the test rows of the two client tables that may be empty in DEV
      delete from ptl_app_logo al where al.file_name = 'zz-upg-proof.png';
      delete from ptl_theme_design_token t where t.theme_code = 'ZZ_UPG_THEME';
      delete from ptl_theme_variant t where t.theme_code = 'ZZ_UPG_THEME';
      delete from ptl_theme t where t.theme_code = 'ZZ_UPG_THEME';
      commit;
   exception
      when others then
         rollback;
         l_failed := true;
         l_error := sqlerrm;
   end;
   triggers('enable');
   drop_if_exists('ptl_zz_upg_probe');
   drop_if_exists('zz_upg_proof_save');
   drop_if_exists('acme_zz_client_probe');
   ptl_config_pkg.refresh_cache;
   dbms_output.put_line(case when l_failed then 'CLEANUP FAILED: ' || l_error else 'CLEANUP done' end);
end;
/
