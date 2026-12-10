-- ====================================================================================================
-- uninstall_core.sql - removes every ptl_ object of the connected schema. DEVELOPMENT ONLY, never part of an
-- upgrade (Phase 03b T36). Run as the portal schema in SQLcl, stdin closed:
--    sql -S -name <connection> @uninstall_core.sql <confirm> [<force>] [<dry_run>] < /dev/null
--    confirm   must be YES, otherwise the script refuses and drops nothing
--    force     YES to remove the schema although client tables hold rows (BACK UP FIRST: tools/backup/backup_all.sh)
--    dry_run   YES to print what would be dropped and drop nothing
-- Refuses (drops nothing) when a client table, any ptl_ table except the core tables below, holds rows and force is
-- not YES. Only objects whose name starts with ptl_ are touched; the SQLcl tool table DBTOOLS$MCP_LOG and every other
-- object are never listed. The core tables are the registry classes R and C (core/database/ptl_table_owner.csv,
-- check C-05 compares them with the constant co_core_tables below).
-- ====================================================================================================
set define on
set verify off
set feedback off
set serveroutput on size unlimited
whenever sqlerror exit failure rollback
column 1 new_value 1 noprint
column 2 new_value 2 noprint
column 3 new_value 3 noprint
select '' as "1", '' as "2", '' as "3" from dual where 1 = 0;
define p_confirm = '&1'
define p_force = '&2'
define p_dry = '&3'

declare
   co_confirm     constant varchar2(10 char) := coalesce(upper('&p_confirm'), '-');
   co_force       constant varchar2(10 char) := coalesce(upper('&p_force'), '-');
   co_dry_run     constant varchar2(10 char) := coalesce(upper('&p_dry'), '-');
   co_core_tables constant varchar2(4000 char) :=
      ',PTL_MENU_POSITION,PTL_MENU_DISPLAY,PTL_INSTALL_VERSION,PTL_CONFIG_PARAM_RULE,PTL_HOOK_POINT,'
      || 'PTL_DESIGN_PROFILE,PTL_DESIGN_TOKEN,PTL_SIGNIN_LAYOUT,';

   l_rows     number;
   l_client   number := 0;
   l_list     varchar2(4000 char);
   l_dropped  pls_integer := 0;

   procedure run(p_sql in varchar2) is
   begin
      dbms_output.put_line('   ' || p_sql);
      if co_dry_run <> 'YES' then
         execute immediate p_sql;
      end if;
      l_dropped := l_dropped + 1;
   end run;
begin
   if co_confirm <> 'YES' then
      raise_application_error(-20970, 'uninstall_core refused: the first argument must be YES (confirm). '
         || 'Nothing was dropped.');
   end if;
   for t in (select ut.table_name
               from user_tables ut
              where ut.table_name like 'PTL\_%' escape '\'
                and ut.temporary = 'N'
                and instr(co_core_tables, ',' || ut.table_name || ',') = 0
              order by ut.table_name)
   loop
      execute immediate 'select count(*) from ' || dbms_assert.sql_object_name(t.table_name) into l_rows;
      if l_rows > 0 then
         l_client := l_client + l_rows;
         l_list := substr(l_list || case when l_list is not null then ', ' end || lower(t.table_name) || ' ' || l_rows,
                          1, 3900);
      end if;
   end loop;
   if l_client > 0 and co_force <> 'YES' then
      raise_application_error(-20971, 'uninstall_core refused: client tables hold ' || l_client || ' row(s) ('
         || l_list || '). Back up first, then run again with force YES. Nothing was dropped.');
   end if;
   dbms_output.put_line('uninstall_core: '
      || case when co_dry_run = 'YES' then 'DRY RUN, nothing is dropped' else 'dropping' end
      || ' (client rows: ' || l_client || ', force: ' || co_force || ')');
   for o in (select uo.object_type, uo.object_name
               from user_objects uo
              where uo.object_name like 'PTL\_%' escape '\'
                and uo.object_type in ('VIEW', 'PACKAGE', 'TRIGGER')
              order by case uo.object_type when 'VIEW' then 1 when 'PACKAGE' then 2 else 3 end, uo.object_name)
   loop
      run('drop ' || lower(o.object_type) || ' ' || dbms_assert.simple_sql_name(o.object_name));
   end loop;
   for t in (select ut.table_name
               from user_tables ut
              where ut.table_name like 'PTL\_%' escape '\'
                and ut.temporary = 'N'
              order by ut.table_name)
   loop
      run('drop table ' || dbms_assert.simple_sql_name(t.table_name) || ' cascade constraints purge');
   end loop;
   for s in (select us.sequence_name from user_sequences us where us.sequence_name like 'PTL\_%' escape '\'
              order by us.sequence_name)
   loop
      run('drop sequence ' || dbms_assert.simple_sql_name(s.sequence_name));
   end loop;
   dbms_output.put_line('uninstall_core: ' || l_dropped || ' statement(s) '
      || case when co_dry_run = 'YES' then 'listed' else 'executed' end);
end;
/
