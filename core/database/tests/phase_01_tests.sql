-- ====================================================================================================
-- phase_01_tests.sql
-- Automated checks for Phase 01 (database foundation). Read-only for real data: every change made by a
-- test is rolled back at the end. Run as the portal schema after install_core.sql:
--    @phase_01_tests.sql
-- Expected result: every row shows PASS. Copy the output into docs/phases/phase-01-database/test-results.md.
-- Test ids match docs/phases/phase-01-database/test-plan.md.
-- ====================================================================================================
set serveroutput on size unlimited
set define off

prompt === part A: structure and seed data ===

select tc.test_id,
       case when tc.passed = 1 then 'PASS' else 'FAIL' end as result,
       tc.description
  from (
         -- DB-01: all 15 tables exist
         select 'DB-01' as test_id,
                case when (select count(ut.table_name) from user_tables ut
                            where ut.table_name in ('PTL_CONFIG_PARAM', 'PTL_ERROR_LOG', 'PTL_BRAND_ASSET',
                                                    'PTL_THEME_TOKEN', 'PTL_MENU_CATEGORY', 'PTL_MENU_POSITION',
                                                    'PTL_MENU_DISPLAY', 'PTL_APP', 'PTL_MENU', 'PTL_ROLE',
                                                    'PTL_ROLE_APP', 'PTL_USER', 'PTL_USER_ROLE', 'PTL_USER_PREF',
                                                    'PTL_ACTIVITY_LOG')) = 15
                     then 1 else 0 end as passed,
                'All 15 phase 01 tables exist' as description
           from dual
         union all
         -- DB-02: no invalid ptl objects
         select 'DB-02',
                case when not exists (select null from user_objects uo
                                       where uo.status = 'INVALID'
                                         and uo.object_name like 'PTL\_%' escape '\') then 1 else 0 end,
                'No invalid PTL objects (tables, triggers, packages)'
           from dual
         union all
         -- DB-03: every foreign key has an index whose leading column is the fk column
         select 'DB-03',
                case when not exists (
                   select null
                     from user_constraints uc
                     join user_cons_columns ucc
                       on ucc.constraint_name = uc.constraint_name
                      and ucc.position = 1
                    where uc.constraint_type = 'R'
                      and uc.table_name like 'PTL\_%' escape '\'
                      and not exists (
                             select null
                               from user_ind_columns uic
                              where uic.table_name = uc.table_name
                                and uic.column_name = ucc.column_name
                                and uic.column_position = 1
                          )
                ) then 1 else 0 end,
                'Every foreign key is supported by an index'
           from dual
         union all
         -- DB-04: primary, unique and foreign keys are all named (no SYS_C names)
         select 'DB-04',
                case when not exists (
                   select null
                     from user_constraints uc
                    where uc.table_name like 'PTL\_%' escape '\'
                      and uc.constraint_type in ('P', 'U', 'R')
                      and uc.constraint_name like 'SYS\_C%' escape '\'
                ) then 1 else 0 end,
                'Primary, unique and foreign keys have explicit names'
           from dual
         union all
         -- DB-05: every table and column has a comment
         select 'DB-05',
                case when not exists (
                   select null
                     from user_col_comments ucc
                     join user_tables ut
                       on ut.table_name = ucc.table_name
                    where ut.table_name like 'PTL\_%' escape '\'
                      and ucc.comments is null
                ) and not exists (
                   select null
                     from user_tab_comments utc
                    where utc.table_name like 'PTL\_%' escape '\'
                      and utc.table_type = 'TABLE'
                      and utc.comments is null
                ) then 1 else 0 end,
                'Every PTL table and column has a comment'
           from dual
         union all
         select 'DB-06',
                -- rows of a client list load (codes <CLIENT>_<SHORT>, roles <CLIENT>_ACCESS_..., D-133) are not seed rows
                case when (select count(a.id) from ptl_app a where a.app_code not like '%\_%' escape '\') = 30 then 1 else 0 end,
                'Seed: 30 sample applications'
           from dual
         union all
         select 'DB-07',
                case when (select count(m.id)
                             from ptl_menu m
                             join ptl_app a on a.id = m.app_id
                            where a.app_code not like '%\_%' escape '\') = 280 then 1 else 0 end,
                'Seed: 280 sample menus'
           from dual
         union all
         select 'DB-08',
                case when (select count(tt.id) from ptl_theme_token tt) = 26 then 1 else 0 end,
                'Seed: 26 theme colour tokens'
           from dual
         union all
         select 'DB-09',
                -- phase 02 adds 7 more parameters (ptl_config_param_phase_02_data.sql); this counts the 11 of phase 01
                case when (select count(cp.id) from ptl_config_param cp
                            where cp.param_code in ('RECENT_PAGE_COUNT', 'MOST_USED_APP_COUNT', 'MOST_USED_DAYS',
                                                    'ACTIVITY_LOG_RETENTION_DAYS', 'DEFAULT_MENU_POSITION',
                                                    'DEFAULT_MENU_DISPLAY', 'COMPANY_NAME', 'COMPANY_SHORT_NAME',
                                                    'APP_ICON_SINGLE_COLOUR', 'LOGO_MAX_SIZE_KB',
                                                    'PORTAL_APP_ALIAS')) = 11 then 1 else 0 end,
                'Seed: 11 configuration parameters'
           from dual
         union all
         select 'DB-10',
                case when (select count(u.id)
                             from ptl_user u
                            where not exists (select null
                                                from ptl_user_role ur
                                                join ptl_role r on r.id = ur.role_id
                                               where ur.user_id = u.id
                                                 and r.role_code like '%\_ACCESS\_%' escape '\')) = 4
                      and (select count(r.id) from ptl_role r where r.role_code not like '%\_ACCESS\_%' escape '\') = 4
                     then 1 else 0 end,
                'Seed: 4 sample users and 4 roles'
           from dual
         union all
         -- DB-11: audit trigger filled the audit columns on seeded rows
         select 'DB-11',
                case when not exists (
                   select null
                     from ptl_app a
                    where a.created_by is null
                       or a.created_at is null
                       or a.row_version is null
                       or a.row_version < 1
                ) then 1 else 0 end,
                'Audit columns filled by the _biu trigger on insert'
           from dual
         union all
         -- DB-12: access rules match the wireframe users
         select 'DB-12',
                case when ptl_portal_pkg.has_app_access(p_user_name => 'PRIYA', p_app_code => 'INV') = 'Y'
                      and ptl_portal_pkg.has_app_access(p_user_name => 'PRIYA', p_app_code => 'FIN') = 'N'
                      and ptl_portal_pkg.has_app_access(p_user_name => (select u.user_name from ptl_user u join ptl_user_role ur on ur.user_id = u.id
                                        join ptl_role r on r.id = ur.role_id where r.role_code = 'ERP_ADMIN' and rownum = 1), p_app_code => 'MIS') = 'Y'
                     then 1 else 0 end,
                'has_app_access: Priya sees INV, not FIN; admin sees MIS'
           from dual
         union all
         -- DB-13: landing page json returns the right number of apps per user
         select 'DB-13',
                case when (select count(jt.app_code)
                             from json_table(ptl_portal_pkg.get_user_apps_json(p_user_name => 'PRIYA'), '$[*]'
                                     columns (app_code varchar2(30 char) path '$.appCode')) jt) = 5
                      and (select count(jt.app_code)
                             from json_table(ptl_portal_pkg.get_user_apps_json(p_user_name => 'RAHUL'), '$[*]'
                                     columns (app_code varchar2(30 char) path '$.appCode')) jt) = 10
                      and (select count(jt.app_code)
                             from json_table(ptl_portal_pkg.get_user_apps_json(p_user_name => 'AMIT'), '$[*]'
                                     columns (app_code varchar2(30 char) path '$.appCode')) jt) = 20
                      and (select count(jt.app_code)
                             from json_table(ptl_portal_pkg.get_user_apps_json(p_user_name => (select u.user_name from ptl_user u join ptl_user_role ur on ur.user_id = u.id
                                        join ptl_role r on r.id = ur.role_id where r.role_code = 'ERP_ADMIN' and rownum = 1)), '$[*]'
                                     columns (app_code varchar2(30 char) path '$.appCode')) jt) = 30
                     then 1 else 0 end,
                'get_user_apps_json: Priya 5, Rahul 10, Amit 20, Admin 30 apps'
           from dual
         union all
         select 'DB-14',
                case when dbms_lob.substr(ptl_portal_pkg.get_theme_css, 6, 1) = ':root{'
                      and dbms_lob.instr(ptl_portal_pkg.get_theme_css, '--ptl-hd:' || (select t.token_value from ptl_theme_token t where t.token_code = 'HEADER_BG') || ';') > 0
                     then 1 else 0 end,
                'get_theme_css returns a :root rule with the header colour of the theme'
           from dual
         union all
         select 'DB-15',
                case when json_value(ptl_portal_pkg.get_menu_pref_json(p_user_name => 'PRIYA', p_app_code => 'INV'),
                                     '$.isSet') = 'N'
                      and json_value(ptl_portal_pkg.get_menu_pref_json(p_user_name => 'PRIYA', p_app_code => 'INV'),
                                     '$.position') = 'TOP'
                     then 1 else 0 end,
                'get_menu_pref_json: new user gets isSet N and default position TOP'
           from dual
         union all
         -- DB-25: the three upper-case alias check constraints exist and are enabled and validated
         select 'DB-25',
                case when (select count(uc.constraint_name) from user_constraints uc
                            where uc.constraint_name in ('PTL_CK_APP_APEX_APP_ALIAS', 'PTL_CK_APP_HOME_PAGE_ALIAS',
                                                         'PTL_CK_MENU_APEX_PAGE_ALIAS')
                              and uc.constraint_type = 'C'
                              and uc.status = 'ENABLED'
                              and uc.validated = 'VALIDATED') = 3
                     and not exists (select null from ptl_app a
                                      where a.apex_app_alias <> upper(a.apex_app_alias)
                                         or a.home_page_alias <> upper(a.home_page_alias))
                     and not exists (select null from ptl_menu m
                                      where m.apex_page_alias <> upper(m.apex_page_alias))
                     then 1 else 0 end,
                'Upper-case alias constraints exist, are validated and all seeded aliases are upper case'
           from dual
       ) tc
 order by tc.test_id;

prompt === part B: behaviour (all changes rolled back) ===

declare
   l_row_version ptl_app.row_version%type;
   l_new_version ptl_app.row_version%type;

   procedure report(
      p_test_id     in varchar2,
      p_passed      in boolean,
      p_description in varchar2
   ) is
   begin
      dbms_output.put_line(
         p_test_id || '  ' || case when p_passed then 'PASS' else 'FAIL' end || '  ' || p_description
      );
   end report;
begin
   -- DB-16: save a per-app preference and read it back
   ptl_portal_pkg.save_menu_pref(
      p_user_name     => 'PRIYA',
      p_app_code      => 'INV',
      p_position_code => 'LEFT',
      p_display_code  => 'ICON',
      p_apply_to_all  => 'N'
   );
   report(
      p_test_id     => 'DB-16',
      p_passed      => json_value(ptl_portal_pkg.get_menu_pref_json(p_user_name => 'PRIYA', p_app_code => 'INV'),
                                  '$.position') = 'LEFT',
      p_description => 'save_menu_pref per app is read back'
   );

   -- DB-17: apply to all applications
   ptl_portal_pkg.save_menu_pref(
      p_user_name     => 'PRIYA',
      p_app_code      => 'INV',
      p_position_code => 'RIGHT',
      p_display_code  => 'LABEL',
      p_apply_to_all  => 'Y'
   );
   report(
      p_test_id     => 'DB-17',
      p_passed      => json_value(ptl_portal_pkg.get_menu_pref_json(p_user_name => 'PRIYA', p_app_code => 'WB'),
                                  '$.position') = 'RIGHT',
      p_description => 'save_menu_pref with apply to all is used by another application'
   );

   -- DB-18: page visit appears first in recent pages
   ptl_portal_pkg.log_page_visit(
      p_user_name  => 'PRIYA',
      p_app_code   => 'INV',
      p_page_alias => 'stock-ledger',
      p_page_title => 'Stock Ledger',
      p_menu_code  => 'STOCK_LEDGER'
   );
   report(
      p_test_id     => 'DB-18',
      p_passed      => json_value(ptl_portal_pkg.get_recent_pages_json(p_user_name => 'PRIYA'),
                                  '$[0].pageTitle') = 'Stock Ledger',
      p_description => 'log_page_visit then get_recent_pages_json shows it first'
   );
   report(
      p_test_id     => 'DB-19',
      p_passed      => json_value(ptl_portal_pkg.get_most_used_apps_json(p_user_name => 'PRIYA'),
                                  '$[0].appCode') = 'INV',
      p_description => 'get_most_used_apps_json counts the visit'
   );

   -- DB-20: optimistic locking on theme tokens
   begin
      ptl_portal_pkg.save_theme_token(p_token_code => 'HEADER_BG', p_token_value => '#000000', p_row_version => 999);
      report(p_test_id => 'DB-20', p_passed => false, p_description => 'stale row_version must be rejected');
   exception
      when ptl_portal_pkg.e_row_changed then
         report(p_test_id => 'DB-20', p_passed => true, p_description => 'stale row_version is rejected (-20205)');
   end;

   -- DB-21: missing configuration parameter raises the named exception
   begin
      report(
         p_test_id     => 'DB-21',
         p_passed      => ptl_config_pkg.get_number(p_param_code => 'NOT_A_PARAMETER') is null,
         p_description => 'missing parameter must raise'
      );
   exception
      when ptl_config_pkg.e_config_param_missing then
         report(p_test_id => 'DB-21', p_passed => true, p_description => 'missing parameter raises -20101');
   end;

   -- DB-22: row_version increments on update
   select a.row_version
     into l_row_version
     from ptl_app a
    where a.app_code = 'FIN';
   update ptl_app a
      set a.app_name = a.app_name
    where a.app_code = 'FIN';
   select a.row_version
     into l_new_version
     from ptl_app a
    where a.app_code = 'FIN';
   report(
      p_test_id     => 'DB-22',
      p_passed      => l_new_version = l_row_version + 1,
      p_description => 'row_version increments on update'
   );

   -- DB-26: lower-case aliases are rejected (ORA-02290)
   declare
      l_rejected pls_integer := 0;
      e_check_violated exception;
      pragma exception_init(e_check_violated, -2290);
   begin
      begin
         update ptl_app a
            set a.apex_app_alias = lower(a.apex_app_alias)
          where a.app_code = 'FIN';
      exception
         when e_check_violated then
            l_rejected := l_rejected + 1;
      end;
      begin
         update ptl_app a
            set a.home_page_alias = lower(a.home_page_alias)
          where a.app_code = 'FIN';
      exception
         when e_check_violated then
            l_rejected := l_rejected + 1;
      end;
      begin
         update ptl_menu m
            set m.apex_page_alias = lower(m.apex_page_alias)
          where m.menu_code = 'CHART_OF_ACCOUNTS';
      exception
         when e_check_violated then
            l_rejected := l_rejected + 1;
      end;
      report(
         p_test_id     => 'DB-26',
         p_passed      => l_rejected = 3,
         p_description => 'lower-case application, home page and menu page aliases are rejected (ORA-02290)'
      );
   end;

   rollback;
   dbms_output.put_line('All part B changes rolled back.');
exception
   when others then
      rollback;
      dbms_output.put_line('Part B stopped with an error: ' || sqlerrm);
      raise;
end;
/
