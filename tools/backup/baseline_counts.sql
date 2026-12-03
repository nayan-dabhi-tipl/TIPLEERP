-- baseline_counts.sql - read-only inventory: row count and data hash per dcm_/ptl_ table,
-- object counts by type, invalid objects, APEX application count.
-- Run: sql -S -name TIPLERP @tools/backup/baseline_counts.sql
set serveroutput on size unlimited
set feedback off
set verify off
set linesize 200
set pagesize 0
declare
   l_cols  varchar2(32000);
   l_count number;
   l_hash  number;
begin
   dbms_output.put_line('== TABLES (name | rows | hash) ==');
   for t in (select table_name
               from user_tables
              where (table_name like 'DCM\_%' escape '\' or table_name like 'PTL\_%' escape '\')
                and table_name not like '%ZZ%'
                and temporary = 'N'
              order by table_name)
   loop
      l_cols := null;
      for c in (select column_name
                  from user_tab_columns
                 where table_name = t.table_name
                   and data_type in ('NUMBER', 'VARCHAR2', 'CHAR', 'DATE', 'TIMESTAMP(6)',
                                     'TIMESTAMP(6) WITH TIME ZONE', 'TIMESTAMP(6) WITH LOCAL TIME ZONE')
                 order by column_id)
      loop
         l_cols := l_cols || case when l_cols is not null then q'[ || '|' || ]' end
                   || 'to_char("' || c.column_name || '")';
      end loop;
      execute immediate 'select count(*) from ' || dbms_assert.sql_object_name(t.table_name)
         into l_count;
      if l_cols is null or l_count = 0 then
         l_hash := 0;
      else
         execute immediate 'select coalesce(sum(ora_hash(' || l_cols || ')), 0) from '
            || dbms_assert.sql_object_name(t.table_name)
            into l_hash;
      end if;
      dbms_output.put_line(rpad(t.table_name, 40) || ' | ' || lpad(l_count, 8) || ' | ' || l_hash);
   end loop;
   dbms_output.put_line('== OBJECTS BY TYPE ==');
   for o in (select object_type, count(*) cnt
               from user_objects
              group by object_type
              order by object_type)
   loop
      dbms_output.put_line(rpad(o.object_type, 40) || ' | ' || lpad(o.cnt, 8));
   end loop;
   select count(*) into l_count from user_objects where status <> 'VALID';
   dbms_output.put_line('INVALID OBJECTS: ' || l_count);
   select count(*) into l_count from apex_applications where workspace = 'TIPLERP';
   dbms_output.put_line('APEX APPLICATIONS: ' || l_count);
end;
/
exit
