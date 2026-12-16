-- ====================================================================================================
-- data : ptl_user
-- SAMPLE users. user_name must equal the APEX login name; create the same users in the workspace.
-- Re-runnable: merge on the business key, insert only. A row that exists is never updated (D-010, D-087).
-- is_demo: the sample employees can not sign in when ENV_TYPE is PROD (Phase 10A, D-182).
-- Ids are never written or compared.
-- ====================================================================================================
merge into ptl_user t
using (
   select
          'RAHUL' as user_name,
          'Rahul Mehta' as full_name,
          'Finance Controller' as designation,
          'Corporate Office, New Delhi' as unit_name,
          'Y' as is_demo
     from dual
) s
   on (t.user_name = s.user_name)
 when not matched then
   insert (
      user_name,
      full_name,
      designation,
      unit_name,
      is_demo
   ) values (
      s.user_name,
      s.full_name,
      s.designation,
      s.unit_name,
      s.is_demo
   );

merge into ptl_user t
using (
   select
          'PRIYA' as user_name,
          'Priya Nair' as full_name,
          'Store Officer' as designation,
          'Kota Unit' as unit_name,
          'Y' as is_demo
     from dual
) s
   on (t.user_name = s.user_name)
 when not matched then
   insert (
      user_name,
      full_name,
      designation,
      unit_name,
      is_demo
   ) values (
      s.user_name,
      s.full_name,
      s.designation,
      s.unit_name,
      s.is_demo
   );

merge into ptl_user t
using (
   select
          'AMIT' as user_name,
          'Amit Verma' as full_name,
          'Plant Head' as designation,
          'Ajbapur Sugar Unit' as unit_name,
          'Y' as is_demo
     from dual
) s
   on (t.user_name = s.user_name)
 when not matched then
   insert (
      user_name,
      full_name,
      designation,
      unit_name,
      is_demo
   ) values (
      s.user_name,
      s.full_name,
      s.designation,
      s.unit_name,
      s.is_demo
   );

merge into ptl_user t
using (
   select
          'DCM_ADMIN' as user_name,
          'System Admin' as full_name,
          'ERP Administrator' as designation,
          'IT, Corporate Office' as unit_name,
          'N' as is_demo
     from dual
) s
   on (t.user_name = s.user_name)
 when not matched then
   insert (
      user_name,
      full_name,
      designation,
      unit_name,
      is_demo
   ) values (
      s.user_name,
      s.full_name,
      s.designation,
      s.unit_name,
      s.is_demo
   );

commit;
