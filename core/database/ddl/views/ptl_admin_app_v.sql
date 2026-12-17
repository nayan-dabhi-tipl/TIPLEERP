-- ====================================================================================================
-- view : ptl_admin_app_v
-- Applications with their APEX link state, menus, roles, users and App Admins.
-- Phase C (D-166): users = role access UNION direct access (ptl_app_user).
-- Phase 4 (D-170, D-171): status, planned schema, reserved or linked APEX application id, registration dates.
-- Phase 7B (D-180): where the source is kept (source_code, source_text).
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
       a.status_code,
       ptl_registry_pkg.status_label(a.status_code) as status_label,
       a.status_message,
       a.schema_name,
       coalesce(a.registered_on, a.created_at) as registered_on,
       coalesce(a.registered_by, a.created_by) as registered_by,
       a.live_on,
       a.source_code,
       a.last_pulled_on,
       a.repo_path,
       ptl_registry_pkg.source_text(a.source_code, a.last_pulled_on, a.repo_path) as source_text,
       coalesce(a.apex_app_id, x.application_id) as apex_app_id,
       case when x.application_id is null then 'N' else 'Y' end as apex_exists,
       x.application_name as apex_app_name,
       case when x.application_id is null then 'Coming soon' else 'Linked' end as link_status,
       (select count(*) from ptl_menu m where m.app_id = a.id) as menu_count,
       (select count(*) from ptl_menu m where m.app_id = a.id and m.is_active = 'Y') as active_menu_count,
       (select count(*) from ptl_role_app ra where ra.app_id = a.id) as role_count,
       (select count(*)
          from ptl_user u
         where exists (select null
                         from ptl_user_role ur
                         join ptl_role r
                           on r.id = ur.role_id
                         join ptl_role_app ra
                           on ra.role_id = r.id
                        where ur.user_id = u.id
                          and r.is_active = 'Y'
                          and ra.app_id = a.id)
            or exists (select null from ptl_app_user au where au.user_id = u.id and au.app_id = a.id)) as user_count,
       (select listagg(u.full_name, ', ') within group (order by u.full_name)
          from ptl_app_user au
          join ptl_user u
            on u.id = au.user_id
         where au.app_id = a.id
           and au.access_level = 'APP_ADMIN') as app_admin_names,
       a.updated_by,
       a.updated_at
  from ptl_app a
  left join apex_applications x
    on x.application_id = a.apex_app_id
    or (a.apex_app_id is null and upper(x.alias) = a.apex_app_alias);
