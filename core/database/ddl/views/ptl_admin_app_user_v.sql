-- ====================================================================================================
-- view : ptl_admin_app_user_v
-- The users of every application (Phase C, D-166): one row per application and user, from direct access
-- (ptl_app_user) and from role access (active roles, ptl_role_app). Level: the direct level, or APP_USER for
-- role access only. Only direct rows can be changed (has_direct = Y); role rows are read only.
-- Admin Console page "Users of my app". Read only; changes go through ptl_access_pkg.
-- ====================================================================================================
create or replace view ptl_admin_app_user_v as
with acc as (
   select au.app_id,
          au.user_id,
          au.access_level,
          'DIRECT' as source_code,
          cast(null as varchar2(30 char)) as role_code
     from ptl_app_user au
   union all
   select ra.app_id,
          ur.user_id,
          cast(null as varchar2(10 char)) as access_level,
          'ROLE' as source_code,
          r.role_code
     from ptl_user_role ur
     join ptl_role r
       on r.id = ur.role_id
     join ptl_role_app ra
       on ra.role_id = r.id
    where r.is_active = 'Y'
)
select a.app_code,
       a.app_name,
       u.user_name,
       u.full_name,
       u.email,
       coalesce(max(acc.access_level), 'APP_USER') as access_level,
       case coalesce(max(acc.access_level), 'APP_USER') when 'APP_ADMIN' then 'App Admin' else 'App User' end
          as access_level_text,
       max(case when acc.source_code = 'DIRECT' then 'Y' else 'N' end) as has_direct,
       case
          when max(case when acc.source_code = 'DIRECT' then 1 else 0 end) = 1
           and max(case when acc.source_code = 'ROLE' then 1 else 0 end) = 1 then 'Direct and role'
          when max(case when acc.source_code = 'DIRECT' then 1 else 0 end) = 1 then 'Direct'
          else 'Role'
       end as source_text,
       listagg(distinct acc.role_code, ', ') within group (order by acc.role_code) as role_codes,
       case
          when u.is_active = 'N' then 'Inactive'
          when s.is_locked = 'Y' then 'Locked'
          when max(case when u.password_hash is null then 1 else 0 end) = 1 then 'No password'
          else 'Active'
       end as status_text,
       -- UI fix 1: code of the status badge (ACTIVE, INACTIVE, LOCKED, NO_PASSWORD)
       case
          when u.is_active = 'N' then 'INACTIVE'
          when s.is_locked = 'Y' then 'LOCKED'
          when max(case when u.password_hash is null then 1 else 0 end) = 1 then 'NO_PASSWORD'
          else 'ACTIVE'
       end as status_code
  from acc
  join ptl_app a
    on a.id = acc.app_id
  join ptl_user u
    on u.id = acc.user_id
  join ptl_user_security_v s
    on s.user_name = u.user_name
 group by a.app_code, a.app_name, u.user_name, u.full_name, u.email, u.is_active, s.is_locked;
