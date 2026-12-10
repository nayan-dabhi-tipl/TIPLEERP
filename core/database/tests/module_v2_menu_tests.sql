-- ====================================================================================================
-- module_v2_menu_tests.sql - Phase 04 full (module-v2 PART D): the menu preference API, MS-01 to MS-12.
-- Run as the workspace schema from SQLcl, from this folder, with stdin closed:
--    sql -S -name <connection> @module_v2_menu_tests.sql < /dev/null
-- In ONE transaction: a temporary user, role and two applications (ZZMS codes); everything is rolled back at the end,
-- also after an error. The markup of the menu (ptl_shell_ui_pkg.render_app_menu) needs an APEX page and is tested in
-- the browser (tools/test/check_menu_shell.js).
-- Row-count rule: run inside tools/test/counts.sh snapshot / compare. Expected: every line PASS.
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off

declare
   co_user  constant ptl_user.user_name%type := 'ZZMS_USER';
   co_app_a constant ptl_app.app_code%type := 'ZZMS_A';
   co_app_b constant ptl_app.app_code%type := 'ZZMS_B';
   co_role  constant ptl_role.role_code%type := 'ZZMS_ROLE';

   l_user_id number;
   l_role_id number;
   l_app_id  number;
   l_n       pls_integer;
   l_raised  boolean;
   l_pref    json_object_t;

   procedure report(p_test_id in varchar2, p_passed in boolean, p_description in varchar2) is
   begin
      dbms_output.put_line(
         p_test_id || '  ' || case when coalesce(p_passed, false) then 'PASS' else 'FAIL' end || '  ' || p_description
      );
   end report;

   function pref(p_app in varchar2) return json_object_t is
   begin
      return json_object_t.parse(ptl_portal_pkg.get_menu_pref_json(p_user_name => co_user, p_app_code => p_app));
   end pref;

   function refused(p_position in varchar2, p_display in varchar2, p_all in varchar2) return boolean is
   begin
      ptl_portal_pkg.save_menu_pref(p_user_name => co_user, p_app_code => co_app_a, p_position_code => p_position,
                                    p_display_code => p_display, p_apply_to_all => p_all);
      return false;
   exception
      when ptl_portal_pkg.e_invalid_menu_pref then
         return true;
   end refused;

   function pref_rows return pls_integer is
      l_rows pls_integer;
   begin
      select count(*) into l_rows from ptl_user_pref up where up.user_id = l_user_id;
      return l_rows;
   end pref_rows;
