-- ====================================================================================================
-- view : ptl_user_security_v
-- Sign-in state of every user as it counts now (Phase 10A, D-182), from ptl_user and the Security keys:
--    is_locked       a lock after wrong passwords that is older than SECURITY_LOCK_MINUTES is over (N)
--    locked_until    end of such a lock; null = not locked, or locked by an administrator until unlocked
--    is_demo_user    the switch Demo user, or a name starting with SECURITY_DEMO_USER_PREFIX
--    hash_format     CURRENT (PBKDF2-SHA512), OLD (replaced at the next sign-in) or NONE (no password)
-- No password, hash or salt. ptl_auth_pkg decides a sign-in by the same rules.
-- ====================================================================================================
create or replace view ptl_user_security_v as
select u.user_name,
       case
          when u.is_locked = 'Y'
           and (u.locked_at is null or u.locked_at > systimestamp - numtodsinterval(s.lock_minutes, 'MINUTE')) then 'Y'
          else 'N'
       end as is_locked,
       case
          when u.is_locked = 'Y'
           and u.locked_at > systimestamp - numtodsinterval(s.lock_minutes, 'MINUTE')
             then u.locked_at + numtodsinterval(s.lock_minutes, 'MINUTE')
       end as locked_until,
       u.failed_login_count,
       u.is_demo,
       case
          when u.is_demo = 'Y' then 'Y'
          when s.demo_prefix <> 'NONE' and substr(u.user_name, 1, length(s.demo_prefix)) = s.demo_prefix then 'Y'
          else 'N'
       end as is_demo_user,
       case
          when u.password_hash is null then 'NONE'
          when u.password_scheme = 'PBKDF2-SHA512' then 'CURRENT'
          else 'OLD'
       end as hash_format,
       u.password_changed_at
  from ptl_user u
 cross join (
          select to_number(max(case when e.config_key = 'SECURITY_LOCK_MINUTES' then e.config_value end))
                    as lock_minutes,
                 max(case when e.config_key = 'SECURITY_DEMO_USER_PREFIX' then e.config_value end) as demo_prefix
            from ptl_env_config e
           where e.config_key in ('SECURITY_LOCK_MINUTES', 'SECURITY_DEMO_USER_PREFIX')
       ) s;
