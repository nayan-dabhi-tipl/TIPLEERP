-- module_version: 1.10.0
-- adds-rows: ptl_env_config
-- ====================================================================================================
-- 0017_env_config.sql - Phase 7 step 2a (D-176): dynamic environment configuration.
-- 1. ptl_env_config (class K): one row per environment key (database, APEX, provisioning, robot). Values are
--    DETECTED by ptl_env_pkg.detect, set by the Module Admin (ADMIN_SET, never overwritten by detect), copied from the
--    robot's own table (ROBOT, read only) or shipped defaults (DEFAULT). Read only through ptl_env_pkg.
-- 2. Default rows (inserted only when missing): APP_SCHEMA_PREFIX, APP_SCHEMA_QUOTA_MB.
-- 3. Data migration (reviewed block, D-176): APP_ID_RANGE moves from ptl_config_param to ptl_env_config (one source
--    of truth). Its value is copied unchanged (source ADMIN_SET when the change log shows that an administrator
--    changed it, else DEFAULT); the old parameter row is removed only after the copy is proven equal.
-- Nothing else of the client is changed; no table is dropped (D-087 rule 5.2).
-- ====================================================================================================

-- ---------------------------------------------------------------- 1. ptl_env_config (client configuration)
-- index map:
--    ptl_uk_env_config (config_key)   business key
create sequence ptl_env_config_seq;

create table ptl_env_config (
   id           number default ptl_env_config_seq.nextval not null,
   config_key   varchar2(60 char)                         not null,
   config_value varchar2(4000 char),
   value_type   varchar2(10 char)                         not null,
   category     varchar2(20 char)                         not null,
   source_code  varchar2(10 char)                         not null,
   is_editable  varchar2(1 char)                          not null,
   description  varchar2(1000 char),
   detected_on  timestamp with local time zone,
   created_by   varchar2(255 char)                        not null,
   created_at   timestamp with local time zone            not null,
   updated_by   varchar2(255 char)                        not null,
   updated_at   timestamp with local time zone            not null,
   row_version  number default 1                          not null,
   constraint ptl_pk_env_config primary key (id),
   constraint ptl_uk_env_config unique (config_key),
   constraint ptl_ck_env_config_key check (regexp_like(config_key, '^[A-Z][A-Z0-9_]{1,59}$')),
   constraint ptl_ck_env_config_type check (value_type in ('TEXT', 'NUMBER', 'RANGE')),
   constraint ptl_ck_env_config_category check (category in ('ENVIRONMENT', 'APEX', 'PROVISIONING', 'ROBOT')),
   constraint ptl_ck_env_config_source check (source_code in ('DETECTED', 'ADMIN_SET', 'ROBOT', 'DEFAULT')),
   constraint ptl_ck_env_config_editable check (is_editable in ('Y', 'N'))
);

comment on table ptl_env_config is
   'Environment values (Phase 7 step 2a, D-176): detected, admin set, from the robot or defaults; via ptl_env_pkg.';
comment on column ptl_env_config.id is 'Surrogate key. Used only for joins.';
comment on column ptl_env_config.config_key is 'Business key of the value, for example WORKSPACE_NAME.';
comment on column ptl_env_config.config_value is 'The value as text; null when it could not be detected.';
comment on column ptl_env_config.value_type is 'TEXT, NUMBER or RANGE (first-last).';
comment on column ptl_env_config.category is 'ENVIRONMENT, APEX, PROVISIONING or ROBOT.';
comment on column ptl_env_config.source_code is
   'DETECTED (ptl_env_pkg.detect), ADMIN_SET (never overwritten by detect), ROBOT (read only) or DEFAULT.';
comment on column ptl_env_config.is_editable is 'Y when the Module Admin may change the value in the Admin Console.';
comment on column ptl_env_config.description is 'What the value is and where it comes from.';
comment on column ptl_env_config.detected_on is 'Time the value was last detected or copied from the robot.';
comment on column ptl_env_config.created_by is 'User who created the row.';
comment on column ptl_env_config.created_at is 'Time the row was created.';
comment on column ptl_env_config.updated_by is 'User who last updated the row.';
comment on column ptl_env_config.updated_at is 'Time the row was last updated.';
comment on column ptl_env_config.row_version is 'Optimistic locking counter, incremented on every update.';

-- ---------------------------------------------------------------- audit trigger
-- trigger ptl_env_config_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
create or replace trigger ptl_env_config_biu
   for insert or update on ptl_env_config
   compound trigger

   before each row is
      l_user varchar2(255 char);
   begin
      l_user := ptl_session_pkg.get_audit_user;
      if inserting then
         :new.created_by  := l_user;
         :new.created_at  := systimestamp;
         :new.row_version := 1;
      else
         :new.created_by  := :old.created_by;
         :new.created_at  := :old.created_at;
         :new.row_version := :old.row_version + 1;
      end if;
      :new.updated_by := l_user;
      :new.updated_at := systimestamp;
   end before each row;

end ptl_env_config_biu;
/

-- ---------------------------------------------------------------- 2. defaults (only when missing)
merge into ptl_env_config t
using (
   select 'APP_SCHEMA_PREFIX' as config_key, 'ERP_' as config_value, 'TEXT' as value_type,
          'PROVISIONING' as category,
          'Prefix of the schema of every new application. Must be the prefix the robot allows.' as description
     from dual
   union all
   select 'APP_SCHEMA_QUOTA_MB', '1024', 'NUMBER', 'PROVISIONING',
          'Quota in MB of a new application schema; at most the robot''s largest quota.'
     from dual
) s
   on (t.config_key = s.config_key)
 when not matched then
   insert (config_key, config_value, value_type, category, source_code, is_editable, description)
   values (s.config_key, s.config_value, s.value_type, s.category, 'DEFAULT', 'Y', s.description);

-- ---------------------------------------------------------------- 3. data migration of APP_ID_RANGE
-- c06-allow: block data migration of D-176: APP_ID_RANGE moves from ptl_config_param to ptl_env_config (value
-- copied unchanged), the old parameter row is removed after the copy is proven equal
declare
   co_key      constant ptl_env_config.config_key%type := 'APP_ID_RANGE';
   l_value     ptl_config_param.param_value%type;
   l_changed   pls_integer;
   l_copied    pls_integer;
begin
   select max(p.param_value) into l_value from ptl_config_param p where p.param_code = co_key;
   if l_value is not null then
      select count(*)
        into l_changed
        from ptl_change_log c
       where c.table_name = 'ptl_config_param'
         and c.business_key = co_key;
      merge into ptl_env_config t
      using (select co_key as config_key from dual) s
         on (t.config_key = s.config_key)
       when not matched then
         insert (config_key, config_value, value_type, category, source_code, is_editable, description)
         values (co_key, l_value, 'RANGE', 'PROVISIONING', case when l_changed > 0 then 'ADMIN_SET' else 'DEFAULT' end,
                 'Y', 'APEX application ids reserved for new applications at registration, as first-last (D-171).');
      select count(*) into l_copied from ptl_env_config e where e.config_key = co_key and e.config_value = l_value;
      if l_copied = 1 then
         delete from ptl_config_param_rule r
          where r.param_code = co_key;
         delete from ptl_config_param p
          where p.param_code = co_key;
      end if;
   end if;
end;
/
