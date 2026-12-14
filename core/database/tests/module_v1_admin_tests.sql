-- ====================================================================================================
-- module_v1_admin_tests.sql - tests of the Admin Console API ptl_admin_pkg (module-v1 STEP 5, AC-01 to AC-18).
-- Run as the workspace schema from SQLcl, from this folder, with stdin closed:
--    sql -S -name <connection> @module_v1_admin_tests.sql < /dev/null
-- Needs two temporary users (ZZACT_ADMIN with ERP_ADMIN, ZZACT_USER without a role) and an APEX session of the
-- Admin Console (apex_session.create_session commits, so the users are committed first). Every object the tests make
-- has a ZZ code and is removed at the end, also after an error, together with its change log rows.
-- Row-count rule: run inside tools/test/counts.sh snapshot / compare. Expected: every line PASS.
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off

declare
   co_admin    constant ptl_user.user_name%type := 'ZZACT_ADMIN';
   co_user     constant ptl_user.user_name%type := 'ZZACT_USER';
   co_new_user constant ptl_user.user_name%type := 'ZZACT_NEW';
   co_app      constant ptl_app.app_code%type := 'ZZACT_APP';
   co_menu     constant ptl_menu.menu_code%type := 'ZZACT_MENU';
   co_category constant ptl_menu_category.category_code%type := 'ZZACT_CAT';
   co_role     constant ptl_role.role_code%type := 'ZZACT_ROLE';

   l_app_id   number;
   l_raised   pls_integer;
   l_n        pls_integer;
   l_version  number;
   l_text     varchar2(4000 char);
   l_locked   ptl_user.is_locked%type;
   l_lock_at  ptl_user.locked_at%type;
   l_must     ptl_user.must_change_password%type;
   l_hash     ptl_user.password_hash%type;
   l_png      blob;
   l_svg      blob;
   l_big      blob;
   l_password varchar2(64 char);

   procedure report(
      p_test_id     in varchar2,
      p_passed      in boolean,
      p_description in varchar2
   ) is
   begin
      dbms_output.put_line(
         p_test_id || '  ' || case when coalesce(p_passed, false) then 'PASS' else 'FAIL' end || '  ' || p_description
      );
   end report;

   procedure clean_up is
   begin
      delete from ptl_change_log l
       where l.business_key like 'ZZACT%'
          or l.changed_by like 'ZZACT%';
      delete from ptl_role_app ra
       where ra.role_id in (select r.id from ptl_role r where r.role_code like 'ZZACT%')
          or ra.app_id in (select a.id from ptl_app a where a.app_code like 'ZZACT%');
      delete from ptl_user_role ur
       where ur.user_id in (select u.id from ptl_user u where u.user_name like 'ZZACT%')
          or ur.role_id in (select r.id from ptl_role r where r.role_code like 'ZZACT%');
      delete from ptl_menu m where m.menu_code like 'ZZACT%';
      delete from ptl_app a where a.app_code like 'ZZACT%';
      delete from ptl_menu_category c where c.category_code like 'ZZACT%';
      delete from ptl_role r where r.role_code like 'ZZACT%';
      delete from ptl_activity_log l where l.user_id in (select u.id from ptl_user u where u.user_name like 'ZZACT%');
      delete from ptl_user u where u.user_name like 'ZZACT%';
      commit;
   end clean_up;

   procedure sign_in(p_user_name in varchar2) is
   begin
      apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => p_user_name);
   end sign_in;

   function version_of_category return number is
      l_v number;
   begin
      select c.row_version into l_v from ptl_menu_category c where c.category_code = co_category;
      return l_v;
   end version_of_category;
