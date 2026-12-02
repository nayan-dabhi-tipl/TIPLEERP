-- ====================================================================================================
-- data : dcm_role_app
-- SAMPLE: applications per role, as in the wireframe.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- ====================================================================================================
merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'FIN'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'PUR'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'SAL'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'GST'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'BUD'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'TRS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'FA'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'MIS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'TRV'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'FINANCE_CONTROLLER'
      and a.app_code = 'CON'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'STORE_OFFICER'
      and a.app_code = 'INV'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'STORE_OFFICER'
      and a.app_code = 'PUR'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'STORE_OFFICER'
      and a.app_code = 'GATE'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'STORE_OFFICER'
      and a.app_code = 'WB'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'STORE_OFFICER'
      and a.app_code = 'LOG'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'SUG'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'CANE'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'PRD'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'QC'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'MNT'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'PWR'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'EHS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'INV'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'WB'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'LOG'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'ATT'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'HRM'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'PUR'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'GATE'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'PRJ'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'DMS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'MIS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'TRV'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'FER'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'PLANT_HEAD'
      and a.app_code = 'CHL'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'FIN'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'PUR'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'INV'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'SAL'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'HRM'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'PAY'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'ATT'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'PRD'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'QC'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'MNT'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'CANE'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'SUG'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'FER'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'CHL'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'PWR'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'LOG'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'WB'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'GATE'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'VEN'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'CUS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'FA'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'GST'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'BUD'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'TRS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'EHS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'PRJ'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'CON'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'DMS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'TRV'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

merge into dcm_role_app t
using (
   select r.id as role_id,
          a.id as app_id
     from dcm_role r
     cross join dcm_app a
    where r.role_code = 'ERP_ADMIN'
      and a.app_code = 'MIS'
) s
   on (t.role_id = s.role_id and t.app_id = s.app_id)
 when not matched then
   insert (
      role_id,
      app_id
   ) values (
      s.role_id,
      s.app_id
   );

commit;
