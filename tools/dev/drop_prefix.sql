-- drop_prefix.sql - lists and drops every object of one module prefix in the current schema.
-- Usage:  sql -S -name TIPLERP @tools/dev/drop_prefix.sql <prefix> [LIST|DROP]
--         <prefix> must be ptl or dcm (any other value is refused); default action DROP, LIST only prints.
-- Drops, in this order: views, packages, triggers, tables (cascade constraints purge), sequences. Only objects whose
-- name starts with <prefix>_ are touched; the SQLcl tool table DBTOOLS$MCP_LOG and every other object are never listed.
-- Development tool (D-087 rule: only dcm_ / ptl_ objects may be changed or dropped). No commit is needed (DDL).
set serveroutput on size unlimited
set verify off
set feedback off
column 2 new_value 2
select '' as "2" from dual where 1 = 0;
define p_prefix = '&1'
define p_action = '&2'
declare
   co_prefix  constant varchar2(10 char) := lower('&p_prefix');
   co_action  constant varchar2(10 char) := upper(coalesce('&p_action', 'DROP'));
   l_count    pls_integer := 0;

   procedure run(p_sql in varchar2) is
   begin
      dbms_output.put_line(p_sql);
      if co_action = 'DROP' then
         execute immediate p_sql;
      end if;
      l_count := l_count + 1;
   exception
      when others then
         dbms_output.put_line('   FAILED: ' || sqlerrm);
         raise;
   end run;
begin
   if co_prefix not in ('ptl', 'dcm') then
      raise_application_error(-20001, 'drop_prefix: prefix must be ptl or dcm, got ' || co_prefix);
   end if;
   if co_action not in ('LIST', 'DROP') then
      raise_application_error(-20002, 'drop_prefix: action must be LIST or DROP');
   end if;
   dbms_output.put_line('drop_prefix: ' || co_action || ' of objects named ' || co_prefix || '_*');
   for o in (select object_type, object_name
               from user_objects
              where object_name like upper(co_prefix) || '\_%' escape '\'
                and object_type in ('VIEW', 'PACKAGE', 'TRIGGER')
              order by case object_type when 'VIEW' then 1 when 'PACKAGE' then 2 else 3 end, object_name)
   loop
      run('drop ' || lower(o.object_type) || ' ' || dbms_assert.enquote_name(o.object_name, false));
   end loop;
   for o in (select table_name
               from user_tables
              where table_name like upper(co_prefix) || '\_%' escape '\'
                and temporary = 'N'
              order by table_name)
   loop
      run('drop table ' || dbms_assert.enquote_name(o.table_name, false) || ' cascade constraints purge');
   end loop;
   for o in (select sequence_name
               from user_sequences
              where sequence_name like upper(co_prefix) || '\_%' escape '\'
              order by sequence_name)
   loop
      run('drop sequence ' || dbms_assert.enquote_name(o.sequence_name, false));
   end loop;
   dbms_output.put_line('drop_prefix: ' || l_count || ' statement(s) ' ||
                        case co_action when 'DROP' then 'executed' else 'listed, nothing dropped' end);
end;
/
exit
