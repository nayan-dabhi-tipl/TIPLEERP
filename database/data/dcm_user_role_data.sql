-- ====================================================================================================
-- data : dcm_user_role
-- SAMPLE: role of each demo user.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- ====================================================================================================
merge into dcm_user_role t
using (
   select u.id as user_id,
          r.id as role_id
     from dcm_user u
     cross join dcm_role r
    where u.user_name = 'RAHUL'
      and r.role_code = 'FINANCE_CONTROLLER'
) s
   on (t.user_id = s.user_id and t.role_id = s.role_id)
 when not matched then
   insert (
      user_id,
      role_id
   ) values (
      s.user_id,
      s.role_id
   );

merge into dcm_user_role t
using (
   select u.id as user_id,
          r.id as role_id
     from dcm_user u
     cross join dcm_role r
    where u.user_name = 'PRIYA'
      and r.role_code = 'STORE_OFFICER'
) s
   on (t.user_id = s.user_id and t.role_id = s.role_id)
 when not matched then
   insert (
      user_id,
      role_id
   ) values (
      s.user_id,
      s.role_id
   );

merge into dcm_user_role t
using (
   select u.id as user_id,
          r.id as role_id
     from dcm_user u
     cross join dcm_role r
    where u.user_name = 'AMIT'
      and r.role_code = 'PLANT_HEAD'
) s
   on (t.user_id = s.user_id and t.role_id = s.role_id)
 when not matched then
   insert (
      user_id,
      role_id
   ) values (
      s.user_id,
      s.role_id
   );

merge into dcm_user_role t
using (
   select u.id as user_id,
          r.id as role_id
     from dcm_user u
     cross join dcm_role r
    where u.user_name = 'DCM_ADMIN'
      and r.role_code = 'ERP_ADMIN'
) s
   on (t.user_id = s.user_id and t.role_id = s.role_id)
 when not matched then
   insert (
      user_id,
      role_id
   ) values (
      s.user_id,
      s.role_id
   );

commit;
