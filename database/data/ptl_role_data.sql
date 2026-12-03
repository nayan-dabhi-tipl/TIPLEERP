-- ====================================================================================================
-- data : ptl_role
-- SAMPLE roles matching the four demo users of the wireframe.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- A matched row is updated only when a column really changed (null-safe decode), so row_version stays.
-- ====================================================================================================
merge into ptl_role t
using (
   select
          'FINANCE_CONTROLLER' as role_code,
          'Finance Controller' as role_name,
          'Sample role from the wireframe user Rahul Mehta.' as description
     from dual
) s
   on (t.role_code = s.role_code)
 when matched then
   update
      set t.role_name = s.role_name,
          t.description = s.description
    where decode(t.role_name, s.role_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      role_code,
      role_name,
      description
   ) values (
      s.role_code,
      s.role_name,
      s.description
   );

merge into ptl_role t
using (
   select
          'STORE_OFFICER' as role_code,
          'Store Officer' as role_name,
          'Sample role from the wireframe user Priya Nair.' as description
     from dual
) s
   on (t.role_code = s.role_code)
 when matched then
   update
      set t.role_name = s.role_name,
          t.description = s.description
    where decode(t.role_name, s.role_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      role_code,
      role_name,
      description
   ) values (
      s.role_code,
      s.role_name,
      s.description
   );

merge into ptl_role t
using (
   select
          'PLANT_HEAD' as role_code,
          'Plant Head' as role_name,
          'Sample role from the wireframe user Amit Verma.' as description
     from dual
) s
   on (t.role_code = s.role_code)
 when matched then
   update
      set t.role_name = s.role_name,
          t.description = s.description
    where decode(t.role_name, s.role_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      role_code,
      role_name,
      description
   ) values (
      s.role_code,
      s.role_name,
      s.description
   );

merge into ptl_role t
using (
   select
          'ERP_ADMIN' as role_code,
          'ERP Administrator' as role_name,
          'Sample role from the wireframe user System Admin.' as description
     from dual
) s
   on (t.role_code = s.role_code)
 when matched then
   update
      set t.role_name = s.role_name,
          t.description = s.description
    where decode(t.role_name, s.role_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      role_code,
      role_name,
      description
   ) values (
      s.role_code,
      s.role_name,
      s.description
   );

commit;
