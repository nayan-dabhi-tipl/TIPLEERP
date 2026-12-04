-- expect-rule: update-client-column 3
-- module_version: 9.9.9
update ptl_config_param set param_value = 'changed' where param_code = 'RECENT_PAGE_COUNT';
