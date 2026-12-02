-- ====================================================================================================
-- data : dcm_app
-- SAMPLE: the 30 applications of the wireframe. Replace with the client list.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- A matched row is updated only when a column really changed (null-safe decode), so row_version stays.
-- ====================================================================================================
merge into dcm_app t
using (
   select
          'FIN' as app_code,
          'Finance & Accounts' as app_name,
          'General ledger, vouchers and financial statements' as description,
          'dcm-fin' as apex_app_alias,
          'home' as home_page_alias,
          'fa-inr' as icon_class,
          '#0090c9' as color_hex,
          10 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'PUR' as app_code,
          'Purchase' as app_name,
          'Requisition to purchase order' as description,
          'dcm-pur' as apex_app_alias,
          'home' as home_page_alias,
          'fa-shopping-cart' as icon_class,
          '#d9822b' as color_hex,
          20 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'INV' as app_code,
          'Inventory & Stores' as app_name,
          'Receipts, issues and stock across stores' as description,
          'dcm-inv' as apex_app_alias,
          'home' as home_page_alias,
          'fa-cubes' as icon_class,
          '#1f8a4c' as color_hex,
          30 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'SAL' as app_code,
          'Sales & Distribution' as app_name,
          'Orders, invoicing and dealer sales' as description,
          'dcm-sal' as apex_app_alias,
          'home' as home_page_alias,
          'fa-tag' as icon_class,
          '#7a4fd1' as color_hex,
          40 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'HRM' as app_code,
          'HR Management' as app_name,
          'Employee lifecycle and organisation' as description,
          'dcm-hrm' as apex_app_alias,
          'home' as home_page_alias,
          'fa-users' as icon_class,
          '#c2410c' as color_hex,
          50 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'PAY' as app_code,
          'Payroll' as app_name,
          'Monthly salary, statutory and settlements' as description,
          'dcm-pay' as apex_app_alias,
          'home' as home_page_alias,
          'fa-bank' as icon_class,
          '#0e7490' as color_hex,
          60 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'ATT' as app_code,
          'Attendance & Leave' as app_name,
          'Attendance, shifts and leave' as description,
          'dcm-att' as apex_app_alias,
          'home' as home_page_alias,
          'fa-clock-o' as icon_class,
          '#b8325a' as color_hex,
          70 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'PRD' as app_code,
          'Production Planning' as app_name,
          'Plans, work orders and daily output' as description,
          'dcm-prd' as apex_app_alias,
          'home' as home_page_alias,
          'fa-industry' as icon_class,
          '#5b7a12' as color_hex,
          80 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'QC' as app_code,
          'Quality Control' as app_name,
          'Sampling, lab tests and batch release' as description,
          'dcm-qc' as apex_app_alias,
          'home' as home_page_alias,
          'fa-flask' as icon_class,
          '#0090c9' as color_hex,
          90 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'MNT' as app_code,
          'Plant Maintenance' as app_name,
          'Breakdowns, preventive jobs and spares' as description,
          'dcm-mnt' as apex_app_alias,
          'home' as home_page_alias,
          'fa-wrench' as icon_class,
          '#d9822b' as color_hex,
          100 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'CANE' as app_code,
          'Cane Management' as app_name,
          'Growers, survey, supply and cane payment' as description,
          'dcm-cane' as apex_app_alias,
          'home' as home_page_alias,
          'fa-leaf' as icon_class,
          '#1f8a4c' as color_hex,
          110 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'SUG' as app_code,
          'Sugar Mill Operations' as app_name,
          'Crushing, boiling house and bagging' as description,
          'dcm-sug' as apex_app_alias,
          'home' as home_page_alias,
          'fa-cube' as icon_class,
          '#7a4fd1' as color_hex,
          120 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'FER' as app_code,
          'Fertiliser Distribution' as app_name,
          'Allocation, dispatch and subsidy' as description,
          'dcm-fer' as apex_app_alias,
          'home' as home_page_alias,
          'fa-shopping-bag' as icon_class,
          '#c2410c' as color_hex,
          130 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'CHL' as app_code,
          'Chlor-Vinyl Operations' as app_name,
          'Caustic soda, chlorine and PVC' as description,
          'dcm-chl' as apex_app_alias,
          'home' as home_page_alias,
          'fa-tint' as icon_class,
          '#0e7490' as color_hex,
          140 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'PWR' as app_code,
          'Power Plant' as app_name,
          'Generation, fuel and grid export' as description,
          'dcm-pwr' as apex_app_alias,
          'home' as home_page_alias,
          'fa-bolt' as icon_class,
          '#b8325a' as color_hex,
          150 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'LOG' as app_code,
          'Logistics & Dispatch' as app_name,
          'Freight, loading and trip closure' as description,
          'dcm-log' as apex_app_alias,
          'home' as home_page_alias,
          'fa-truck' as icon_class,
          '#5b7a12' as color_hex,
          160 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'WB' as app_code,
          'Weighbridge' as app_name,
          'Vehicle weighment in and out' as description,
          'dcm-wb' as apex_app_alias,
          'home' as home_page_alias,
          'fa-balance-scale' as icon_class,
          '#0090c9' as color_hex,
          170 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'GATE' as app_code,
          'Gate Entry & Security' as app_name,
          'Visitors and material movement at gate' as description,
          'dcm-gate' as apex_app_alias,
          'home' as home_page_alias,
          'fa-shield' as icon_class,
          '#d9822b' as color_hex,
          180 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'VEN' as app_code,
          'Vendor Portal' as app_name,
          'Supplier self-service' as description,
          'dcm-ven' as apex_app_alias,
          'home' as home_page_alias,
          'fa-shopping-bag' as icon_class,
          '#1f8a4c' as color_hex,
          190 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'CUS' as app_code,
          'Dealer Portal' as app_name,
          'Dealer orders, statements and schemes' as description,
          'dcm-cus' as apex_app_alias,
          'home' as home_page_alias,
          'fa-handshake-o' as icon_class,
          '#7a4fd1' as color_hex,
          200 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'FA' as app_code,
          'Fixed Assets' as app_name,
          'Asset register and depreciation' as description,
          'dcm-fa' as apex_app_alias,
          'home' as home_page_alias,
          'fa-building' as icon_class,
          '#c2410c' as color_hex,
          210 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'GST' as app_code,
          'Taxation & GST' as app_name,
          'GST, e-invoice, e-way bill and TDS' as description,
          'dcm-gst' as apex_app_alias,
          'home' as home_page_alias,
          'fa-percent' as icon_class,
          '#0e7490' as color_hex,
          220 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'BUD' as app_code,
          'Budgeting' as app_name,
          'Budget preparation and control' as description,
          'dcm-bud' as apex_app_alias,
          'home' as home_page_alias,
          'fa-pie-chart' as icon_class,
          '#b8325a' as color_hex,
          230 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'TRS' as app_code,
          'Treasury' as app_name,
          'Funds, deposits, LC and bank guarantees' as description,
          'dcm-trs' as apex_app_alias,
          'home' as home_page_alias,
          'fa-bank' as icon_class,
          '#5b7a12' as color_hex,
          240 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'EHS' as app_code,
          'Safety & Environment' as app_name,
          'Incidents, permits and audits' as description,
          'dcm-ehs' as apex_app_alias,
          'home' as home_page_alias,
          'fa-exclamation-triangle' as icon_class,
          '#0090c9' as color_hex,
          250 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'PRJ' as app_code,
          'Projects' as app_name,
          'Capex projects, progress and bills' as description,
          'dcm-prj' as apex_app_alias,
          'home' as home_page_alias,
          'fa-tasks' as icon_class,
          '#d9822b' as color_hex,
          260 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'CON' as app_code,
          'Contract Management' as app_name,
          'Contracts, renewals and approvals' as description,
          'dcm-con' as apex_app_alias,
          'home' as home_page_alias,
          'fa-pencil-square-o' as icon_class,
          '#1f8a4c' as color_hex,
          270 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'DMS' as app_code,
          'Document Management' as app_name,
          'Central documents with access control' as description,
          'dcm-dms' as apex_app_alias,
          'home' as home_page_alias,
          'fa-folder-open' as icon_class,
          '#7a4fd1' as color_hex,
          280 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'TRV' as app_code,
          'Travel & Expense' as app_name,
          'Travel requests and expense claims' as description,
          'dcm-trv' as apex_app_alias,
          'home' as home_page_alias,
          'fa-plane' as icon_class,
          '#c2410c' as color_hex,
          290 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

merge into dcm_app t
using (
   select
          'MIS' as app_code,
          'Management Reports' as app_name,
          'Business-wide MIS for leadership' as description,
          'dcm-mis' as apex_app_alias,
          'home' as home_page_alias,
          'fa-line-chart' as icon_class,
          '#0e7490' as color_hex,
          300 as display_seq
     from dual
) s
   on (t.app_code = s.app_code)
 when matched then
   update
      set t.app_name = s.app_name,
          t.description = s.description,
          t.apex_app_alias = s.apex_app_alias,
          t.home_page_alias = s.home_page_alias,
          t.icon_class = s.icon_class,
          t.color_hex = s.color_hex,
          t.display_seq = s.display_seq
    where decode(t.app_name, s.app_name, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
       or decode(t.apex_app_alias, s.apex_app_alias, 0, 1) = 1
       or decode(t.home_page_alias, s.home_page_alias, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.color_hex, s.color_hex, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      app_code,
      app_name,
      description,
      apex_app_alias,
      home_page_alias,
      icon_class,
      color_hex,
      display_seq
   ) values (
      s.app_code,
      s.app_name,
      s.description,
      s.apex_app_alias,
      s.home_page_alias,
      s.icon_class,
      s.color_hex,
      s.display_seq
   );

commit;
