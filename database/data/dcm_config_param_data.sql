-- ====================================================================================================
-- data : dcm_config_param
-- Configuration values. Change here, not in code.
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change in the application are only inserted, never overwritten.
-- A matched row is updated only when a column really changed (null-safe decode), so row_version stays.
-- ====================================================================================================
merge into dcm_config_param t
using (
   select
          'RECENT_PAGE_COUNT' as param_code,
          '7' as param_value,
          'NUMBER' as data_type,
          'Number of pages shown under Recent pages on the landing page.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'MOST_USED_APP_COUNT' as param_code,
          '5' as param_value,
          'NUMBER' as data_type,
          'Number of applications shown under Most used applications.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'MOST_USED_DAYS' as param_code,
          '90' as param_value,
          'NUMBER' as data_type,
          'Days of activity counted for Most used applications.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'ACTIVITY_LOG_RETENTION_DAYS' as param_code,
          '365' as param_value,
          'NUMBER' as data_type,
          'Activity older than this many days is purged.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'DEFAULT_MENU_POSITION' as param_code,
          'TOP' as param_value,
          'VARCHAR2' as data_type,
          'Menu position used until a user chooses one.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'DEFAULT_MENU_DISPLAY' as param_code,
          'ICON_LABEL' as param_value,
          'VARCHAR2' as data_type,
          'Menu item style used until a user chooses one.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'COMPANY_NAME' as param_code,
          'DCM Shriram' as param_value,
          'VARCHAR2' as data_type,
          'Company name shown in the header next to the logo.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'COMPANY_SHORT_NAME' as param_code,
          'DCM' as param_value,
          'VARCHAR2' as data_type,
          'Text badge shown in the header when no logo is uploaded.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'APP_ICON_SINGLE_COLOUR' as param_code,
          'N' as param_value,
          'VARCHAR2' as data_type,
          'Y shows every application icon in the Menu and app icons colour.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'LOGO_MAX_SIZE_KB' as param_code,
          '500' as param_value,
          'NUMBER' as data_type,
          'Largest logo file the theme customizer accepts, in kilobytes.' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

merge into dcm_config_param t
using (
   select
          'PORTAL_APP_ALIAS' as param_code,
          'DCM-PORTAL' as param_value,
          'VARCHAR2' as data_type,
          'APEX alias of the Portal application (landing page).' as description
     from dual
) s
   on (t.param_code = s.param_code)
 when matched then
   update
      set t.data_type = s.data_type,
          t.description = s.description
    where decode(t.data_type, s.data_type, 0, 1) = 1
       or decode(t.description, s.description, 0, 1) = 1
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

commit;
