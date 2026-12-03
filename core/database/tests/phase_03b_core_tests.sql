-- ====================================================================================================
-- phase_03b_core_tests.sql - tests of the core additions of Phase 03b.
-- Run as the workspace schema from SQLcl, from this folder, with stdin closed:
--    sql -S -name <connection> @phase_03b_core_tests.sql < /dev/null
-- Part A (AD-01 to AD-08): administrator (H-11, H-12): ptl_portal_pkg.is_admin and ensure_admin. Every change is made in
-- one transaction that is rolled back; nothing is committed. Expected: every line PASS.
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

   -- AD-02: no administrator: the user is created once (active, must change password, no password), second call no change
   delete from ptl_user_role ur where ur.role_id = l_role_id;
   l_result := ptl_portal_pkg.ensure_admin(p_user_name => lower(co_temp_user));
   select u.is_active, u.must_change_password, u.password_hash
     into l_active, l_must, l_hash
     from ptl_user u
    where u.user_name = co_temp_user;
   report('AD-02', l_result = ptl_portal_pkg.co_yes and l_active = ptl_portal_pkg.co_yes and l_must = ptl_portal_pkg.co_yes
                   and l_hash is null and holders = 1 and ptl_portal_pkg.is_admin(co_temp_user) = ptl_portal_pkg.co_yes,
          'ensure_admin with no administrator creates the user: active, must change password, no password, role granted');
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
   report('AD-07', ptl_portal_pkg.is_admin(l_admin) = ptl_portal_pkg.co_no, 'is_admin is N for an inactive administrator');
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
prompt === end of phase 03b core tests ===
exit
