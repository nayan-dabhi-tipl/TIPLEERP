-- ====================================================================================================
-- reactivate_samples.sql (demo-ready T10, D-135)
-- Takes deactivate_samples.sql back: the sample applications (alias DEMO-...) and the sample users RAHUL, PRIYA and AMIT get is_active = Y again.
-- Run in SQLcl from this folder: @reactivate_samples.sql   Re-runnable. Commits.
-- ====================================================================================================
set feedback on
-- Phase 10A (D-182): refused when ENV_TYPE is PROD
whenever sqlerror exit failure rollback
begin
   ptl_env_pkg.assert_not_prod(p_what => 'reactivate_samples.sql');
end;
/
whenever sqlerror continue none

update ptl_app a
   set a.is_active = 'Y'
 where a.apex_app_alias like 'DEMO-%'
   and a.is_active <> 'Y';
update ptl_user u
   set u.is_active = 'Y'
 where u.user_name in ('RAHUL', 'PRIYA', 'AMIT')
   and u.is_active <> 'Y';
commit;
