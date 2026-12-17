-- ====================================================================================================
-- view : ptl_admin_summary_v
-- Figures of the Admin Console dashboard, one row per figure (label, value, order).
-- Admin Console (module-v1 STEP 5, D-148). Read only.
-- ====================================================================================================
create or replace view ptl_admin_summary_v as
select 10 as display_seq, 'Active applications' as summary_label,
       to_char((select count(*) from ptl_app a where a.is_active = 'Y')) as summary_value
  from dual
union all
select 20, 'Applications not built yet (Coming soon)',
       to_char((select count(*) from ptl_admin_app_v v where v.is_active = 'Y' and v.apex_app_id is null))
  from dual
union all
select 30, 'Active menus', to_char((select count(*) from ptl_menu m where m.is_active = 'Y')) from dual
union all
select 40, 'Active users', to_char((select count(*) from ptl_user u where u.is_active = 'Y')) from dual
union all
select 50, 'Locked users', to_char((select count(*) from ptl_user_security_v s where s.is_locked = 'Y')) from dual
union all
-- Phase 10A (D-182): users whose password hash is replaced at their next sign-in
select 55, 'Users with a password in the old format',
       to_char((select count(*) from ptl_user_security_v s where s.hash_format = 'OLD'))
  from dual
union all
select 60, 'Roles', to_char((select count(*) from ptl_role r where r.is_active = 'Y')) from dual
union all
select 70, 'Errors in the last 7 days',
       to_char((select count(*) from ptl_error_log e where e.logged_at > systimestamp - interval '7' day))
  from dual
union all
select 80, 'Changes in the last 7 days',
       to_char((select count(*) from ptl_change_log c where c.changed_at > systimestamp - interval '7' day))
  from dual
union all
select 90, 'Invalid database objects',
       to_char((select count(*)
                  from user_objects o
                 where o.status <> 'VALID'
                   and o.object_name like 'PTL\_%' escape '\'))
  from dual
union all
select 100, 'Core version',
       -- Fix C-2: the version of the last numbered upgrade script applied (class code rows carry the baseline 1.0.0)
       coalesce((select max(iv.module_version) keep (dense_rank last order by iv.script_name)
                   from ptl_install_version iv
                  where iv.script_name like 'upgrade/%'
                    and iv.status = 'OK'),
                (select max(iv.module_version) keep (dense_rank last order by iv.id) from ptl_install_version iv))
  from dual;
