-- ====================================================================================================
-- deactivate_samples.sql (demo-ready T10, D-135)
-- Hides the demo dataset for a client demo: every sample application (alias DEMO-...) and the sample users RAHUL, PRIYA and AMIT get is_active = N, so only the client's loaded applications and users show. DCM_ADMIN stays active: it is the emergency local administrator (CLAUDE.md section 8). Nothing is deleted; reactivate_samples.sql takes it back.
-- Run in SQLcl from this folder: @deactivate_samples.sql   Re-runnable. Commits.
-- ====================================================================================================
set feedback on
update ptl_app a
   set a.is_active = 'N'
 where a.apex_app_alias like 'DEMO-%'
   and a.is_active <> 'N';
update ptl_user u
   set u.is_active = 'N'
 where u.user_name in ('RAHUL', 'PRIYA', 'AMIT')
   and u.is_active <> 'N';
commit;
