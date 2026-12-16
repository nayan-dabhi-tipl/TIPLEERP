-- =====================================================================================================================
-- upgrade_robot_002.sql - gives an INSTALLED provisioning robot a read-only package (Phase 7B, D-180).
-- Run as ADMIN in OCI Database Actions > SQL with "Run Script" (F5), after setup.sql or upgrade_robot_001.sql.
-- Why: core/tools/pull_app.py copies an application into the repository. The definitions (DDL) of the objects in its
-- schema can be read only with SELECT_CATALOG_ROLE, which the portal does not have and does not get.
-- What it adds, all owned by PTL_PROVISIONER:
--    table     PTL_PROVISION_DDL_ROW  the rows of one read, removed when the read ends
--    procedure PTL_PROVISION_DDL_RUN  the read itself; runs only in a scheduler job of the robot (no grant)
--    package   PTL_PROVISION_READ     schema_ddl(p_schema): the DDL of one schema the robot made, as JSON;
--                                     EXECUTE only for the portal schema (PROXY_GRANTEE of PTL_ROBOT_CONFIG)
-- What it never does: it changes nothing in an application schema, reads no table data, gives no DDL of a schema the
-- robot did not make, and does not touch the package PTL_PROVISION, the log or the limits of the robot. Database links
-- and scheduler jobs are left out (a link can hold credentials). No password anywhere. Idempotent: it can run again.
-- It ends with exactly "RESULT OK (robot can read)" or "RESULT FAILED (...)".
-- To undo only this script: drop the package, the procedure and the table named above. uninstall.sql removes them too.
-- =====================================================================================================================
set serveroutput on

-- ------------------------------------------------------------------ 1. the robot is installed; table
declare
   co_robot constant varchar2(128) := 'PTL_PROVISIONER';   -- the product name setup.sql gives the robot
   l_count  pls_integer;
begin
   select count(*)
     into l_count
     from dba_objects o
    where o.owner = co_robot
      and o.object_name = 'PTL_PROVISION'
      and o.object_type = 'PACKAGE';
   if l_count = 0 then
      raise_application_error(-20800, 'The robot is not installed. Run setup.sql first.');
   end if;
   select count(*)
     into l_count
     from dba_role_privs r
    where r.grantee = co_robot
      and r.granted_role = 'SELECT_CATALOG_ROLE'
      and r.default_role = 'YES';
   if l_count = 0 then
      raise_application_error(-20800, 'PTL_PROVISIONER does not have SELECT_CATALOG_ROLE. Run setup.sql again.');
   end if;
   select count(*)
     into l_count
     from dba_tables t
    where t.owner = co_robot
      and t.table_name = 'PTL_PROVISION_DDL_ROW';
   if l_count = 0 then
      execute immediate 'create table ' || co_robot || '.ptl_provision_ddl_row (
         job_name    varchar2(128 char) not null,
         row_seq     number             not null,
         object_type varchar2(30 char)  not null,
         object_name varchar2(128 char) not null,
         ddl_text    clob,
         error_text  varchar2(1000 char),
         constraint ptl_pk_provision_ddl_row primary key (job_name, row_seq)
      )';
      dbms_output.put_line('done: table PTL_PROVISION_DDL_ROW');
   else
      dbms_output.put_line('table PTL_PROVISION_DDL_ROW exists already');
   end if;
end;
/

-- ------------------------------------------------------------------ 2. the read (runs in a job of the robot)
-- authid current_user: only so the default roles of the job's owner (SELECT_CATALOG_ROLE) count inside it; in a
-- definer-rights unit roles are off and dbms_metadata does not show the objects of another schema
create or replace procedure ptl_provisioner.ptl_provision_ddl_run(
   p_job    in varchar2,
   p_schema in varchar2,
   p_portal in varchar2
) authid current_user is
   co_error_max constant pls_integer := 1000;
   co_ddl       constant pls_integer := dbms_metadata.session_transform;
   e_no_dependent exception;
   pragma exception_init(e_no_dependent, -31608);   -- the table has no comment or no foreign key
   l_objects sys_refcursor;
   l_type    varchar2(128);
   l_name    varchar2(128);
   l_seq     pls_integer := 0;

   procedure add_row(
      p_type  in varchar2,
      p_ddl   in clob,
      p_error in varchar2 default null
   ) is
   begin
      l_seq := l_seq + 1;
      insert into ptl_provision_ddl_row (job_name, row_seq, object_type, object_name, ddl_text, error_text)
      values (p_job, l_seq, p_type, l_name, p_ddl, substr(p_error, 1, co_error_max));
   end add_row;

   function dependent(p_kind in varchar2) return clob is
   begin
      return dbms_metadata.get_dependent_ddl(p_kind, l_name, p_schema);
   exception
      when e_no_dependent then
         return null;
   end dependent;

   -- the type name dbms_metadata uses
   function metadata_type return varchar2 is
   begin
      return case l_type
                when 'PACKAGE' then 'PACKAGE_SPEC'
                when 'TYPE'    then 'TYPE_SPEC'
                else replace(l_type, ' ', '_')
             end;
   end metadata_type;
