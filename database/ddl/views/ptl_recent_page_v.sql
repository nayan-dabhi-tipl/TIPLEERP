-- ====================================================================================================
-- view : ptl_recent_page_v
-- Last pages opened by the signed-in APEX user, newest first (count from RECENT_PAGE_COUNT), one row per page.
-- A projection of ptl_portal_pkg.get_recent_pages_json (D-048). The relative time text comes from
-- ptl_portal_ui_pkg.get_relative_time_text.
-- ====================================================================================================
create or replace view ptl_recent_page_v as
select r.recent_seq,
       r.app_code,
       r.app_name,
       r.app_alias,
       r.icon_class,
       r.color_hex,
       r.page_alias,
       r.page_title,
       r.menu_code,
       r.category_name,
       r.visited_at
  from json_table(
          ptl_portal_pkg.get_recent_pages_json(sys_context('APEX$SESSION', 'APP_USER')),
          '$[*]' columns (
             recent_seq for ordinality,
             app_code      varchar2(30 char)  path '$.appCode',
             app_name      varchar2(200 char) path '$.appName',
             app_alias     varchar2(60 char)  path '$.appAlias',
             icon_class    varchar2(60 char)  path '$.icon',
             color_hex     varchar2(7 char)   path '$.color',
             page_alias    varchar2(100 char) path '$.pageAlias',
             page_title    varchar2(255 char) path '$.pageTitle',
             menu_code     varchar2(60 char)  path '$.menuCode',
             category_name varchar2(100 char) path '$.categoryName',
             visited_at    varchar2(30 char)  path '$.visitedAt'
          )
       ) r;
