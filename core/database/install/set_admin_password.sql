-- ====================================================================================================
-- set_admin_password.sql
-- Sets the first password of the portal administrator created by ptl_portal_pkg.ensure_admin (install_core.sql with the
-- admin_user argument). RUN BY THE PERSON WHO INSTALLS THE PORTAL ONLY, in SQLcl, connected as the portal schema:
--    sql -name <connection> @set_admin_password.sql <ADMIN_USER>
-- The password is typed at a hidden prompt (accept ... hide). It is never passed to an AI tool, never written to
-- a file and never committed. It must follow the rules (Security keys of the environment settings: length, characters,
-- not the user name, not one of the last passwords)
-- and must not contain
-- the characters ~ or ' . The administrator must change it at the first login (ptl_auth_pkg.set_password sets
-- must_change_password = Y). 'set verify off' stops SQLcl from printing the substituted text.
-- ====================================================================================================
set define on
set verify off
set echo off
set feedback off
set serveroutput on size unlimited
column 1 new_value 1
select '' as "1" from dual where 1 = 0;
define p_user = '&1'

prompt Setting the first password of the administrator as the current user:
select user as connected_as from dual;

accept p_password char prompt 'Password for the administrator: ' hide

declare
   co_user constant ptl_user.user_name%type := upper('&p_user');
begin
   if co_user is null then
      raise_application_error(-20998, 'give the administrator user name as the argument');
   end if;
   if ptl_portal_pkg.is_admin(p_user_name => co_user) <> 'Y' then
      raise_application_error(-20997, co_user || ' is not an active administrator');
   end if;
   ptl_auth_pkg.set_password(p_username => co_user, p_new_password => q'~&p_password~');
   commit;
   dbms_output.put_line(co_user || ' password set; the user must change it at the first login.');
exception
   when others then
      rollback;
      -- the message never contains the password
      dbms_output.put_line('NOT set: ' || sqlerrm);
end;
/

undefine p_password
undefine p_user
set verify on
set feedback on
prompt Done. The password was not saved anywhere except as a salted hash in ptl_user.
