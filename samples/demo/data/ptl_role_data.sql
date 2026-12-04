-- ====================================================================================================
-- data : ptl_role
-- SAMPLE roles matching the demo users (the role ERP_ADMIN is a core role).
-- Re-runnable: merge on the business key, insert only. A row that exists is never updated (D-010, D-087).
-- Ids are never written or compared.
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
