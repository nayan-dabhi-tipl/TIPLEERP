-- ====================================================================================================
-- check_c08_hooks.sql - check C-08: client hooks (module-v1 STEP 5f, D-127, D-152). Read only.
-- 1. every enabled hook is valid: allow-listed client prefix (CLIENT_PREFIXES), never ptl_, exists, one signature,
--    the fixed JSON signature (ptl_hook_pkg.check_enabled_hooks);
-- 2. dynamic SQL in core code only in ptl_hook_pkg (CLAUDE.md section 5: dynamic SQL is allowed only for hooks).
-- Run as the portal schema in SQLcl, stdin closed (or core/tools/check_c08.sh, which also sets the exit code):
--    sql -S -name <connection> @check_c08_hooks.sql < /dev/null
-- Output: one line "C-08 FAIL ..." per violation and a last line "C-08 RESULT: PASS (...)" or "C-08 RESULT: FAIL (...)".
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off
declare
   l_violations pls_integer := 0;
   l_hooks      pls_integer;
   l_bad        sys.odcivarchar2list;
begin
   select count(*) into l_hooks from ptl_hook h where h.is_enabled = 'Y';
   l_bad := ptl_hook_pkg.check_enabled_hooks;
   for i in 1 .. l_bad.count loop
      l_violations := l_violations + 1;
      dbms_output.put_line('C-08 FAIL hook ' || l_bad(i));
   end loop;
   for s in (select us.name, us.type, us.line
               from user_source us
              where us.name like 'PTL\_%' escape '\'
                and us.name <> 'PTL_HOOK_PKG'
                and regexp_like(us.text, '(execute\s+immediate|dbms_sql\.)', 'i')
                and not regexp_like(us.text, '^\s*--')
              order by us.name, us.type, us.line)
   loop
      l_violations := l_violations + 1;
      dbms_output.put_line('C-08 FAIL dynamic SQL outside ptl_hook_pkg: ' || s.name || ' (' || s.type || ') line '
                           || s.line);
   end loop;
   dbms_output.put_line('C-08 RESULT: ' || case when l_violations = 0 then 'PASS' else 'FAIL' end
                        || ' (' || l_violations || ' violation(s), ' || l_hooks || ' enabled hook(s) checked)');
end;
/
exit
