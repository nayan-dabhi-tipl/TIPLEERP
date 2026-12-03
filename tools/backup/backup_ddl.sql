-- backup_ddl.sql - writes the DDL of every object of one prefix, one file per object.
-- Run: sql -S -name TIPLERP @tools/backup/backup_ddl.sql <prefix> <output folder>
--   prefix  : dcm or ptl (object name prefix)
--   folder  : existing folder, for example ~/dcm-backups/<timestamp>/ddl
-- Files: NN_<type>_<name>.sql; NN gives the run order (sequences 10, tables 20, foreign keys 30,
-- indexes 40, views 50, package specs 60, package bodies 65, triggers 70). 00_run_all.sql runs them in order.
-- Read-only on the database. Objects with zz in the name (test objects) are skipped.
set define '&'
set verify off
set feedback off
set heading off
set pagesize 0
set linesize 32767
set long 2000000
set longchunksize 2000000
set trimspool on
set termout off
set serveroutput on size unlimited
define pfx = &1
define dir = &2

begin
   dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'SQLTERMINATOR', true);
   dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'SEGMENT_ATTRIBUTES', false);
   dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'STORAGE', false);
   dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'TABLESPACE', false);
   dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'REF_CONSTRAINTS', false);
   dbms_metadata.set_transform_param(dbms_metadata.session_transform, 'PRETTY', true);
end;
/

-- driver script: one spool block per object
spool &dir/_driver.sql
with objs as (
   select 10 as grp, 'SEQUENCE' as mtype, 'seq' as tag, sequence_name as obj
     from user_sequences
    where sequence_name like upper('&pfx') || '\_%' escape '\'
   union all
   select 20, 'TABLE', 'table', table_name
     from user_tables
    where table_name like upper('&pfx') || '\_%' escape '\'
      and temporary = 'N'
   union all
   select 40, 'INDEX', 'index', i.index_name
     from user_indexes i
    where i.table_name like upper('&pfx') || '\_%' escape '\'
      and i.index_type not like 'LOB%'
      and not exists (select 1 from user_constraints c where c.index_name = i.index_name)
   union all
   select 50, 'VIEW', 'view', view_name
     from user_views
    where view_name like upper('&pfx') || '\_%' escape '\'
   union all
   select 60, 'PACKAGE_SPEC', 'pkg', object_name
     from user_objects
    where object_type = 'PACKAGE' and object_name like upper('&pfx') || '\_%' escape '\'
   union all
   select 65, 'PACKAGE_BODY', 'pkgbody', object_name
     from user_objects
    where object_type = 'PACKAGE BODY' and object_name like upper('&pfx') || '\_%' escape '\'
   union all
   select 70, 'TRIGGER', 'trigger', trigger_name
     from user_triggers
    where trigger_name like upper('&pfx') || '\_%' escape '\'
)
select 'spool &dir/' || to_char(grp) || '_' || tag || '_' || lower(obj) || '.sql' || chr(10)
       || 'select dbms_metadata.get_ddl(''' || mtype || ''', ''' || obj || ''') from dual;' || chr(10)
       || 'spool off'
  from objs
 where obj not like '%ZZ%'
 order by grp, obj;
-- foreign keys: one file per table that has references
select 'spool &dir/30_refcons_' || lower(table_name) || '.sql' || chr(10)
       || 'select dbms_metadata.get_dependent_ddl(''REF_CONSTRAINT'', ''' || table_name || ''') from dual;' || chr(10)
       || 'spool off'
  from (select distinct table_name
          from user_constraints
         where constraint_type = 'R'
           and table_name like upper('&pfx') || '\_%' escape '\'
           and table_name not like '%ZZ%')
 order by table_name;
spool off

set termout on
@&dir/_driver.sql
exit
