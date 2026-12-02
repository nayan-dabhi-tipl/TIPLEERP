-- ====================================================================================================
-- data : dcm_menu_category
-- Menu categories used by the wireframe.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- A matched row is updated only when a column really changed (null-safe decode), so row_version stays.
-- ====================================================================================================
merge into dcm_menu_category t
using (
   select
          'MASTER' as category_code,
          'Masters' as category_name,
          'fa-database' as icon_class,
          10 as display_seq
     from dual
) s
   on (t.category_code = s.category_code)
 when matched then
   update
      set t.category_name = s.category_name,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.category_name, s.category_name, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      category_code,
      category_name,
      icon_class,
      display_seq
   ) values (
      s.category_code,
      s.category_name,
      s.icon_class,
      s.display_seq
   );

merge into dcm_menu_category t
using (
   select
          'TRANSACTION' as category_code,
          'Transactions' as category_name,
          'fa-file-text-o' as icon_class,
          20 as display_seq
     from dual
) s
   on (t.category_code = s.category_code)
 when matched then
   update
      set t.category_name = s.category_name,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.category_name, s.category_name, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      category_code,
      category_name,
      icon_class,
      display_seq
   ) values (
      s.category_code,
      s.category_name,
      s.icon_class,
      s.display_seq
   );

merge into dcm_menu_category t
using (
   select
          'APPROVAL' as category_code,
          'Approvals' as category_name,
          'fa-check-circle' as icon_class,
          30 as display_seq
     from dual
) s
   on (t.category_code = s.category_code)
 when matched then
   update
      set t.category_name = s.category_name,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.category_name, s.category_name, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      category_code,
      category_name,
      icon_class,
      display_seq
   ) values (
      s.category_code,
      s.category_name,
      s.icon_class,
      s.display_seq
   );

merge into dcm_menu_category t
using (
   select
          'REPORT' as category_code,
          'Reports' as category_name,
          'fa-bar-chart' as icon_class,
          40 as display_seq
     from dual
) s
   on (t.category_code = s.category_code)
 when matched then
   update
      set t.category_name = s.category_name,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.category_name, s.category_name, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      category_code,
      category_name,
      icon_class,
      display_seq
   ) values (
      s.category_code,
      s.category_name,
      s.icon_class,
      s.display_seq
   );

merge into dcm_menu_category t
using (
   select
          'SETUP' as category_code,
          'Setup' as category_name,
          'fa-sliders' as icon_class,
          50 as display_seq
     from dual
) s
   on (t.category_code = s.category_code)
 when matched then
   update
      set t.category_name = s.category_name,
          t.icon_class = s.icon_class,
          t.display_seq = s.display_seq
    where decode(t.category_name, s.category_name, 0, 1) = 1
       or decode(t.icon_class, s.icon_class, 0, 1) = 1
       or decode(t.display_seq, s.display_seq, 0, 1) = 1
 when not matched then
   insert (
      category_code,
      category_name,
      icon_class,
      display_seq
   ) values (
      s.category_code,
      s.category_name,
      s.icon_class,
      s.display_seq
   );

commit;
