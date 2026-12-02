-- ====================================================================================================
-- data : dcm_config_param (phase 02 parameters: login, password rules, configuration cache)
-- Re-runnable: merge on the business key. Ids are never written or compared.
-- Values an administrator can change are only inserted, never overwritten.
-- ====================================================================================================
merge into dcm_config_param t
using (
   select
          'MAX_FAILED_LOGINS' as param_code,
          '5' as param_value,
          'NUMBER' as data_type,
          'Failed logins in a row after which a user is locked.' as description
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
          'LOGIN_LOCK_MINUTES' as param_code,
          '30' as param_value,
          'NUMBER' as data_type,
          'Minutes after which a locked user is unlocked automatically.' as description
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
          'PASSWORD_MIN_LENGTH' as param_code,
          '10' as param_value,
          'NUMBER' as data_type,
          'Shortest allowed password, in characters.' as description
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
          'PASSWORD_REQUIRE_LETTER' as param_code,
          'Y' as param_value,
          'VARCHAR2' as data_type,
          'Y requires at least one letter in a password.' as description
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
          'PASSWORD_REQUIRE_DIGIT' as param_code,
          'Y' as param_value,
          'VARCHAR2' as data_type,
          'Y requires at least one digit in a password.' as description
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
          'PASSWORD_HASH_ROUNDS' as param_code,
          '20000' as param_value,
          'NUMBER' as data_type,
          'Hash iterations for new passwords (about 0.5 s per login check).' as description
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
          'CONFIG_CACHE_SECONDS' as param_code,
          '60' as param_value,
          'NUMBER' as data_type,
          'Seconds a database session keeps configuration values before it reloads them.' as description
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
