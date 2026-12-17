-- ====================================================================================================
-- view : ptl_admin_role_v
-- Roles with the number of applications and users and the granted application codes.
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_role_v as
select r.role_code,
       r.role_name,
       r.description,
       r.is_active,
       r.row_version,
       (select count(*) from ptl_role_app ra where ra.role_id = r.id) as app_count,
       (select count(*) from ptl_user_role ur where ur.role_id = r.id) as user_count,
       (select listagg(a.app_code, ':') within group (order by a.display_seq)
          from ptl_role_app ra
          join ptl_app a
            on a.id = ra.app_id
         where ra.role_id = r.id) as app_codes
  from ptl_role r;
