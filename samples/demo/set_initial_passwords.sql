-- ====================================================================================================
-- set_initial_passwords.sql
-- Sets the first password of the four sample users (RAHUL, PRIYA, AMIT, DCM_ADMIN) in DEV.
-- RUN BY THE PROJECT LEAD ONLY, in SQLcl, connected as WKSP_TIPLERP, from this folder:
--    @set_initial_passwords.sql
-- Passwords are typed at a hidden prompt (accept ... hide). They are never passed to an AI tool, never written to a
-- file and never committed. Each password must follow the rules (Security keys of the environment settings:
-- length, characters, not the user name) and must not contain the characters ~ or ' . Each user must change the password at the first login
-- (ptl_auth_pkg.set_password sets must_change_password = Y, D-032).
-- Known limit (accepted for DEV, D-032): while the call runs, its text contains the password and can be visible in
-- the shared SQL area of the database for a short time. This is why the first password is valid only until the
-- user's first login.
-- 'set verify off' stops SQLcl from printing the substituted text (which would show the password).
-- ====================================================================================================
set define on
set verify off
set echo off
set feedback off
set serveroutput on size unlimited

-- Phase 10A (D-182): refused when ENV_TYPE is PROD
whenever sqlerror exit failure rollback
begin
   ptl_env_pkg.assert_not_prod(p_what => 'set_initial_passwords.sql');
end;
/
whenever sqlerror continue none

prompt Setting the first passwords as the current user:
select user as connected_as from dual;

accept p_rahul char prompt 'Password for RAHUL: ' hide
accept p_priya char prompt 'Password for PRIYA: ' hide
accept p_amit char prompt 'Password for AMIT: ' hide
accept p_admin char prompt 'Password for DCM_ADMIN: ' hide

declare
   l_failed pls_integer := 0;

   procedure set_one(
      p_user_name in varchar2,
      p_password  in varchar2
   ) is
   begin
      ptl_auth_pkg.set_password(p_username => p_user_name, p_new_password => p_password);
      dbms_output.put_line(rpad(p_user_name, 12) || ' password set; the user must change it at the first login');
   exception
      when others then
         l_failed := l_failed + 1;
         -- the message never contains the password
         dbms_output.put_line(rpad(p_user_name, 12) || ' NOT set: ' || sqlerrm);
   end set_one;
begin
   set_one('RAHUL', q'~&p_rahul~');
   set_one('PRIYA', q'~&p_priya~');
   set_one('AMIT', q'~&p_amit~');
   set_one('DCM_ADMIN', q'~&p_admin~');
   if l_failed = 0 then
      commit;
      dbms_output.put_line('Committed: 4 passwords set.');
   else
      rollback;
      dbms_output.put_line('Rolled back: nothing was changed. Fix the rule problem and run the script again.');
   end if;
end;
/

undefine p_rahul
undefine p_priya
undefine p_amit
undefine p_admin
set verify on
set feedback on
prompt Done. The passwords were not saved anywhere except as salted hashes in ptl_user.