begin
   clean_up;
   select a.application_id
     into l_app_id
     from apex_applications a
    where a.alias = 'PTL-ADMIN'
      and a.owner = sys_context('USERENV', 'CURRENT_SCHEMA');
   insert into ptl_user (user_name, full_name) values (co_admin, 'Temporary administrator');
   insert into ptl_user (user_name, full_name) values (co_user, 'Temporary user');
   insert into ptl_user_role (user_id, role_id)
   select u.id, r.id
     from ptl_user u
    cross join ptl_role r
    where u.user_name = co_admin
      and r.role_code = ptl_portal_pkg.co_role_admin;
   commit;

   -- AC-01: a user without ERP_ADMIN is refused by every write
   sign_in(co_user);
   report('AC-01', ptl_admin_pkg.is_console_user = 'N', 'is_console_user is N for a user without ERP_ADMIN');
   l_raised := 0;
   begin
      ptl_admin_pkg.save_category(co_category, 'Test category', 'fa-tag', 990, null);
   exception
      when ptl_admin_pkg.e_not_admin then
         l_raised := 1;
   end;
   report('AC-02', l_raised = 1, 'save_category by a user without ERP_ADMIN raises -20601');
   apex_session.detach;

   sign_in(co_admin);
   report('AC-03', ptl_admin_pkg.is_console_user = 'Y', 'is_console_user is Y for an ERP administrator');

   -- categories
   ptl_admin_pkg.save_category(co_category, 'Test category', 'fa-tag', 990, null);
   select count(*) into l_n
     from ptl_change_log l
    where l.table_name = 'ptl_menu_category'
      and l.business_key = co_category
      and l.action_code = 'CREATE'
      and l.changed_by = co_admin;
   report('AC-04', l_n >= 1, 'a new category is saved and written to the change log by the administrator');
   l_raised := 0;
   begin
      ptl_admin_pkg.save_category(co_category, 'Changed', 'fa-tag', 990, version_of_category - 1);
   exception
      when ptl_admin_pkg.e_row_changed then
         l_raised := 1;
   end;
   report('AC-05', l_raised = 1, 'an old row version raises -20605 (someone else changed the row)');
   ptl_admin_pkg.save_category(co_category, 'Test category 2', 'fa-tag', 990, version_of_category);
   select count(*) into l_n
     from ptl_change_log l
    where l.business_key = co_category
      and l.action_code = 'UPDATE'
      and l.column_name = 'category_name'
      and l.new_value = 'Test category 2';
   report('AC-06', l_n = 1, 'an edit writes one change log row per changed column with old and new value');

   -- applications: an application without an APEX application yet
   -- Phase 6 (D-177): save_app only changes an existing row; a new row comes from ptl_registry_pkg
   l_raised := 0;
   begin
      ptl_admin_pkg.save_app(co_app, 'Test application', null, 'Test group', 'ZZACT-APP', 'HOME', 'fa-cube',
                             '#000000', 990, 'Y', null);
   exception
      when ptl_admin_pkg.e_invalid_value then
         l_raised := 1;
   end;
   report('AC-07a', l_raised = 1, 'save_app refuses a new application (only Register application creates one)');
   l_n := ptl_registry_pkg.add_repo_app(co_app, 'Test application', 'ZZACT-APP', 'fa-cube', '#000000', 990,
                                        p_app_group_name => 'Test group', p_home_page_alias => 'HOME');
   select count(*) into l_n from ptl_admin_app_v v where v.app_code = co_app and v.apex_app_id is null;
   report('AC-07', l_n = 1, 'an application without an APEX application is accepted (its menus open Coming soon)');
   l_raised := 0;
   begin
      ptl_admin_pkg.save_app('ZZACT_APP2', 'Core alias', null, null, 'PTL-PORTAL', 'HOME', 'fa-cube', '#000000',
                             991, 'Y', null);
   exception
      when ptl_admin_pkg.e_invalid_value then
         l_raised := 1;
   end;
   report('AC-08', l_raised = 1, 'an application may not use a core alias (PTL-...)');
   l_raised := 0;
   begin
      ptl_admin_pkg.save_app('ZZACT_APP3', 'Bad colour', null, null, 'ZZACT-APP3', 'HOME', 'fa-cube', 'blue',
                             992, 'Y', null);
   exception
      when ptl_admin_pkg.e_invalid_value then
         l_raised := 1;
   end;
   report('AC-09', l_raised = 1, 'a colour that is not #rrggbb is refused');

   -- menus
   ptl_admin_pkg.save_menu(co_app, co_menu, 'Test menu', co_category, 'ZZACT-PAGE', 'fa-file', 10, 'Y', null);
   select count(*) into l_n
     from ptl_admin_menu_v v
    where v.menu_code = co_menu
      and v.app_code = co_app;
   report('AC-10', l_n = 1, 'a menu linked to a page alias that is not built yet is saved');
   l_raised := 0;
   begin
      ptl_admin_pkg.delete_category(co_category);
   exception
      when ptl_admin_pkg.e_in_use then
         l_raised := 1;
   end;
   report('AC-11', l_raised = 1, 'a category that a menu uses can not be deleted (-20608)');

   -- roles and access
   ptl_admin_pkg.save_role(co_role, 'Test role', 'Temporary', 'Y', null);
   ptl_admin_pkg.set_role_apps(co_role, co_app);
   select count(*) into l_n
     from ptl_admin_role_v v
    where v.role_code = co_role
      and v.app_codes = co_app;
   report('AC-12', l_n = 1, 'a role is saved and grants the chosen application');

   -- users
   ptl_admin_pkg.save_user(co_new_user, 'Test new user', 'zz.new@example.invalid', null, null, 'Y', null);
   ptl_admin_pkg.set_user_roles(co_new_user, co_role);
   ptl_admin_pkg.lock_user(co_new_user);
   select u.is_locked, u.locked_at into l_locked, l_lock_at from ptl_user u where u.user_name = co_new_user;
   report('AC-13', l_locked = 'Y' and l_lock_at is null, 'an administrator lock has no automatic unlock time');
   ptl_admin_pkg.unlock_user(co_new_user);
   select u.is_locked into l_locked from ptl_user u where u.user_name = co_new_user;
   report('AC-14', l_locked = 'N', 'unlock clears the lock');
   l_password := 'Zq' || dbms_random.string('x', 12) || '7a';
   l_raised := 0;
   begin
      ptl_admin_pkg.reset_password(co_new_user, l_password, l_password || 'x');
   exception
      when ptl_admin_pkg.e_invalid_value then
         l_raised := 1;
   end;
   ptl_admin_pkg.reset_password(co_new_user, l_password, l_password);
   select u.must_change_password, u.password_hash into l_must, l_hash from ptl_user u where u.user_name = co_new_user;
   select count(*) into l_n
     from ptl_change_log l
    where l.business_key = co_new_user
      and (instr(l.new_value, l_password) > 0 or instr(l.old_value, l_password) > 0
           or instr(l.new_value, l_hash) > 0);
   report('AC-15', l_raised = 1 and l_must = 'Y' and l_hash is not null and l_n = 0,
          'password reset: a different confirmation is refused; the user must change it; no password in the log');

   -- the last administrator and the own account are protected
   l_raised := 0;
   begin
      ptl_admin_pkg.lock_user(co_admin);
   exception
      when ptl_admin_pkg.e_last_admin then
         l_raised := 1;
   end;
   report('AC-16', l_raised = 1, 'an administrator can not lock the own account');

   -- parameters and logo checks
   report('AC-17', ptl_admin_pkg.check_param('HOOK_MAX_FAILURES', 'abc') is not null
                   and ptl_admin_pkg.check_param('HOOK_MAX_FAILURES', '500') is not null
                   and ptl_admin_pkg.check_param('HOOK_MAX_FAILURES', '5') is null,
          'check_param refuses text and out-of-range numbers and accepts a valid value');
   l_png := hextoraw('89504E470D0A1A0A0000000D49484452');
   l_svg := utl_raw.cast_to_raw('<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>');
   dbms_lob.createtemporary(l_big, true);
   for i in 1 .. 600 loop
      dbms_lob.append(l_big, utl_raw.copies(hextoraw('00'), 1024));
   end loop;
   report('AC-18', ptl_admin_pkg.check_logo('logo.png', 'image/png', l_png) is null
                   and ptl_admin_pkg.check_logo('logo.svg', 'image/svg+xml', l_svg) is not null
                   and ptl_admin_pkg.check_logo('logo.png', 'image/png', l_big) is not null
                   and ptl_admin_pkg.check_logo('logo.gif', 'image/gif', l_png) is not null
                   and ptl_admin_pkg.check_logo('logo.jpg', 'image/jpeg', l_png) is not null,
          'logo: PNG accepted; SVG with script, over 500 KB, GIF and wrong magic bytes refused');

   -- shipped themes are read only
   l_raised := 0;
   begin
      ptl_admin_pkg.save_theme_tokens('ORIGINAL_WIREFRAME', 'LIGHT',
                                      ptl_admin_pkg.get_theme_tokens_json('ORIGINAL_WIREFRAME', 'LIGHT'));
   exception
      when ptl_admin_pkg.e_core_theme then
         l_raised := 1;
   end;
   report('AC-19', l_raised = 1, 'the tokens of a shipped (core) theme can not be changed (-20607)');

   apex_session.detach;
   rollback;
   clean_up;
   select count(*) into l_n from ptl_user u where u.user_name like 'ZZ%';
   report('AC-20', l_n = 0, 'temporary users and objects removed');
exception
   when others then
      dbms_output.put_line('AC-ERR  FAIL  unexpected error: ' || sqlerrm);
      dbms_output.put_line(dbms_utility.format_error_backtrace);
      begin
         apex_session.detach;
      exception
         when others then
            dbms_output.put_line('AC-ERR  detach: ' || sqlerrm);
      end;
      rollback;
      clean_up;
end;
/
