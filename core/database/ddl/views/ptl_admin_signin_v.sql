-- ====================================================================================================
-- view : ptl_admin_signin_v
-- The sign-in log with labels for the Admin Console (Phase 10A, D-182). Read only; written by ptl_auth_pkg.
-- Fix round 1 (TP1-07, TP1-10): THROTTLED = refused by APEX's own login throttle; labels without commas (APEX lists).
-- badge_code reuses the status badge classes of the console (ptl-badge--<code>).
-- ====================================================================================================
create or replace view ptl_admin_signin_v as
select l.id as signin_id,
       l.attempted_at,
       l.user_name_typed,
       l.result_code,
       case l.result_code
          when 'OK'             then 'OK'
          when 'EXPIRED'        then 'Password expired'
          when 'WRONG_PASSWORD' then 'Wrong password'
          when 'LOCKED'         then 'Locked'
          when 'UNKNOWN_USER'   then 'Unknown user'
          when 'DEMO_BLOCKED'   then 'Blocked demo user'
          when 'INACTIVE'       then 'Inactive user'
          when 'NO_PASSWORD'    then 'No password set'
          when 'RULE_DENIED'    then 'Refused by a company rule'
          when 'THROTTLED'      then 'Too many attempts'
       end as result_label,
       case
          when l.result_code = 'OK' then 'LIVE'
          when l.result_code = 'EXPIRED' then 'INFO'
          when l.result_code = 'WRONG_PASSWORD' then 'WARNING'
          else 'ERROR'
       end as badge_code,
       l.client_ip,
       l.forwarded_for,
       l.user_agent,
       l.app_alias
  from ptl_signin_log l;
