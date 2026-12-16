-- ====================================================================================================
-- set_demo_passwords.sql (demo-ready T05, D-132)
-- Sets ONE demo password for the users loaded from clients/dcm/users.csv (the users holding a role DCM_ACCESS_...).
-- RUN BY THE PROJECT LEAD ONLY, in SQLcl, connected as WKSP_TIPLERP, from this folder:
--    @set_demo_passwords.sql
-- The password is typed twice at a hidden prompt (accept ... hide). It is never passed to an AI tool, never written to
-- a file and never committed. It must follow the rules (ptl_auth_pkg.get_password_rules_text) and must not contain
-- the characters ~ or ' .
-- Questions:
--    Which users?  N = only users without a password yet (default), A = all active users of the list
--    Change at first sign-in?  Y = the user must change it at the first sign-in (default, D-032), N = keep it (demo only)
-- Known limit (accepted for DEV, D-032): while the call runs, its text contains the password and can be visible in the
-- shared SQL area of the database for a short time.
-- ====================================================================================================
set define on
set verify off
set echo off
set feedback off
set serveroutput on size unlimited

-- Phase 10A (D-182): refused when ENV_TYPE is PROD
whenever sqlerror exit failure rollback
begin
   ptl_env_pkg.assert_not_prod(p_what => 'set_demo_passwords.sql');
end;
/
whenever sqlerror continue none

prompt Setting the demo password for the users of the DCM list, as:
select user as connected_as from dual;

accept p_which char default 'N' prompt 'Which users: N = only without a password (default), A = all of the list: '
accept p_force char default 'Y' prompt 'Must change at first sign-in: Y (default) or N: '
accept p_pw1 char prompt 'Demo password: ' hide
accept p_pw2 char prompt 'Demo password again: ' hide

declare
   co_role_like constant varchar2(30 char) := 'DCM\_ACCESS\_%';
   l_failed pls_integer := 0;
   l_done   pls_integer := 0;
   l_which  varchar2(1 char) := upper(substr(q'~&p_which~', 1, 1));
   l_force  varchar2(1 char) := upper(substr(q'~&p_force~', 1, 1));
begin
   if q'~&p_pw1~' is null or q'~&p_pw1~' <> q'~&p_pw2~' then
      dbms_output.put_line('The two passwords are empty or not equal: nothing was changed.');
      return;
   end if;
   for u in (
      select distinct x.user_name
        from ptl_user x
        join ptl_user_role ur on ur.user_id = x.id
        join ptl_role r on r.id = ur.role_id
       where r.role_code like co_role_like escape '\'
         and x.is_active = 'Y'
         and (l_which = 'A' or x.password_hash is null)
       order by x.user_name
   ) loop
      begin
         ptl_auth_pkg.set_password(p_username => u.user_name, p_new_password => q'~&p_pw1~');
         if l_force = 'N' then
            update ptl_user x set x.must_change_password = 'N' where x.user_name = u.user_name;
         end if;
         l_done := l_done + 1;
      exception
         when others then
            l_failed := l_failed + 1;
            -- the message never contains the password
            dbms_output.put_line(rpad(u.user_name, 20) || ' NOT set: ' || sqlerrm);
      end;
   end loop;
   if l_failed = 0 then
      commit;
      dbms_output.put_line('Committed: password set for ' || l_done || ' user(s); must change at first sign-in: '
                           || case when l_force = 'N' then 'N' else 'Y' end || '.');
   else
      rollback;
      dbms_output.put_line('Rolled back: nothing was changed. ' || ptl_auth_pkg.get_password_rules_text);
   end if;
end;
/

undefine p_pw1
undefine p_pw2
undefine p_which
undefine p_force
set verify on
set feedback on
prompt Done. The password was not saved anywhere except as salted hashes in ptl_user.
