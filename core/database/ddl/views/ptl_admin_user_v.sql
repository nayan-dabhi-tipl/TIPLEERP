-- ====================================================================================================
-- view : ptl_admin_user_v
-- Users without any password column: status, whether a password is set, and roles.
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_user_v as
select u.user_name,
       u.full_name,
       u.email,
       u.designation,
       u.unit_name,
       u.is_active,
       u.is_locked,
       case when u.password_hash is null then 'N' else 'Y' end as has_password,
       u.must_change_password,
       u.row_version,
       (select listagg(r.role_code, ':') within group (order by r.role_code)
          from ptl_user_role ur
          join ptl_role r
            on r.id = ur.role_id
         where ur.user_id = u.id) as role_codes,
       (select listagg(r.role_name, ', ') within group (order by r.role_name)
          from ptl_user_role ur
          join ptl_role r
            on r.id = ur.role_id
         where ur.user_id = u.id) as role_names,
       case
          when u.is_active = 'N' then 'Inactive'
          when u.is_locked = 'Y' then 'Locked'
          when u.password_hash is null then 'No password'
          else 'Active'
       end as status_text,
       u.updated_by,
       u.updated_at
  from ptl_user u;
