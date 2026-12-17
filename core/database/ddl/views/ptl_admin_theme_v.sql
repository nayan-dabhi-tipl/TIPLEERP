-- ====================================================================================================
-- view : ptl_admin_theme_v
-- Themes with origin (CORE shipped, read only; CLIENT editable), availability and the company default.
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_theme_v as
select t.theme_code,
       t.theme_name,
       t.theme_origin_code,
       case when t.theme_origin_code = 'CORE' then 'Shipped (read only)' else 'Client theme' end as origin_text,
       t.is_active,
       t.display_seq,
       ptl_theme_pkg.is_available(t.theme_code) as is_allowed,
       case when t.theme_code = (select upper(cp.param_value) from ptl_config_param cp
                                  where cp.param_code = 'DEFAULT_THEME_CODE') then 'Y' else 'N' end as is_default,
       (select count(*) from ptl_user_theme_pref up where up.theme_code = t.theme_code) as user_count
  from ptl_theme t
 where t.is_active = 'Y'
   -- the theme of one application (from its logo, D-181) is managed on its App settings page
   and t.app_id is null;
