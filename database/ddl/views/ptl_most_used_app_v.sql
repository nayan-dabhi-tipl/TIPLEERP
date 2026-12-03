-- ====================================================================================================
-- view : ptl_most_used_app_v
-- Applications the signed-in APEX user opened most, most visits first (count from MOST_USED_APP_COUNT, days
-- from MOST_USED_DAYS). A projection of ptl_portal_pkg.get_most_used_apps_json (D-048).
-- ====================================================================================================
create or replace view ptl_most_used_app_v as
select u.usage_seq,
       u.app_code,
       u.app_name,
       u.icon_class,
       u.color_hex,
       u.visit_count
  from json_table(
          ptl_portal_pkg.get_most_used_apps_json(sys_context('APEX$SESSION', 'APP_USER')),
          '$[*]' columns (
             usage_seq for ordinality,
             app_code    varchar2(30 char)  path '$.appCode',
             app_name    varchar2(200 char) path '$.appName',
             icon_class  varchar2(60 char)  path '$.icon',
             color_hex   varchar2(7 char)   path '$.color',
             visit_count number             path '$.visitCount'
          )
       ) u;
