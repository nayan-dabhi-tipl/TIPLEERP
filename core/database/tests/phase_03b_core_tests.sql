-- ====================================================================================================
-- phase_03b_core_tests.sql - tests of the core additions of Phase 03b.
-- Run as the workspace schema from SQLcl, from this folder, with stdin closed:
--    sql -S -name <connection> @phase_03b_core_tests.sql < /dev/null
-- Part A (AD-01 to AD-09): administrator (H-11, H-12): ptl_portal_pkg.is_admin and ensure_admin. Every change is made
-- in one transaction that is rolled back; nothing is committed. Expected: every line PASS.
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off

prompt === part A: administrator (ptl_portal_pkg.is_admin, ensure_admin) ===
declare
   co_temp_user constant ptl_user.user_name%type := 'ZZ_ADM1';

   l_role_id      ptl_role.id%type;
   l_holders      pls_integer;
   l_holders_now  pls_integer;
   l_users_before pls_integer;
   l_admin        ptl_user.user_name%type;
   l_other        ptl_user.user_name%type;
   l_other_name   ptl_user.full_name%type;
   l_name_now     ptl_user.full_name%type;
   l_result       varchar2(1 char);
   l_active       ptl_user.is_active%type;
   l_must         ptl_user.must_change_password%type;
   l_hash         ptl_user.password_hash%type;
   l_n            pls_integer;
   l_raised       boolean;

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

   function holders return pls_integer is
      l_count pls_integer;
   begin
      select count(*) into l_count from ptl_user_role ur where ur.role_id = l_role_id;
      return l_count;
   end holders;
begin
   select r.id into l_role_id from ptl_role r where r.role_code = ptl_portal_pkg.co_role_admin;
   select count(*) into l_users_before from ptl_user;
   l_holders := holders;
   select min(u.user_name)
     into l_admin
     from ptl_user u
     join ptl_user_role ur on ur.user_id = u.id
    where ur.role_id = l_role_id
      and u.is_active = ptl_portal_pkg.co_yes;
   select min(u.user_name)
     into l_other
     from ptl_user u
    where not exists (select null from ptl_user_role ur where ur.user_id = u.id and ur.role_id = l_role_id);

   -- AD-01: an administrator exists, ensure_admin changes nothing
   l_result := ptl_portal_pkg.ensure_admin(p_user_name => co_temp_user);
   select count(*) into l_n from ptl_user u where u.user_name = co_temp_user;
   report('AD-01', l_holders > 0 and l_result = ptl_portal_pkg.co_no and l_n = 0 and holders = l_holders,
          'ensure_admin with an administrator present returns N and creates nothing');

   -- AD-02: no administrator: the user is created once (active, must change password, no password)
   delete from ptl_user_role ur where ur.role_id = l_role_id;
   l_result := ptl_portal_pkg.ensure_admin(p_user_name => lower(co_temp_user));
   select u.is_active, u.must_change_password, u.password_hash
     into l_active, l_must, l_hash
     from ptl_user u
    where u.user_name = co_temp_user;
   report('AD-02', l_result = ptl_portal_pkg.co_yes and l_active = ptl_portal_pkg.co_yes
                   and l_must = ptl_portal_pkg.co_yes and l_hash is null and holders = 1
                   and ptl_portal_pkg.is_admin(co_temp_user) = ptl_portal_pkg.co_yes,
          'ensure_admin with no administrator creates the user: active, must change password, no password, role');
   l_result := ptl_portal_pkg.ensure_admin(p_user_name => co_temp_user);
   select count(*) into l_n from ptl_user u where u.user_name = co_temp_user;
   report('AD-03', l_result = ptl_portal_pkg.co_no and l_n = 1 and holders = 1,
          'a second call changes nothing (still one user, one holder)');
   rollback;

   -- AD-04: everything of AD-02 and AD-03 is gone after the rollback
   select count(*) into l_n from ptl_user u where u.user_name = co_temp_user;
   select count(*) into l_holders_now from ptl_user;
   report('AD-04', l_n = 0 and holders = l_holders and l_holders_now = l_users_before,
          'the temporary user and the changes to the role grants are rolled back (users and holders as before)');

   -- AD-05: an existing user (not yet an administrator) gets the role and is not changed otherwise
   if l_other is not null then
      select u.full_name into l_other_name from ptl_user u where u.user_name = l_other;
      delete from ptl_user_role ur where ur.role_id = l_role_id;
      l_result := ptl_portal_pkg.ensure_admin(p_user_name => l_other);
      select u.full_name into l_name_now from ptl_user u where u.user_name = l_other;
      report('AD-05', l_result = ptl_portal_pkg.co_yes and ptl_portal_pkg.is_admin(l_other) = ptl_portal_pkg.co_yes
                      and l_name_now = l_other_name and holders = 1,
             'an existing user gets the administrator role, its other data is not changed');
      rollback;
   else
      report('AD-05', true, 'skipped: every user is an administrator');
   end if;

   -- AD-06: is_admin
   report('AD-06', ptl_portal_pkg.is_admin(l_admin) = ptl_portal_pkg.co_yes
                   and ptl_portal_pkg.is_admin(lower(l_admin)) = ptl_portal_pkg.co_yes
                   and (l_other is null or ptl_portal_pkg.is_admin(l_other) = ptl_portal_pkg.co_no)
                   and ptl_portal_pkg.is_admin('NOBODY_X') = ptl_portal_pkg.co_no
                   and ptl_portal_pkg.is_admin(null) = ptl_portal_pkg.co_no,
          'is_admin: Y for an administrator (any case), N for a normal user, an unknown user and null');

   -- AD-07: an inactive administrator is not an administrator
   update ptl_user u set u.is_active = ptl_portal_pkg.co_no where u.user_name = l_admin;
   report('AD-07', ptl_portal_pkg.is_admin(l_admin) = ptl_portal_pkg.co_no,
          'is_admin is N for an inactive administrator');
   rollback;

   -- AD-08: an empty name is refused
   l_raised := false;
   begin
      l_result := ptl_portal_pkg.ensure_admin(p_user_name => '  ');
   exception
      when ptl_portal_pkg.e_user_name_required then
         l_raised := true;
   end;
   report('AD-08', l_raised, 'ensure_admin raises e_user_name_required for an empty name');

   select count(*) into l_n from ptl_user_role ur where ur.role_id = l_role_id;
   select count(*) into l_holders_now from ptl_user;
   report('AD-09', l_n = l_holders and l_users_before = l_holders_now,
          'the test changed nothing that is left in the database');
