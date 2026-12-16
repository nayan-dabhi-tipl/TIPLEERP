-- module_version: 1.12.1
-- adds-rows: ptl_env_config
-- ====================================================================================================
-- 0020_tuning_keys.sql - Phase 6 fix 6-1 (D-178): the tuning values of registration, provisioning and the health
-- check become editable keys of ptl_env_config (source DEFAULT) instead of constants in code. They are read through
-- ptl_env_pkg and validated by ptl_env_pkg.set_value (Admin Console, Environment settings).
-- Rows are inserted only when missing; a value that is already there is never changed (D-087 rule 5.2).
-- ====================================================================================================
merge into ptl_env_config t
using (
   select 'HEALTH_STUCK_MINUTES' as config_key, '5' as config_value, 'NUMBER' as value_type,
          'Health check: minutes without a running job after which an application in Provisioning is reported as '
          || 'stopped (1 to 1440).' as description
     from dual
   union all
   select 'SAMPLE_APP_ALIAS_PREFIX', 'DEMO-', 'TEXT',
          'Health check: an unregistered APEX application whose alias starts with this prefix is a sample '
          || 'application and is reported as Info. Capital letters or digits and a closing -.'
     from dual
   union all
   select 'PROVISION_POLL_SECONDS', '5', 'NUMBER',
          'Seconds between two refreshes of the Applications and Application pages while a provisioning run is going '
          || 'on (1 to 300).'
     from dual
   union all
   select 'PROVISION_START_GRACE_SECONDS', '60', 'NUMBER',
          'Seconds after its last step in which a provisioning run still counts as going on although no job is seen '
          || '(the next part is just starting) (10 to 3600).'
     from dual
   union all
   select 'REMOVE_WAIT_SECONDS', '120', 'NUMBER',
          'Longest time in seconds that Remove application waits for its background job (10 to 600).'
     from dual
   union all
   select 'REMOVE_START_GRACE_SECONDS', '5', 'NUMBER',
          'Seconds that Remove application gives its background job to start before a job that is not running counts '
          || 'as ended (1 to 60).'
     from dual
   union all
   select 'REMOVE_CHECK_SECONDS', '1', 'NUMBER',
          'Seconds between two looks of Remove application whether its background job is done (1 to 10).'
     from dual
   union all
   select 'REGISTER_PREVIEW_DELAY_MS', '300', 'NUMBER',
          'Register application: milliseconds without typing before the preview of App ID, schema and alias is '
          || 'refreshed (100 to 5000).'
     from dual
) s
   on (t.config_key = s.config_key)
 when not matched then
   insert (config_key, config_value, value_type, category, source_code, is_editable, description)
   values (s.config_key, s.config_value, s.value_type, 'PROVISIONING', 'DEFAULT', 'Y', s.description);
