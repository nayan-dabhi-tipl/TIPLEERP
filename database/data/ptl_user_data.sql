-- ====================================================================================================
-- data : ptl_user
-- SAMPLE users. user_name must equal the APEX login name; create the same users in the workspace.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- A matched row is updated only when a column really changed (null-safe decode), so row_version stays.
-- ====================================================================================================
merge into ptl_user t
using (
   select
          'RAHUL' as user_name,
          'Rahul Mehta' as full_name,
          'Finance Controller' as designation,
          'Corporate Office, New Delhi' as unit_name
     from dual
) s
   on (t.user_name = s.user_name)
 when matched then
   update
      set t.full_name = s.full_name,
          t.designation = s.designation,
          t.unit_name = s.unit_name
    where decode(t.full_name, s.full_name, 0, 1) = 1
       or decode(t.designation, s.designation, 0, 1) = 1
       or decode(t.unit_name, s.unit_name, 0, 1) = 1
 when not matched then
   insert (
      user_name,
      full_name,
      designation,
      unit_name
   ) values (
      s.user_name,
      s.full_name,
      s.designation,
      s.unit_name
   );

merge into ptl_user t
using (
   select
          'PRIYA' as user_name,
          'Priya Nair' as full_name,
          'Store Officer' as designation,
          'Kota Unit' as unit_name
     from dual
) s
   on (t.user_name = s.user_name)
 when matched then
   update
      set t.full_name = s.full_name,
          t.designation = s.designation,
          t.unit_name = s.unit_name
    where decode(t.full_name, s.full_name, 0, 1) = 1
       or decode(t.designation, s.designation, 0, 1) = 1
       or decode(t.unit_name, s.unit_name, 0, 1) = 1
 when not matched then
   insert (
      user_name,
      full_name,
      designation,
      unit_name
   ) values (
      s.user_name,
      s.full_name,
      s.designation,
      s.unit_name
   );

merge into ptl_user t
using (
   select
          'AMIT' as user_name,
          'Amit Verma' as full_name,
          'Plant Head' as designation,
          'Ajbapur Sugar Unit' as unit_name
     from dual
) s
   on (t.user_name = s.user_name)
 when matched then
   update
      set t.full_name = s.full_name,
          t.designation = s.designation,
          t.unit_name = s.unit_name
    where decode(t.full_name, s.full_name, 0, 1) = 1
       or decode(t.designation, s.designation, 0, 1) = 1
       or decode(t.unit_name, s.unit_name, 0, 1) = 1
 when not matched then
   insert (
      user_name,
      full_name,
      designation,
      unit_name
   ) values (
      s.user_name,
      s.full_name,
      s.designation,
      s.unit_name
   );

merge into ptl_user t
using (
   select
          'DCM_ADMIN' as user_name,
          'System Admin' as full_name,
          'ERP Administrator' as designation,
          'IT, Corporate Office' as unit_name
     from dual
) s
   on (t.user_name = s.user_name)
 when matched then
   update
      set t.full_name = s.full_name,
          t.designation = s.designation,
          t.unit_name = s.unit_name
    where decode(t.full_name, s.full_name, 0, 1) = 1
       or decode(t.designation, s.designation, 0, 1) = 1
       or decode(t.unit_name, s.unit_name, 0, 1) = 1
 when not matched then
   insert (
      user_name,
      full_name,
      designation,
      unit_name
   ) values (
      s.user_name,
      s.full_name,
      s.designation,
      s.unit_name
   );

commit;
