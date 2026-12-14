-- ====================================================================================================
-- view : ptl_app_menu_list_v
-- The left menu of a business application (demo-ready T02, D-131): one row for Home, one row per category and one row
-- per menu entry of the CURRENT application (setting APP_CODE) that the signed-in user may see (ptl_user_menu_v), in
-- the columns of an APEX dynamic list (lvl, label, target, is_current, image) plus the sort keys. Read it in an APEX
-- session of a business application (the list ptl-app-menu of the master, subscribed by every application).
-- It uses only objects of the portal schema (no apex_ call directly; Phase 7 step 2b, D-175), so SELECT on it can be
-- granted to the schema of an application made at registration (ptl_app_schema_object).
-- ====================================================================================================
create or replace view ptl_app_menu_list_v as
with cur as (
   select ptl_shell_pkg.get_app_code        as app_code,
          ptl_shell_pkg.get_page_alias      as page_alias,
          ptl_shell_pkg.get_home_page_alias as home_alias
     from dual
), m as (
   select um.category_seq,
          um.category_name,
          um.category_icon,
          um.menu_seq,
          um.menu_code,
          um.menu_name,
          um.page_alias,
          um.menu_icon
     from ptl_user_menu_v um
     join cur c on c.app_code = um.app_code
)
select 1                                                                    as lvl,
       'Home'                                                               as label,
       ptl_shell_pkg.get_home_url                                           as target,
       case when c.page_alias = c.home_alias then 'YES' else 'NO' end       as is_current,
       'fa-home'                                                            as image,
       0                                                                    as sort_category,
       0                                                                    as sort_menu
  from cur c
union all
select distinct
       1,
       m.category_name,
       null,
       'NO',
       m.category_icon,
       m.category_seq,
       0
  from m
union all
select 2,
       m.menu_name,
       ptl_shell_pkg.get_menu_url(p_page_alias => m.page_alias, p_menu_code => m.menu_code),
       case when upper(m.page_alias) = c.page_alias then 'YES' else 'NO' end,
       m.menu_icon,
       m.category_seq,
       m.menu_seq
  from m
  cross join cur c;