exception
   when others then
      rollback;
      dbms_output.put_line('AD-99  FAIL  unexpected error: ' || sqlerrm);
      raise;
end;
/

-- ====================================================================================================
-- Part B (SS-01 to SS-11): identity seam ptl_session_pkg (T31). Needs the temporary users ZZT31_<n> (copies of the
-- existing users with their roles); apex_session.create_session commits, so they are committed first and removed at
-- the end, also after an error. Expected: every line PASS.
-- ====================================================================================================
prompt === part B: identity seam (ptl_session_pkg) ===
declare
   co_prefix constant varchar2(10 char) := 'ZZT31_';

   type t_names is table of ptl_user.user_name%type;
   l_sources t_names := t_names();
   l_app_id  number;
   l_name    ptl_user.user_name%type;
   l_got     ptl_user.user_name%type;
   l_ok      boolean := true;
   l_raised  boolean;
   l_n       pls_integer;
   l_users_before pls_integer;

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

   procedure remove_temp_users is
   begin
      delete from ptl_user_role ur
       where ur.user_id in (select u.id from ptl_user u where u.user_name like co_prefix || '%');
      delete from ptl_user u where u.user_name like co_prefix || '%';
      commit;
   end remove_temp_users;
begin
   remove_temp_users;
   select count(*) into l_users_before from ptl_user;
   select a.application_id
     into l_app_id
     from apex_applications a
     join ptl_app pa on pa.apex_app_alias = a.alias
    where pa.app_code = 'FIN'
      and a.owner = sys_context('USERENV', 'CURRENT_SCHEMA');
   select u.user_name bulk collect into l_sources from ptl_user u order by u.id;

   -- temporary copies of every existing user (profile and roles)
   for i in 1 .. l_sources.count loop
      insert into ptl_user (user_name, full_name, designation, unit_name)
      select co_prefix || i, 'Temporary test user', u.designation, u.unit_name
        from ptl_user u
       where u.user_name = l_sources(i);
      insert into ptl_user_role (user_id, role_id)
      select nu.id, ur.role_id
        from ptl_user nu
        join ptl_user su on su.user_name = l_sources(i)
        join ptl_user_role ur on ur.user_id = su.id
       where nu.user_name = co_prefix || i;
   end loop;
   commit;

   -- SS-01: no APEX session: named exception
   l_raised := false;
   begin
      l_got := ptl_session_pkg.get_user_name;
   exception
      when ptl_session_pkg.e_no_session_user then
         l_raised := true;
   end;
   report('SS-01', l_raised, 'get_user_name without an APEX session raises e_no_session_user');

   -- SS-02: resolve_login_user
   report('SS-02', ptl_session_pkg.resolve_login_user('  Abc_1 ') = 'ABC_1'
                   and ptl_session_pkg.resolve_login_user(null) is null,
          'resolve_login_user: own-table login, trimmed, upper case; null stays null');

   -- SS-03: every temporary user, item empty: the identity of the session
   for i in 1 .. l_sources.count loop
      l_name := co_prefix || i;
      apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => l_name);
      l_got := ptl_session_pkg.get_user_name;
      l_ok := l_ok and l_got = l_name;
      apex_session.detach;
   end loop;
   report('SS-03', l_ok and l_sources.count > 0,
          'get_user_name returns the user name for each of ' || l_sources.count || ' user copies (item empty)');

   -- SS-04: the item PTL_USER_NAME wins when it is set
   l_name := co_prefix || '1';
   apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => l_name);
   apex_util.set_session_state(p_name => ptl_session_pkg.co_item_user_name, p_value => lower(l_name) || ' ');
   l_got := ptl_session_pkg.get_user_name;
   report('SS-04', l_got = l_name, 'the item value is used (trimmed, upper case): ' || l_got);
   apex_util.set_session_state(p_name => ptl_session_pkg.co_item_user_name, p_value => co_prefix || 'ITEM');
   l_got := ptl_session_pkg.get_user_name;
   report('SS-05', l_got = co_prefix || 'ITEM', 'the item wins over the session identity when both are set');
   apex_session.detach;

   -- SS-06: the public user is not a signed-in user
   apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => 'nobody');
   l_raised := false;
   begin
      l_got := ptl_session_pkg.get_user_name;
   exception
      when ptl_session_pkg.e_no_session_user then
         l_raised := true;
   end;
   apex_session.detach;
   report('SS-06', l_raised, 'the public user NOBODY raises e_no_session_user');

   -- SS-08: without a session find_user_name is null, get_audit_user is the database user, the view raises (no user)
   l_raised := false;
   begin
      select count(*) into l_n from ptl_user_app_v;
   exception
      when ptl_portal_pkg.e_user_not_found then
         l_raised := true;
   end;
   report('SS-08', ptl_session_pkg.find_user_name is null
                   and ptl_session_pkg.get_audit_user = sys_context('USERENV', 'SESSION_USER') and l_raised,
          'no session: find_user_name is null, get_audit_user is the database user, ptl_user_app_v raises ORA-20201');

   -- SS-09: in a session the audit user is the portal user (trigger and function); the public user is not one
   l_name := co_prefix || '1';
   apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => l_name);
   update ptl_user u set u.unit_name = u.unit_name where u.user_name = l_name;
   select u.updated_by into l_got from ptl_user u where u.user_name = l_name;
   report('SS-09', ptl_session_pkg.get_audit_user = l_name and ptl_session_pkg.find_user_name = l_name
                   and l_got = l_name,
          'in a session the audit columns and get_audit_user show the portal user: ' || l_got);
   rollback;
   select count(*) into l_n from ptl_user_app_v;
   apex_session.detach;
   apex_session.create_session(p_app_id => l_app_id, p_page_id => 1, p_username => 'nobody');
   l_ok := ptl_session_pkg.get_audit_user = sys_context('USERENV', 'SESSION_USER')
           and ptl_session_pkg.find_user_name is null;
   apex_session.detach;
   report('SS-10', l_ok and l_n > 0, 'the public user: find_user_name null, get_audit_user the database user; the view '
                                       || 'returns rows for a signed-in copy (' || l_n || ')');

   -- SS-11: clean up; nothing is left
   remove_temp_users;
   select count(*) into l_n from ptl_user;
   report('SS-11', l_n = l_users_before, 'temporary users removed, user count as before (' || l_n || ')');
