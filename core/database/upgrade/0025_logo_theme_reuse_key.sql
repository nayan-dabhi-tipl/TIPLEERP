-- module_version: 1.15.0
-- ====================================================================================================
-- 0025_logo_theme_reuse_key.sql - Phase 5 fix 5-2 (D-181): LOGO_THEME_REUSE_PENALTY_DEG, added by 0024, is not needed:
-- the order of Score and the rule "never the reverse of an earlier pair" give the variety without a tuning value.
-- ====================================================================================================
-- c06-allow: block D-181 fix 5-2: one key of 0024 that nothing reads is removed (c07_expected.txt)
begin
   delete from ptl_env_config e
    where e.config_key = 'LOGO_THEME_REUSE_PENALTY_DEG';
end;
/
