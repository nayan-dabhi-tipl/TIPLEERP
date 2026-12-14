-- =====================================================================================================================
-- uninstall.sql - removes the provisioning robot of the ERP portal (Phase 7, D-173). Run as ADMIN in OCI Database
-- Actions > SQL with "Run Script" (F5).
-- It finds the robot (the owner of the package PTL_PROVISION, else the user PTL_PROVISIONER; D-176). It refuses while
-- any application schema made by the robot still exists (it lists them): those hold application data and are never
-- dropped here. Otherwise it drops the robot with everything it owns (package, log and config tables, jobs); its
-- grants go with it. Nothing else is touched.
-- =====================================================================================================================
set serveroutput on

declare
   co_robot_name constant varchar2(128) := 'PTL_PROVISIONER';   -- the product name setup.sql gives the robot
   co_robot varchar2(128);
   l_count  pls_integer;
   l_left   varchar2(32767);
   l_rows   sys_refcursor;
   l_name   varchar2(128);

   procedure p(p_text in varchar2 default null) is
   begin
      dbms_output.put_line(p_text);
   end p;
begin
   dbms_output.enable(null);
   p('PTL UNINSTALL - ' || to_char(systimestamp, 'YYYY-MM-DD HH24:MI:SS TZR') || ' - run by ' || user);
   if user <> 'ADMIN' then
      raise_application_error(-20800, 'Run uninstall.sql as ADMIN (now: ' || user || ').');
   end if;

   select count(*), max(o.owner)
     into l_count, co_robot
     from dba_objects o
    where o.object_name = 'PTL_PROVISION'
      and o.object_type = 'PACKAGE';
   if l_count > 1 then
      raise_application_error(-20800, l_count || ' schemas own a package PTL_PROVISION: ask the portal team.');
   end if;
   co_robot := dbms_assert.simple_sql_name(coalesce(co_robot, co_robot_name));
   p;
   p('== 1. Robot user ' || co_robot || ' ' || rpad('=', 70, '='));
   select count(*) into l_count from dba_users d where d.username = co_robot;
   if l_count = 0 then
      p('   ' || co_robot || ' does not exist: nothing to uninstall.');
      p('UNINSTALL OK');
      return;
   end if;

   p;
   p('== 2. Application schemas made by the robot ' || rpad('=', 55, '='));
   select count(*) into l_count from dba_tables d where d.owner = co_robot and d.table_name = 'PTL_PROVISION_LOG';
   if l_count > 0 then
      -- schemas with a successful CREATE_SCHEMA and no later successful DROP_SCHEMA that still exist
      open l_rows for
         'select distinct c.schema_name
            from ' || co_robot || '.ptl_provision_log c
            join dba_users u
              on u.username = c.schema_name
           where c.action_code = ''CREATE_SCHEMA''
             and c.status_code = ''OK''
             and not exists (select null
                               from ' || co_robot || '.ptl_provision_log d
                              where d.schema_name = c.schema_name
                                and d.action_code = ''DROP_SCHEMA''
                                and d.status_code = ''OK''
                                and d.log_id > c.log_id)
           order by c.schema_name';
      loop
         fetch l_rows into l_name;
         exit when l_rows%notfound;
         l_left := l_left || chr(10) || '   ' || l_name;
      end loop;
      close l_rows;
   end if;
   if l_left is not null then
      p('UNINSTALL REFUSED: these schemas made by the robot still exist:' || l_left);
      p('They hold application data. Ask the portal team; they are removed only through the Admin Console first.');
      return;
   end if;
   p('   none');

   p;
   p('== 3. Drop ' || co_robot || ' ' || rpad('=', 80, '='));
   -- scheduler jobs of the robot are dropped with the user; drop user cascade removes package, tables and grants
   execute immediate 'drop user ' || co_robot || ' cascade';
   p('   done: drop user ' || co_robot || ' cascade');
   p('UNINSTALL OK');
end;
/
