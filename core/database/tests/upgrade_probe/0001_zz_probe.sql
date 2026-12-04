-- 0001_zz_probe.sql - TEST ONLY, never shipped: the dummy upgrade of the upgrade proof (Phase 03b T41).
-- module_version: 9.9.9
-- adds-rows: ptl_config_param
-- Creates a probe table and inserts one missing default parameter. Allowed statements only, declared addition.
create table ptl_zz_upg_probe (
   id   number,
   note varchar2(20 char)
);
comment on table ptl_zz_upg_probe is 'Probe table of the upgrade proof; test only, dropped by the proof.';
merge into ptl_config_param t
using (
   select 'ZZ_PROBE' as param_code,
          '1' as param_value,
          'NUMBER' as data_type,
          'Probe parameter of the upgrade proof; test only.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);
commit;
