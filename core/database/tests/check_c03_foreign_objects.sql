-- ====================================================================================================
-- check_c03_foreign_objects.sql - check C-03 (snapshot part): the objects that are NOT ptl_ (Phase 03b T38, D-087 rule 2).
-- Prints one line per foreign object: "FOREIGN|<type>|<name>|<created>|<last_ddl_time>|<status>|<rows>" (rows for tables).
-- core/tools/check_c03.sh stores the output as a snapshot and compares two snapshots: an install or upgrade of the core must
-- not create, change or remove any of these objects, nor change the rows of a foreign table. Read only.
-- Not listed: system-generated names (SYS_..., ISEQ$$_...: they follow the ptl_ tables they belong to) and the tool table
-- DBTOOLS$MCP_LOG of SQLcl (it changes with every statement an AI tool runs through the MCP server).
-- Run as the portal schema in SQLcl, stdin closed:  sql -S -name <connection> @check_c03_foreign_objects.sql < /dev/null
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set define off
declare
   l_rows varchar2(30 char);
begin
   for o in (select uo.object_type, uo.object_name, uo.created, uo.last_ddl_time, uo.status
               from user_objects uo
              where uo.object_name not like 'PTL\_%' escape '\'
                and uo.object_name not like 'SYS\_%' escape '\'
                and uo.object_name not like 'ISEQ$$\_%' escape '\'
                and uo.object_name not like 'DBTOOLS$%'
              order by uo.object_type, uo.object_name)
   loop
      l_rows := null;
      if o.object_type = 'TABLE' then
         execute immediate 'select count(*) from ' || dbms_assert.enquote_name(o.object_name, false) into l_rows;
      end if;
      dbms_output.put_line('FOREIGN|' || o.object_type || '|' || o.object_name || '|'
                           || to_char(o.created, 'YYYY-MM-DD HH24:MI:SS') || '|'
                           || to_char(o.last_ddl_time, 'YYYY-MM-DD HH24:MI:SS') || '|' || o.status || '|' || l_rows);
   end loop;
   dbms_output.put_line('END|foreign objects listed');
end;
/
exit
