-- ====================================================================================================
-- check_c02_dependencies.sql - check C-02: core objects depend only on core objects (Phase 03b T38, D-087 rule 2).
-- Every ptl_ object (package, view, trigger, table ...) may depend only on ptl_ objects of its own schema, on SYS, on PUBLIC
-- (public synonyms such as apex_escape) and on APEX objects (schema APEX_nnnnnn). Anything else - for example a view that
-- selects from a client table - is a violation. Read only.
-- Run as the portal schema in SQLcl, stdin closed (or core/tools/check_c02.sh, which also sets the exit code):
--    sql -S -name <connection> @check_c02_dependencies.sql < /dev/null
-- Output: one line "C-02 FAIL <object> (<type>) depends on <owner>.<object> (<type>)" per violation and a last line
-- "C-02 RESULT: PASS" or "C-02 RESULT: FAIL (<n> violation(s), <m> dependencies checked)".
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off
declare
   l_checked    pls_integer := 0;
   l_violations pls_integer := 0;
begin
   for d in (select ud.name, ud.type, ud.referenced_owner, ud.referenced_name, ud.referenced_type
               from user_dependencies ud
              where ud.name like 'PTL\_%' escape '\'
              order by ud.name, ud.referenced_owner, ud.referenced_name)
   loop
      l_checked := l_checked + 1;
      if not (   d.referenced_owner in ('SYS', 'PUBLIC')
              or d.referenced_owner like 'APEX\_%' escape '\'
              or (d.referenced_owner = user and d.referenced_name like 'PTL\_%' escape '\'))
      then
         l_violations := l_violations + 1;
         dbms_output.put_line('C-02 FAIL ' || d.name || ' (' || d.type || ') depends on ' || d.referenced_owner || '.'
                              || d.referenced_name || ' (' || d.referenced_type || ')');
      end if;
   end loop;
   dbms_output.put_line('C-02 RESULT: ' || case when l_violations = 0 then 'PASS' else 'FAIL' end
                        || ' (' || l_violations || ' violation(s), ' || l_checked || ' dependencies checked)');
end;
/
exit