begin
   -- ---------------------------------------------------------------- set-up (rolled back at the end)
   insert into ptl_user (user_name, full_name, is_active) values (co_user, 'ZZ menu test', 'Y')
   returning id into l_user_id;
   insert into ptl_role (role_code, role_name, is_active) values (co_role, 'ZZ menu test role', 'Y')
   returning id into l_role_id;
   insert into ptl_user_role (user_id, role_id) values (l_user_id, l_role_id);
   insert into ptl_app (app_code, app_name, apex_app_alias, icon_class, color_hex, display_seq)
   values (co_app_a, 'ZZ menu test A', 'ZZMS-A', 'fa-cube', '#000000', 998)
   returning id into l_app_id;
   insert into ptl_role_app (role_id, app_id) values (l_role_id, l_app_id);
   insert into ptl_app (app_code, app_name, apex_app_alias, icon_class, color_hex, display_seq)
   values (co_app_b, 'ZZ menu test B', 'ZZMS-B', 'fa-cube', '#000000', 999)
   returning id into l_app_id;
   insert into ptl_role_app (role_id, app_id) values (l_role_id, l_app_id);

   -- the lookup texts of upgrade 0011
   select count(*) into l_n
     from (select mp.description from ptl_menu_position mp
           union all
           select md.description from ptl_menu_display md) d
    where d.description is null;
   report('MS-01', l_n = 0, 'every menu position and menu style has a description (upgrade 0011)');

   -- the first visit: nothing chosen yet, the defaults of the configuration
   l_pref := pref(co_app_a);
   report('MS-02', l_pref.get_string('isSet') = 'N' and l_pref.get_string('scope') = 'NONE'
                   and l_pref.get_string('position') = ptl_config_pkg.get_text('DEFAULT_MENU_POSITION')
                   and l_pref.get_string('display') = ptl_config_pkg.get_text('DEFAULT_MENU_DISPLAY'),
          'no preference: isSet N, scope NONE, the configured default position and style');

   -- forged values are refused and save nothing
   l_raised := refused('MIDDLE', 'ICON', 'N') and refused('LEFT', 'BIG', 'N') and refused('LEFT', 'ICON', 'X')
               and refused(null, 'ICON', 'N') and refused('left', 'ICON', 'N');
   report('MS-03', l_raised and pref_rows = 0, 'an unknown position, style or flag is refused (-20209), no row saved');

   -- one application only
   ptl_portal_pkg.save_menu_pref(p_user_name => co_user, p_app_code => co_app_a, p_position_code => 'LEFT',
                                 p_display_code => 'ICON', p_apply_to_all => 'N');
   l_pref := pref(co_app_a);
   report('MS-04', l_pref.get_string('position') = 'LEFT' and l_pref.get_string('display') = 'ICON'
                   and l_pref.get_string('isSet') = 'Y' and l_pref.get_string('scope') = 'APP',
          'saved for application A only: LEFT / ICON, scope APP');
   l_pref := pref(co_app_b);
   report('MS-05', l_pref.get_string('isSet') = 'N', 'application B is not changed by a choice for A');

   -- all applications: one row without application, the per-application rows removed
   ptl_portal_pkg.save_menu_pref(p_user_name => co_user, p_app_code => co_app_b, p_position_code => 'RIGHT',
                                 p_display_code => 'LABEL', p_apply_to_all => 'Y');
   select count(*) into l_n from ptl_user_pref up where up.user_id = l_user_id and up.app_id is null;
   report('MS-06', l_n = 1 and pref_rows = 1, '"use for all my applications" keeps exactly one all-applications row');
   l_pref := pref(co_app_a);
   report('MS-07', l_pref.get_string('position') = 'RIGHT' and l_pref.get_string('display') = 'LABEL'
                   and l_pref.get_string('scope') = 'ALL', 'application A now follows the all-applications choice');

   -- an application choice wins over the all-applications row
   ptl_portal_pkg.save_menu_pref(p_user_name => co_user, p_app_code => co_app_a, p_position_code => 'TOP',
                                 p_display_code => 'ICON_LABEL', p_apply_to_all => 'N');
   report('MS-08', pref(co_app_a).get_string('position') = 'TOP' and pref(co_app_a).get_string('scope') = 'APP'
                   and pref(co_app_b).get_string('position') = 'RIGHT' and pref(co_app_b).get_string('scope') = 'ALL',
          'a choice for A overrides the all-applications row only for A');

   -- saving the same choice again changes nothing (merge)
   ptl_portal_pkg.save_menu_pref(p_user_name => co_user, p_app_code => co_app_a, p_position_code => 'TOP',
                                 p_display_code => 'ICON_LABEL', p_apply_to_all => 'N');
   report('MS-09', pref_rows = 2, 'saving the same choice twice keeps one row per application (2 rows in all)');

   -- reset: every row of the user goes, the first-visit dialog comes back
   ptl_portal_pkg.reset_menu_pref(p_user_name => co_user);
   l_pref := pref(co_app_b);
   report('MS-10', pref_rows = 0 and l_pref.get_string('isSet') = 'N' and l_pref.get_string('scope') = 'NONE',
          'Reset menu preferences removes every row of the user (first visit again)');

   -- an unknown user is refused
   begin
      ptl_portal_pkg.reset_menu_pref(p_user_name => 'ZZMS_NOBODY');
      l_raised := false;
   exception
      when ptl_portal_pkg.e_user_not_found then
         l_raised := true;
   end;
   report('MS-11', l_raised, 'Reset for an unknown user raises e_user_not_found');

   rollback;
   select count(*) into l_n from ptl_user u where u.user_name like 'ZZMS%';
   select l_n + count(*) into l_n from ptl_app a where a.app_code like 'ZZMS%';
   report('MS-12', l_n = 0, 'everything of the test rolled back');
exception
   when others then
      dbms_output.put_line('MS-ERR  FAIL  unexpected error: ' || sqlerrm);
      dbms_output.put_line(dbms_utility.format_error_backtrace);
      rollback;
end;
/
