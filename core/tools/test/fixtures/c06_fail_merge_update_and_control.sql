-- expect-rule: update-client-column 5
-- expect-rule: undeclared-row-addition 5
-- expect-rule: update-control-table 8
-- module_version: 9.9.9
merge into ptl_config_param t using (select 'A' as param_code from dual) s on (t.param_code = s.param_code)
 when matched then update set t.param_value = 'x'
 when not matched then insert (param_code) values (s.param_code);
update ptl_install_version set notes = 'edit';
