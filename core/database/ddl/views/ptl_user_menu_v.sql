-- ====================================================================================================
-- view : ptl_user_menu_v
-- Menus of the signed-in APEX user (ptl_session_pkg.find_user_name): one row per menu, with its application
-- and category. A projection of ptl_portal_pkg.get_user_apps_json (D-048); the package decides who may see what.
-- Without a signed-in user the package raises ORA-20201 (portal user not found): read the view in an APEX session.
-- ====================================================================================================
create or replace view ptl_user_menu_v as
select m.app_seq,
       m.app_code,
       m.category_seq,
       m.category_code,
       m.category_name,
       m.category_icon,
       m.menu_seq,
       m.menu_code,
       m.menu_name,
       m.page_alias,
       m.menu_icon
  from json_table(
          ptl_portal_pkg.get_user_apps_json(ptl_session_pkg.find_user_name),
          '$[*]' columns (
             app_seq for ordinality,
             app_code varchar2(30 char) path '$.appCode',
             nested path '$.categories[*]' columns (
                category_seq for ordinality,
                category_code varchar2(30 char)  path '$.code',
                category_name varchar2(100 char) path '$.name',
                category_icon varchar2(60 char)  path '$.icon',
                nested path '$.menus[*]' columns (
                   menu_seq for ordinality,
                   menu_code  varchar2(60 char)  path '$.code',
                   menu_name  varchar2(200 char) path '$.name',
                   page_alias varchar2(100 char) path '$.pageAlias',
                   menu_icon  varchar2(60 char)  path '$.icon'
                )
             )
          )
       ) m;