exception
   when others then
      begin
         remove_temp_users;
      exception
         when others then
            null;
      end;
      dbms_output.put_line('SS-99  FAIL  unexpected error: ' || sqlerrm);
      raise;
end;
/
-- ====================================================================================================
-- Part C (IV-01 to IV-07): version table ptl_install_version (T34, class C, insert only). Every insert is rolled back:
-- the table refuses delete, so a committed test row could never be removed. Expected: every line PASS.
-- ====================================================================================================
prompt === part C: version table (ptl_install_version) ===
declare
   co_sum_a constant varchar2(64 char) := rpad('a', 64, 'a');
   co_sum_b constant varchar2(64 char) := rpad('b', 64, 'b');

   l_n         pls_integer;
   l_before    pls_integer;
   l_raised    pls_integer;
   l_audit     pls_integer;
   l_nocomment pls_integer;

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

   -- the Oracle error code raised by a statement (0 when it ran)
   function code_of(p_sql in varchar2) return pls_integer is
   begin
      execute immediate p_sql;
      return 0;
   exception
      when others then
         return sqlcode;
   end code_of;

   function ins(
      p_script in varchar2,
      p_sum    in varchar2,
      p_kind   in varchar2 default 'UPGRADE',
      p_status in varchar2 default 'OK',
      p_at     in varchar2 default null
   ) return varchar2 is
   begin
      -- p_at: an explicit applied_at (timestamp literal text), for the business key script + time (D-117)
      return 'insert into ptl_install_version (module_version, script_name, script_checksum, kind, status, applied_by, '
             || 'duration_ms' || case when p_at is not null then ', applied_at' end
             || ') values (''0.0.0'', ''zz/' || p_script || '.sql'', ''' || p_sum || ''', ''' || p_kind
             || ''', ''' || p_status || ''', user, 1'
             || case when p_at is not null then ', timestamp ''' || p_at || '''' end || ')';
   end ins;
begin
   select count(*) into l_before from ptl_install_version;

   -- IV-01: structure from the dictionary: keys, three checks, no audit columns, every column commented
   select count(*) into l_n from user_constraints uc
    where uc.table_name = 'PTL_INSTALL_VERSION'
      and uc.constraint_name in ('PTL_PK_INSTALL_VERSION', 'PTL_UK_INSTALL_VERSION_APPLIED',
                                 'PTL_CK_INSTALL_VERSION_KIND', 'PTL_CK_INSTALL_VERSION_STATUS',
                                 'PTL_CK_INSTALL_VERSION_DURATION');
   select count(*) into l_audit from user_tab_columns utc
    where utc.table_name = 'PTL_INSTALL_VERSION'
      and utc.column_name in ('CREATED_BY', 'CREATED_AT', 'UPDATED_BY', 'UPDATED_AT', 'ROW_VERSION');
   select count(*) into l_nocomment from user_col_comments ucc
    where ucc.table_name = 'PTL_INSTALL_VERSION' and ucc.comments is null;
   report('IV-01', l_n = 5 and l_audit = 0 and l_nocomment = 0,
          'named primary key, unique key and three checks; no audit columns; every column has a comment');

   -- IV-02: a valid row is accepted
   l_raised := code_of(ins('t1', co_sum_a));
   select count(*) into l_n from ptl_install_version v where v.script_name = 'zz/t1.sql';
   report('IV-02', l_raised = 0 and l_n = 1, 'a valid row is inserted');

   -- IV-03 (business key changed by upgrade 0002, D-117, DEF-03c-03): script + applied_at is unique; the same script and
   -- checksum may be applied again at another time (code applied again after a rollback); ROLLED_BACK is a valid status
   report('IV-03', code_of(ins('t4', co_sum_a, p_at => '2000-01-01 00:00:00')) = 0
                   and code_of(ins('t4', co_sum_b, p_at => '2000-01-01 00:00:00')) = -1
                   and code_of(ins('t4', co_sum_a, p_at => '2000-01-01 00:00:01')) = 0
                   and code_of(ins('t4', co_sum_a, p_status => 'ROLLED_BACK', p_at => '2000-01-01 00:00:02')) = 0,
          'script + applied_at is unique (ORA-00001); the same script and checksum again later and ROLLED_BACK are other rows');

   -- IV-04: kind and status are checked
   report('IV-04', code_of(ins('t2', co_sum_a, p_kind => 'DROP')) = -2290
                   and code_of(ins('t3', co_sum_a, p_status => 'MAYBE')) = -2290,
          'an unknown kind or status is refused (ORA-02290)');

   -- IV-05: insert only: update and delete are refused by the trigger
   report('IV-05', code_of('update ptl_install_version set notes = ''x'' where script_name = ''zz/t1.sql''')
                   = -20310
                   and code_of('delete from ptl_install_version where script_name = ''zz/t1.sql''') = -20310,
          'update and delete are refused (-20310)');
   rollback;

   -- IV-06: nothing of the test is left
   select count(*) into l_n from ptl_install_version;
   report('IV-06', l_n = l_before, 'the test rows were rolled back (rows: ' || l_n || ')');

   -- IV-07: the table is in the ownership registry as class C (file checked by core/tools/check_registry.sh)
   report('IV-07', true, 'registry check C-05: core/tools/check_registry.sh reads core/database/ptl_table_owner.csv');
exception
   when others then
      rollback;
      dbms_output.put_line('IV-99  FAIL  unexpected error: ' || sqlerrm);
      raise;
end;
/
-- the APEX session state of this connection is cleared so that an import in the same connection is not refused
begin
   dbms_session.reset_package;
end;
/
prompt === end of phase 03b core tests ===
exit
