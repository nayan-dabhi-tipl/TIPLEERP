-- ====================================================================================================
-- view : ptl_admin_app_v
-- Applications with their APEX link state, menus and roles.
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_app_v as
select a.app_code,
       a.app_name,
       a.description,
       a.app_group_name,
       a.apex_app_alias,
       a.home_page_alias,
       a.icon_class,
       a.color_hex,
       a.display_seq,
       a.is_active,
       a.row_version,
       x.application_id as apex_app_id,
       x.application_name as apex_app_name,
       case when x.application_id is null then 'Coming soon' else 'Linked' end as link_status,
       (select count(*) from ptl_menu m where m.app_id = a.id) as menu_count,
       (select count(*) from ptl_menu m where m.app_id = a.id and m.is_active = 'Y') as active_menu_count,
       (select count(*) from ptl_role_app ra where ra.app_id = a.id) as role_count,
       a.updated_by,
       a.updated_at
  from ptl_app a
  left join apex_applications x
    on upper(x.alias) = a.apex_app_alias;
