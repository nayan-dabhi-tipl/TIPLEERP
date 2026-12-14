-- ====================================================================================================
-- view : ptl_user_app_v
-- Applications of the signed-in APEX user (ptl_session_pkg.find_user_name), one row per application,
-- in display order, with the number of menus and categories, the status and in_setup = Y for an application in
-- set-up (Phase 4, D-170: shown with the badge In setup to the Module Admin and its App Admins). A projection of
-- ptl_portal_pkg.get_user_apps_json (D-048): the package stays the only place that knows who may see what.
-- Without a signed-in user the package raises ORA-20201 (portal user not found): read the view in an APEX session.
-- ====================================================================================================
create or replace view ptl_user_app_v as
select a.app_seq,
       a.app_code,
       a.app_name,
       a.description,
       a.app_alias,
       a.home_page_alias,
       a.icon_class,
       a.color_hex,
       a.status_code,
       case when a.status_code = 'LIVE' then 'N' else 'Y' end as in_setup,
       coalesce(c.menu_count, 0) as menu_count,
       coalesce(c.category_count, 0) as category_count
  from json_table(
          ptl_portal_pkg.get_user_apps_json(ptl_session_pkg.find_user_name),
          '$[*]' columns (
             app_seq for ordinality,
             app_code        varchar2(30 char)  path '$.appCode',
             app_name        varchar2(200 char) path '$.name',
             description     varchar2(500 char) path '$.description',
             app_alias       varchar2(60 char)  path '$.alias',
             home_page_alias varchar2(60 char)  path '$.homePage',
             icon_class      varchar2(60 char)  path '$.icon',
             color_hex       varchar2(7 char)   path '$.color',
             status_code     varchar2(20 char)  path '$.status'
          )
       ) a
  left join (
          select v.app_code,
                 count(v.menu_code) as menu_count,
                 count(distinct v.category_code) as category_count
            from ptl_user_menu_v v
           group by v.app_code
       ) c
    on c.app_code = a.app_code;
