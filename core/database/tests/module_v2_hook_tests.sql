-- ====================================================================================================
-- module_v2_hook_tests.sql - the core flows call the client hook points (module-v2 PART C1, D-152), HK-01 to HK-14.
-- Run as the workspace schema from SQLcl, from this folder, with stdin closed:
--    sql -S -name <connection> @module_v2_hook_tests.sql < /dev/null
-- Makes a temporary client package zz_hook_test_pkg (a zz test object, CLAUDE.md section 10) with one procedure per hook
-- point, then in ONE transaction: a temporary user, role, application and two menus (ZZHK codes), CLIENT_PREFIXES = zz_,
-- the hooks and the switch HOOKS_ENABLED. Everything is rolled back at the end; the package is dropped and the error log
-- rows the failing test hooks wrote (autonomous, ptl_log_pkg) are removed. Proves that no hook, a disabled hook and the
-- switch off change nothing, and that enabled hooks act at each point and never break the core flow.
-- Row-count rule: run inside tools/test/counts.sh snapshot / compare. Expected: every line PASS.
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off

create or replace package zz_hook_test_pkg is
   g_visits pls_integer := 0;
   g_fail   varchar2(1 char) := 'N';
   procedure post_auth(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob,
                       p_result_json out clob);
   procedure menu_build(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob,
                        p_result_json out clob);
   procedure greeting(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob,
                      p_result_json out clob);
   procedure page_visit(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob,
                        p_result_json out clob);
end zz_hook_test_pkg;
/
create or replace package body zz_hook_test_pkg is
   procedure post_auth(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob,
                       p_result_json out clob) is
   begin
      if g_fail = 'Y' then
         raise_application_error(-20999, 'zz_hook_test_pkg failure');
      end if;
      p_result_json := case when p_user_name = 'ZZHK_DENY' then '{"deny":true,"message":"ZZ rule"}' else '{}' end;
   end post_auth;
   procedure menu_build(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob,
                        p_result_json out clob) is
   begin
      -- ZZHK_M1 is hidden; OTHER/NOT_GRANTED can not add anything
      p_result_json := '{"hideMenus":["ZZHK_APP/ZZHK_M1","OTHER/NOT_GRANTED","bad key"]}';
   end menu_build;
   procedure greeting(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob,
                      p_result_json out clob) is
   begin
      p_result_json := '{"figures":[{"label":"<b>Open</b> approvals","value":"7"},{"label":"Due","value":"2"},'
                       || '{"label":"Late","value":"1"},{"label":"Fourth","value":"9"}]}';
   end greeting;
   procedure page_visit(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob,
                        p_result_json out clob) is
   begin
      if g_fail = 'Y' then
         raise_application_error(-20999, 'zz_hook_test_pkg failure');
      end if;
      g_visits := g_visits + 1;
   end page_visit;
end zz_hook_test_pkg;
/

declare
   co_user  constant ptl_user.user_name%type := 'ZZHK_USER';
   co_app   constant ptl_app.app_code%type := 'ZZHK_APP';
   co_role  constant ptl_role.role_code%type := 'ZZHK_ROLE';

   l_user_id  number;
   l_role_id  number;
   l_app_id   number;
   l_category ptl_menu_category.category_code%type;
   l_base     clob;
   l_json     clob;
   l_figs     clob;
   l_denied   varchar2(1 char);
   l_message  varchar2(400 char);
   l_n        pls_integer;
   l_visits   pls_integer;
   l_fails    number;

   procedure report(p_test_id in varchar2, p_passed in boolean, p_description in varchar2) is
   begin
      dbms_output.put_line(
         p_test_id || '  ' || case when coalesce(p_passed, false) then 'PASS' else 'FAIL' end || '  ' || p_description
      );
   end report;

   procedure set_switch(p_value in varchar2) is
   begin
      update ptl_feature f set f.is_enabled = p_value where f.feature_code = 'HOOKS_ENABLED';
      ptl_feature_pkg.refresh_cache;
   end set_switch;

   function apps_json return clob is
   begin
      ptl_hook_pkg.prepare_menu_filter(p_user_name => co_user, p_app_code => co_app);
      return ptl_portal_pkg.get_user_apps_json(co_user);
   end apps_json;

   function menu_count(p_json in clob, p_menu in varchar2) return pls_integer is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from json_table(p_json, '$[*].categories[*].menus[*]' columns (code varchar2(60 char) path '$.code')) j
       where j.code = p_menu;
      return l_count;
   end menu_count;

   function visit_rows return pls_integer is
      l_count pls_integer;
   begin
      select count(*) into l_count from ptl_activity_log l where l.user_id = l_user_id;
      return l_count;
   end visit_rows;

   function same(p_a in clob, p_b in clob) return boolean is
   begin
      return dbms_lob.compare(p_a, p_b) = 0;
   end same;