begin
   -- readable scripts without the schema name and without storage clauses; foreign keys on their own, so the tables
   -- can be made in any order
   dbms_metadata.set_transform_param(co_ddl, 'SQLTERMINATOR', true);
   dbms_metadata.set_transform_param(co_ddl, 'PRETTY', true);
   dbms_metadata.set_transform_param(co_ddl, 'SEGMENT_ATTRIBUTES', false);
   dbms_metadata.set_transform_param(co_ddl, 'EMIT_SCHEMA', false);
   dbms_metadata.set_transform_param(co_ddl, 'REF_CONSTRAINTS', false, 'TABLE');

   -- left out: the robot's own two tables, synonyms of the portal objects, indexes that belong to a constraint, and
   -- everything the database generates (identity sequences, LOB indexes, tables behind a materialized view)
   open l_objects for
      'select o.object_type, o.object_name
         from dba_objects o
        where o.owner = :s
          and o.object_type in (''SEQUENCE'', ''TYPE'', ''TYPE BODY'', ''TABLE'', ''INDEX'', ''VIEW'',
                                ''MATERIALIZED VIEW'', ''PACKAGE'', ''PACKAGE BODY'', ''PROCEDURE'', ''FUNCTION'',
                                ''TRIGGER'', ''SYNONYM'')
          and o.generated = ''N''
          and o.secondary = ''N''
          and o.subobject_name is null
          and not regexp_like(o.object_name, ''^(BIN|ISEQ|MLOG|RUPD|SYS_)[$_]'')
          and not (o.object_type = ''TABLE'' and o.object_name in (''APP_USERS'', ''APP_SETTINGS''))
          and not (o.object_type = ''TABLE''
                   and exists (select null from dba_mviews m
                                where m.owner = o.owner and m.mview_name = o.object_name))
          and not (o.object_type = ''INDEX''
                   and exists (select null from dba_constraints c
                                where c.index_owner = o.owner and c.index_name = o.object_name))
          and not (o.object_type = ''INDEX''
                   and exists (select null from dba_indexes i
                                where i.owner = o.owner and i.index_name = o.object_name
                                  and i.index_type in (''LOB'', ''IOT - TOP'')))
          and not (o.object_type = ''SYNONYM''
                   and exists (select null from dba_synonyms y
                                where y.owner = o.owner and y.synonym_name = o.object_name
                                  and y.table_owner = :p))
        order by o.object_type, o.object_name'
      using p_schema, p_portal;
   loop
      fetch l_objects into l_type, l_name;
      exit when l_objects%notfound;
      begin
         if l_type = 'TABLE' then
            add_row(l_type, dbms_metadata.get_ddl('TABLE', l_name, p_schema) || dependent('COMMENT'));
            declare
               l_keys clob := dependent('REF_CONSTRAINT');
            begin
               if l_keys is not null then
                  add_row('REF_CONSTRAINT', l_keys);
               end if;
            end;
         else
            add_row(l_type, dbms_metadata.get_ddl(metadata_type, l_name, p_schema));
         end if;
      exception
         when others then
            -- one object that can not be read must not hide the others: its error travels with its row
            add_row(l_type, null, sqlerrm);
      end;
   end loop;
   close l_objects;
   commit;
end ptl_provision_ddl_run;
/

-- ------------------------------------------------------------------ 3. the package the portal calls
create or replace package ptl_provisioner.ptl_provision_read authid definer is
   -- ptl_provision_read - reads the definitions of an application schema the robot made (Phase 7B, D-180). Read only.
   -- JSON array with one object per database object: type, name, ddl (text or null), error (text or null).
   -- Raises ORA-20803 for a schema the robot did not make, ORA-20807 when the read failed.
   function schema_ddl(p_schema in varchar2) return clob;
end ptl_provision_read;
/

