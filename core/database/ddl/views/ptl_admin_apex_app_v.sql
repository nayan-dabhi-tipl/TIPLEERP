-- ====================================================================================================
-- view : ptl_admin_apex_app_v
-- APEX applications of the workspace that a business application may link to (not the core PTL- ones).
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_apex_app_v as
select x.application_id,
       upper(x.alias) as apex_app_alias,
       x.application_name,
       (select a.app_code from ptl_app a where a.apex_app_alias = upper(x.alias)) as app_code
  from apex_applications x
 where x.alias is not null
   and upper(x.alias) not like 'PTL-%';
