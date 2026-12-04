-- expect-rule: undeclared-row-addition 5
-- expect-rule: undeclared-row-addition 6
-- module_version: 9.9.9
-- (no "-- adds-rows:" line: rows are added to client tables without a declaration)
insert into ptl_config_param (param_code, param_value, data_type, description) values ('ZZ', '1', 'NUMBER', 'd');
merge into ptl_role t using (select 'ZZ_ROLE' as role_code from dual) s on (t.role_code = s.role_code)
 when not matched then insert (role_code, role_name, description) values (s.role_code, s.role_code, 'd');