create or replace package body ptl_provisioner.ptl_provision_read is
   co_err_not_robot  constant pls_integer := -20803;
   co_err_dictionary constant pls_integer := -20807;
   co_job_timeout_s  constant pls_integer := 300;
   co_ok             constant varchar2(10) := 'OK';

   function schema_ddl(p_schema in varchar2) return clob is
      pragma autonomous_transaction;   -- the job and its rows never touch the caller's transaction
      l_info   json_object_t;
      l_schema varchar2(128);
      l_portal varchar2(128);
      l_job    varchar2(128);
      l_result varchar2(4000);
      l_waited pls_integer := 0;
      l_list   json_array_t := json_array_t();
      l_object json_object_t;
      l_ddl    clob;
   begin
      -- schema_info checks the name against the robot's prefix and tells whether the robot made the schema
      l_info := json_object_t.parse(ptl_provision.schema_info(p_schema => p_schema));
      l_schema := l_info.get_string('schema');
      if not coalesce(l_info.get_boolean('createdByRobot'), false) or not coalesce(l_info.get_boolean('exists'), false)
      then
         raise_application_error(co_err_not_robot, l_schema || ' was not made by this robot.');
      end if;
      l_schema := dbms_assert.simple_sql_name(l_schema);
      select dbms_assert.simple_sql_name(c.config_value)
        into l_portal
        from ptl_robot_config c
       where c.config_key = 'PROXY_GRANTEE';

      l_job := dbms_scheduler.generate_job_name('PTL_DDL_');
      dbms_scheduler.create_job(
         job_name   => l_job,
         job_type   => 'PLSQL_BLOCK',
         job_action => 'declare r varchar2(4000) := ''' || co_ok || '''; begin ptl_provision_ddl_run(''' || l_job
                       || ''', ''' || l_schema || ''', ''' || l_portal || ''');'
                       || ' insert into ptl_provision_job_result (job_name, result_text) values (''' || l_job
                       || ''', r); commit; exception when others then rollback; r := substr(sqlerrm, 1, 4000);'
                       || ' insert into ptl_provision_job_result (job_name, result_text) values (''' || l_job
                       || ''', r); commit; end;',
         enabled    => false,
         auto_drop  => true
      );
      dbms_scheduler.enable(l_job);
      loop
         begin
            select r.result_text into l_result from ptl_provision_job_result r where r.job_name = l_job;
            exit;
         exception
            when no_data_found then
               if l_waited >= co_job_timeout_s then
                  raise_application_error(co_err_dictionary, 'The job ' || l_job || ' did not finish within '
                     || co_job_timeout_s || ' seconds.');
               end if;
         end;
         dbms_session.sleep(1);
         l_waited := l_waited + 1;
      end loop;

      for r in (
         select d.object_type, d.object_name, d.ddl_text, d.error_text
           from ptl_provision_ddl_row d
          where d.job_name = l_job
          order by d.row_seq
      ) loop
         l_object := json_object_t();
         l_object.put('type', r.object_type);
         l_object.put('name', r.object_name);
         if r.ddl_text is null then
            l_object.put_null('ddl');
         else
            l_object.put('ddl', r.ddl_text);
         end if;
         if r.error_text is null then
            l_object.put_null('error');
         else
            l_object.put('error', r.error_text);
         end if;
         l_list.append(l_object);
      end loop;
      l_ddl := l_list.to_clob;
      delete from ptl_provision_ddl_row d where d.job_name = l_job;
      delete from ptl_provision_job_result j where j.job_name = l_job;
      commit;
      if l_result <> co_ok then
         raise_application_error(co_err_dictionary, 'The definitions of ' || l_schema || ' could not be read: '
            || l_result);
      end if;
      return l_ddl;
   exception
      when others then
         rollback;
         raise;
   end schema_ddl;
end ptl_provision_read;
/

-- ------------------------------------------------------------------ 4. who may call it, and the result
declare
   co_robot  constant varchar2(128) := 'PTL_PROVISIONER';
   l_grantee varchar2(128);
   l_bad     varchar2(1000);
   l_count   pls_integer;
begin
   select listagg(o.object_name || ' (' || o.object_type || ')', ', ') within group (order by o.object_name),
          count(case when o.status = 'VALID' then 1 end)
     into l_bad, l_count
     from dba_objects o
    where o.owner = co_robot
      and o.object_name in ('PTL_PROVISION_READ', 'PTL_PROVISION_DDL_RUN');
   if l_count <> 3 then
      for e in (
         select d.name, d.type, d.line, d.text
           from dba_errors d
          where d.owner = co_robot
            and d.name in ('PTL_PROVISION_READ', 'PTL_PROVISION_DDL_RUN')
          order by d.name, d.type, d.sequence
      ) loop
         dbms_output.put_line(e.name || ' ' || e.type || ' line ' || e.line || ': ' || replace(e.text, chr(10), ' '));
      end loop;
      raise_application_error(-20800, 'expected 3 valid objects, found ' || l_count || ' of: '
         || coalesce(l_bad, 'none'));
   end if;
   execute immediate 'select c.config_value from ' || co_robot
                     || '.ptl_robot_config c where c.config_key = ''PROXY_GRANTEE''' into l_grantee;
   execute immediate 'grant execute on ' || co_robot || '.ptl_provision_read to '
                     || dbms_assert.simple_sql_name(l_grantee);
   dbms_output.put_line('done: EXECUTE on PTL_PROVISION_READ for ' || l_grantee);
   dbms_output.put_line('RESULT OK (robot can read)');
exception
   when others then
      dbms_output.put_line('RESULT FAILED (' || sqlerrm || ')');
      dbms_output.put_line('Send this whole output to the portal team.');
end;
/
