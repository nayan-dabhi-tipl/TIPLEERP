-- ====================================================================================================
-- data : ptl_role
-- Core role: the administrator. Business roles belong to the client (or to the demo data).
-- Re-runnable: merge on the business key, insert only. A row that exists is never updated (D-010, D-087).
-- Ids are never written or compared.
-- ====================================================================================================
merge into ptl_role t
using (
   select
          'ERP_ADMIN' as role_code,
          'ERP Administrator' as role_name,
          'Administrator of the portal. Configures applications, menus, roles, users and the look.' as description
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
