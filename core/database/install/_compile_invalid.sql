-- _compile_invalid.sql - recompiles the invalid ptl_ objects (packages, bodies, views, triggers) before an install
-- script checks for invalid objects. A change of a package specification invalidates its dependents until they are
-- compiled again; the later install scripts do that, so the check of an earlier script would fail without this
-- step. Only ptl_ objects are touched. Errors of the compile are not raised here: the check that follows reports
-- what stays invalid.
declare
   procedure compile_one(
      p_type in varchar2,
      p_name in varchar2
   ) is
      l_name constant varchar2(128 char) := dbms_assert.simple_sql_name(p_name);
   begin
      execute immediate case p_type
                           when 'PACKAGE BODY' then 'alter package ' || l_name || ' compile body'
                           when 'PACKAGE' then 'alter package ' || l_name || ' compile'
                           else 'alter ' || lower(p_type) || ' ' || l_name || ' compile'
                        end;
   exception
      when others then
         null; -- reported by the invalid-object check that follows
   end compile_one;
begin
   for pass in 1 .. 3 loop
      for o in (select uo.object_name, uo.object_type
                  from user_objects uo
                 where uo.status = 'INVALID'
                   and uo.object_name like 'PTL\_%' escape '\'
                   and uo.object_type in ('PACKAGE', 'PACKAGE BODY', 'VIEW', 'TRIGGER')
                 order by case uo.object_type
                             when 'PACKAGE' then 1
                             when 'VIEW' then 2
                             when 'PACKAGE BODY' then 3
                             else 4
                          end)
      loop
         compile_one(o.object_type, o.object_name);
      end loop;
   end loop;
end;
/