begin
   -- ---------------------------------------------------------------- set-up (rolled back at the end)
   insert into ptl_user (user_name, full_name, is_active) values (co_user, 'ZZ hook test', 'Y')
   returning id into l_user_id;
   insert into ptl_role (role_code, role_name, is_active) values (co_role, 'ZZ hook test role', 'Y')
   returning id into l_role_id;
   insert into ptl_user_role (user_id, role_id) values (l_user_id, l_role_id);
   -- Phase 6 (D-177): a ptl_app row is created only through ptl_registry_pkg (trigger ptl_app_entry_bi)
   l_app_id := ptl_registry_pkg.add_repo_app(co_app, 'ZZ hook test application', 'ZZHK-APP', 'fa-cube', '#000000', 999);
   insert into ptl_role_app (role_id, app_id) values (l_role_id, l_app_id);
   select min(c.category_code) into l_category from ptl_menu_category c;
   insert into ptl_menu (app_id, menu_code, menu_name, category_code, apex_page_alias, icon_class, display_seq)
   values (l_app_id, 'ZZHK_M1', 'ZZ menu one', l_category, 'ZZHK-M1', 'fa-file', 1);
   insert into ptl_menu (app_id, menu_code, menu_name, category_code, apex_page_alias, icon_class, display_seq)
   values (l_app_id, 'ZZHK_M2', 'ZZ menu two', l_category, 'ZZHK-M2', 'fa-file', 2);
   update ptl_config_param p set p.param_value = 'zz_' where p.param_code = 'CLIENT_PREFIXES';
   ptl_config_pkg.refresh_cache;

   -- the core result without any hook machinery: switch off, no hook registered
   set_switch('N');
   l_base := apps_json;
   report('HK-01', menu_count(l_base, 'ZZHK_M1') = 1 and menu_count(l_base, 'ZZHK_M2') = 1,
          'baseline: the test user sees both test menus');

   -- ---------------------------------------------------------------- no hook registered, switch on
   set_switch('Y');
   l_json := apps_json;
   l_figs := ptl_hook_pkg.get_greeting_figures(co_user);
   l_denied := ptl_hook_pkg.post_auth_denied(p_user_name => 'ZZHK_DENY', p_message => l_message);
   l_n := visit_rows;
   ptl_portal_pkg.record_page_visit(co_user, co_app, 'ZZHK-M2', 'ZZ menu two');
   report('HK-02', same(l_json, l_base) and dbms_lob.compare(l_figs, to_clob('[]')) = 0 and l_denied = 'N'
                   and visit_rows = l_n + 1 and zz_hook_test_pkg.g_visits = 0,
          'switch on, no hook registered: menus, greeting, sign-in and visit exactly as without hooks');

   -- ---------------------------------------------------------------- hooks registered but disabled
   insert into ptl_hook (hook_point_code, procedure_name, run_seq, is_enabled, on_error_code)
   values ('POST_AUTH', 'zz_hook_test_pkg.post_auth', 10, 'N', 'CONTINUE');
   insert into ptl_hook (hook_point_code, procedure_name, run_seq, is_enabled, on_error_code)
   values ('BEFORE_MENU_BUILD', 'zz_hook_test_pkg.menu_build', 10, 'N', 'CONTINUE');
   insert into ptl_hook (hook_point_code, procedure_name, run_seq, is_enabled, on_error_code)
   values ('GREETING_DATA', 'zz_hook_test_pkg.greeting', 10, 'N', 'CONTINUE');
   insert into ptl_hook (hook_point_code, procedure_name, run_seq, is_enabled, on_error_code)
   values ('AFTER_PAGE_VISIT', 'zz_hook_test_pkg.page_visit', 10, 'N', 'CONTINUE');
   l_json := apps_json;
   l_figs := ptl_hook_pkg.get_greeting_figures(co_user);
   l_denied := ptl_hook_pkg.post_auth_denied(p_user_name => 'ZZHK_DENY', p_message => l_message);
   l_n := visit_rows;
   ptl_portal_pkg.record_page_visit(co_user, co_app, 'ZZHK-M2', 'ZZ menu two');
   report('HK-03', same(l_json, l_base) and dbms_lob.compare(l_figs, to_clob('[]')) = 0 and l_denied = 'N'
                   and visit_rows = l_n + 1 and zz_hook_test_pkg.g_visits = 0,
          'hooks registered but disabled change nothing');

   -- ---------------------------------------------------------------- hooks enabled, switch off
   update ptl_hook h set h.is_enabled = 'Y' where h.procedure_name like 'zz_hook_test_pkg.%';
   set_switch('N');
   l_json := apps_json;
   l_figs := ptl_hook_pkg.get_greeting_figures(co_user);
   l_denied := ptl_hook_pkg.post_auth_denied(p_user_name => 'ZZHK_DENY', p_message => l_message);
   ptl_portal_pkg.record_page_visit(co_user, co_app, 'ZZHK-M2', 'ZZ menu two');
   report('HK-04', same(l_json, l_base) and dbms_lob.compare(l_figs, to_clob('[]')) = 0 and l_denied = 'N'
                   and zz_hook_test_pkg.g_visits = 0,
          'enabled hooks with HOOKS_ENABLED off change nothing');

   -- ---------------------------------------------------------------- hooks enabled, switch on
   set_switch('Y');
   l_json := apps_json;
   report('HK-05', menu_count(l_json, 'ZZHK_M1') = 0 and menu_count(l_json, 'ZZHK_M2') = 1,
          'BEFORE_MENU_BUILD hides ZZHK_M1 and keeps ZZHK_M2 (portal JSON, view, search)');
   report('HK-06', ptl_hook_pkg.is_menu_hidden('SOMEONE_ELSE', co_app, 'ZZHK_M1') = 'N'
                   and ptl_hook_pkg.is_menu_hidden(co_user, co_app, 'ZZHK_M2') = 'N'
                   and ptl_hook_pkg.is_menu_hidden(co_user, 'OTHER', 'NOT_GRANTED') = 'Y'
                   and menu_count(l_json, 'NOT_GRANTED') = 0,
          'the hidden set belongs to the prepared user only; a hook can hide but never add a menu');
   l_figs := ptl_hook_pkg.get_greeting_figures(co_user);
   select count(*) into l_n from json_table(l_figs, '$[*]' columns (label varchar2(100 char) path '$.label')) j;
   report('HK-07', l_n = 3 and instr(l_figs, '<b>Open</b> approvals') > 0,
          'GREETING_DATA: at most 3 figures, the text is passed on unescaped (get_greeting_html escapes it)');
   l_denied := ptl_hook_pkg.post_auth_denied(p_user_name => 'ZZHK_DENY', p_message => l_message);
   report('HK-08', l_denied = 'Y' and l_message = 'ZZ rule', 'POST_AUTH: a hook denies a sign-in with its message');
   l_denied := ptl_hook_pkg.post_auth_denied(p_user_name => co_user, p_message => l_message);
   report('HK-09', l_denied = 'N', 'POST_AUTH: other users are not denied');
   l_n := visit_rows;
   ptl_portal_pkg.record_page_visit(co_user, co_app, 'ZZHK-M2', 'ZZ menu two');
   report('HK-10', visit_rows = l_n + 1 and zz_hook_test_pkg.g_visits = 1,
          'AFTER_PAGE_VISIT runs once after the visit row is written');

   -- ---------------------------------------------------------------- failing hooks never break the core flow
   zz_hook_test_pkg.g_fail := 'Y';
   l_n := visit_rows;
   ptl_portal_pkg.record_page_visit(co_user, co_app, 'ZZHK-M2', 'ZZ menu two');
   select h.failure_count into l_fails from ptl_hook h where h.procedure_name = 'zz_hook_test_pkg.page_visit';
   report('HK-11', visit_rows = l_n + 1 and l_fails = 1,
          'a failing AFTER_PAGE_VISIT hook: the visit is still recorded, the failure counted and logged');
   l_denied := ptl_hook_pkg.post_auth_denied(p_user_name => co_user, p_message => l_message);
   report('HK-12', l_denied = 'N', 'a failing POST_AUTH hook with CONTINUE does not deny (fail open)');
   update ptl_hook h set h.on_error_code = 'DENY_ON_ERROR' where h.procedure_name = 'zz_hook_test_pkg.post_auth';
   l_denied := ptl_hook_pkg.post_auth_denied(p_user_name => co_user, p_message => l_message);
   report('HK-13', l_denied = 'Y', 'a failing POST_AUTH hook with DENY_ON_ERROR denies');
   zz_hook_test_pkg.g_fail := 'N';

   rollback;
   ptl_feature_pkg.refresh_cache;
   ptl_config_pkg.refresh_cache;
   select count(*) into l_n from ptl_user u where u.user_name like 'ZZHK%';
   select l_n + count(*) into l_n from ptl_hook h where h.procedure_name like 'zz_%';
   report('HK-14', l_n = 0, 'everything of the test rolled back');
exception
   when others then
      dbms_output.put_line('HK-ERR  FAIL  unexpected error: ' || sqlerrm);
      dbms_output.put_line(dbms_utility.format_error_backtrace);
      rollback;
      ptl_feature_pkg.refresh_cache;
      ptl_config_pkg.refresh_cache;
end;
/

drop package zz_hook_test_pkg;
-- the failing test hooks wrote error rows in an autonomous transaction (ptl_log_pkg); remove exactly those
delete from ptl_error_log e
 where e.context_info like '%zz_hook_test_pkg.%'
    or e.error_message like '%zz_hook_test_pkg failure%';
commit;
