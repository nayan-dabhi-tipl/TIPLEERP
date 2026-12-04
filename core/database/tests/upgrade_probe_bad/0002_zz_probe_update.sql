-- 0002_zz_probe_update.sql - TEST ONLY, never shipped: a planted upgrade that changes a client value (Phase 03b T41).
-- module_version: 9.9.10
-- C-06 must reject it; with the test flag --skip-lint it runs and C-07 must report ptl_config_param.
update ptl_config_param set param_value = '8' where param_code = 'RECENT_PAGE_COUNT';
commit;
