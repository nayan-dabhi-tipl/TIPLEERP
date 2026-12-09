-- module_version: 1.2.0
-- adds-rows: ptl_config_param, ptl_feature, ptl_hook_point, ptl_config_param_rule
-- ====================================================================================================
-- 0009_admin_console.sql - database objects of the Admin Console PTL-ADMIN (module-v1 STEP 5, D-148 to D-152).
-- 1. ptl_change_log (class L): one row per changed column of every change made through the Admin Console API
--    (ptl_admin_pkg -> ptl_change_pkg). Append-only; exempt from business key and audit columns (CLAUDE.md 5).
-- 2. ptl_config_param_rule (class R, core reference): group and validation rule of each configuration parameter
--    (minimum, maximum, allowed values, pattern, default). The Admin Console validates every new value against it.
-- 3. ptl_hook_point (class R) with the four fixed hook points and ptl_hook (class K, the client's registered hooks)
--    (Phase 03c T16, moved here by D-127).
-- 4. Feature switches of Phase 03c T15 (moved here by D-127) inserted only when missing; NOTIFICATIONS off.
-- 5. New parameters CLIENT_PREFIXES (core default NONE: no hook may run), HOOK_MAX_FAILURES, HOOK_SLOW_MS and
--    LOGO_ALLOWED_MIME_TYPES, inserted only when missing.
-- 6. ptl_app.app_group_name (nullable): the category of an application in the Admin Console (5c).
-- Insert-only on client tables: no existing row is updated, nothing is dropped or deleted (D-087 rule 5.2).
-- ====================================================================================================

-- ====================================================================================================
-- table : ptl_change_log (class L)
-- index map:
--    ptl_change_log_idx1 (changed_at)               viewer ordered by time
--    ptl_change_log_idx2 (table_name, business_key) history of one record
-- ====================================================================================================
create sequence ptl_change_log_seq;

create table ptl_change_log (
   id           number default ptl_change_log_seq.nextval not null,
   changed_at   timestamp with local time zone default systimestamp not null,
   changed_by   varchar2(255 char)                       not null,
   source_code  varchar2(30 char)                        not null,
   table_name   varchar2(128 char)                       not null,
   business_key varchar2(400 char)                       not null,
   action_code  varchar2(20 char)                        not null,
   column_name  varchar2(128 char),
   old_value    varchar2(4000 char),
   new_value    varchar2(4000 char),
   constraint ptl_pk_change_log primary key (id),
   constraint ptl_ck_change_log_action_code check (action_code in ('CREATE', 'UPDATE', 'DELETE'))
);

create index ptl_change_log_idx1 on ptl_change_log (changed_at);
create index ptl_change_log_idx2 on ptl_change_log (table_name, business_key);

comment on table ptl_change_log is
   'Who changed what: one row per changed column of every configuration change made through the Admin Console API.';
comment on column ptl_change_log.id is 'Surrogate key. Used only for ordering.';
comment on column ptl_change_log.changed_at is 'Time of the change.';
comment on column ptl_change_log.changed_by is 'Portal user who made the change (ptl_session_pkg).';
comment on column ptl_change_log.source_code is 'Where the change came from, for example ADMIN_CONSOLE.';
comment on column ptl_change_log.table_name is 'Changed table.';
comment on column ptl_change_log.business_key is 'Business key of the changed row, for example the application code.';
comment on column ptl_change_log.action_code is 'CREATE, UPDATE or DELETE.';
comment on column ptl_change_log.column_name is 'Changed column; null for a whole-row action.';
comment on column ptl_change_log.old_value is 'Value before the change (never a password or a file).';
comment on column ptl_change_log.new_value is 'Value after the change (never a password or a file).';

-- ====================================================================================================
-- table : ptl_config_param_rule (class R)
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_config_param_rule_seq;

create table ptl_config_param_rule (
   id             number default ptl_config_param_rule_seq.nextval not null,
   param_code     varchar2(100 char)                    not null,
   param_group    varchar2(100 char)                    not null,
   min_value      number,
   max_value      number,
   allowed_values varchar2(1000 char),
   value_pattern  varchar2(400 char),
   default_value  varchar2(4000 char),
   is_editable    varchar2(1 char) default 'Y'           not null,
   display_seq    number(5)                             not null,
   created_by     varchar2(255 char)                    not null,
   created_at     timestamp with local time zone        not null,
   updated_by     varchar2(255 char)                    not null,
   updated_at     timestamp with local time zone        not null,
   row_version    number default 1                      not null,
   constraint ptl_pk_config_param_rule primary key (id),
   constraint ptl_uk_config_param_rule_param_code unique (param_code),
   constraint ptl_ck_config_param_rule_is_editable check (is_editable in ('Y', 'N'))
);

comment on table ptl_config_param_rule is
   'Core reference: group and validation rule of each configuration parameter, used by the Admin Console.';
comment on column ptl_config_param_rule.id is 'Surrogate key. Used only for joins.';
comment on column ptl_config_param_rule.param_code is 'Business key: the parameter (ptl_config_param.param_code).';
comment on column ptl_config_param_rule.param_group is 'Group shown in the Admin Console.';
comment on column ptl_config_param_rule.min_value is 'Smallest allowed value of a NUMBER parameter.';
comment on column ptl_config_param_rule.max_value is 'Largest allowed value of a NUMBER parameter.';
comment on column ptl_config_param_rule.allowed_values is 'Comma separated list of allowed values; null = any.';
comment on column ptl_config_param_rule.value_pattern is 'Regular expression the value must match; null = any.';
comment on column ptl_config_param_rule.default_value is 'Core default, used by Restore default.';
comment on column ptl_config_param_rule.is_editable is 'N shows the parameter read only (changed by an install tool).';
comment on column ptl_config_param_rule.display_seq is 'Order inside the group.';
comment on column ptl_config_param_rule.created_by is 'User who created the row.';
comment on column ptl_config_param_rule.created_at is 'Time the row was created.';
comment on column ptl_config_param_rule.updated_by is 'User who last updated the row.';
comment on column ptl_config_param_rule.updated_at is 'Time the row was last updated.';
comment on column ptl_config_param_rule.row_version is 'Optimistic locking counter, incremented on every update.';

-- ====================================================================================================
-- table : ptl_hook_point (class R)
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_hook_point_seq;

create table ptl_hook_point (
   id              number default ptl_hook_point_seq.nextval not null,
   hook_point_code varchar2(30 char)                    not null,
   hook_point_name varchar2(200 char)                   not null,
   description     varchar2(1000 char)                  not null,
   display_seq     number(5)                            not null,
   created_by      varchar2(255 char)                   not null,
   created_at      timestamp with local time zone       not null,
   updated_by      varchar2(255 char)                   not null,
   updated_at      timestamp with local time zone       not null,
   row_version     number default 1                     not null,
   constraint ptl_pk_hook_point primary key (id),
   constraint ptl_uk_hook_point_hook_point_code unique (hook_point_code)
);

comment on table ptl_hook_point is 'Core reference: the fixed points of the core flow where a client hook may run.';
comment on column ptl_hook_point.id is 'Surrogate key. Used only for joins.';
comment on column ptl_hook_point.hook_point_code is 'Business key, for example POST_AUTH.';
comment on column ptl_hook_point.hook_point_name is 'Name shown in the Admin Console.';
comment on column ptl_hook_point.description is 'When the core calls the hooks of this point and what they may return.';
comment on column ptl_hook_point.display_seq is 'Order in the Admin Console.';
comment on column ptl_hook_point.created_by is 'User who created the row.';
comment on column ptl_hook_point.created_at is 'Time the row was created.';
comment on column ptl_hook_point.updated_by is 'User who last updated the row.';
comment on column ptl_hook_point.updated_at is 'Time the row was last updated.';
comment on column ptl_hook_point.row_version is 'Optimistic locking counter, incremented on every update.';

-- ====================================================================================================
-- table : ptl_hook (class K)
-- index map:
--    ptl_uk_hook_point_procedure (hook_point_code, procedure_name) also serves the foreign key on hook_point_code
-- ====================================================================================================
create sequence ptl_hook_seq;

create table ptl_hook (
   id              number default ptl_hook_seq.nextval  not null,
   hook_point_code varchar2(30 char)                    not null,
   procedure_name  varchar2(261 char)                   not null,
   run_seq         number(5)                            not null,
   is_enabled      varchar2(1 char) default 'N'          not null,
   on_error_code   varchar2(20 char) default 'CONTINUE'  not null,
   failure_count   number(9) default 0                  not null,
   last_error      varchar2(4000 char),
   last_elapsed_ms number,
   last_run_at     timestamp with local time zone,
   created_by      varchar2(255 char)                   not null,
   created_at      timestamp with local time zone       not null,
   updated_by      varchar2(255 char)                   not null,
   updated_at      timestamp with local time zone       not null,
   row_version     number default 1                     not null,
   constraint ptl_pk_hook primary key (id),
   constraint ptl_uk_hook_point_procedure unique (hook_point_code, procedure_name),
   constraint ptl_fk_hook_hook_point foreign key (hook_point_code)
      references ptl_hook_point (hook_point_code),
   constraint ptl_ck_hook_is_enabled check (is_enabled in ('Y', 'N')),
   constraint ptl_ck_hook_on_error_code check (
      on_error_code = 'CONTINUE' or (on_error_code = 'DENY_ON_ERROR' and hook_point_code = 'POST_AUTH')),
   constraint ptl_ck_hook_procedure_name check (procedure_name = lower(procedure_name))
);

comment on table ptl_hook is 'Client hooks: a client procedure the core calls at a hook point (fixed JSON signature).';
comment on column ptl_hook.id is 'Surrogate key. Used only for joins.';
comment on column ptl_hook.hook_point_code is 'Hook point (ptl_hook_point).';
comment on column ptl_hook.procedure_name is 'package.procedure of the client; its prefix must be in CLIENT_PREFIXES.';
comment on column ptl_hook.run_seq is 'Order of the hooks of one point.';
comment on column ptl_hook.is_enabled is 'Y runs the hook; set to N automatically after HOOK_MAX_FAILURES failures in a row.';
comment on column ptl_hook.on_error_code is 'CONTINUE (fail open) or DENY_ON_ERROR (POST_AUTH only).';
comment on column ptl_hook.failure_count is 'Failures in a row; reset by a successful call.';
comment on column ptl_hook.last_error is 'Message of the last failure.';
comment on column ptl_hook.last_elapsed_ms is 'Duration of the last call in milliseconds.';
comment on column ptl_hook.last_run_at is 'Time of the last call.';
comment on column ptl_hook.created_by is 'User who created the row.';
comment on column ptl_hook.created_at is 'Time the row was created.';
comment on column ptl_hook.updated_by is 'User who last updated the row.';
comment on column ptl_hook.updated_at is 'Time the row was last updated.';
comment on column ptl_hook.row_version is 'Optimistic locking counter, incremented on every update.';

-- ---------------------------------------------------------------- ptl_app: application group (5c)
alter table ptl_app add (app_group_name varchar2(100 char));

comment on column ptl_app.app_group_name is 'Group of the application in the Admin Console, for example Finance.';

-- ---------------------------------------------------------------- audit triggers of the new tables
-- trigger ptl_config_param_rule_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
create or replace trigger ptl_config_param_rule_biu
   for insert or update on ptl_config_param_rule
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

end ptl_config_param_rule_biu;
/

-- trigger ptl_hook_point_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
create or replace trigger ptl_hook_point_biu
   for insert or update on ptl_hook_point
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

end ptl_hook_point_biu;
/

-- trigger ptl_hook_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
create or replace trigger ptl_hook_biu
   for insert or update on ptl_hook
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

end ptl_hook_biu;
/

-- ---------------------------------------------------------------- hook points (core reference, insert only)
merge into ptl_hook_point t
using (
   select 'POST_AUTH' as hook_point_code, 'After sign-in' as hook_point_name,
          'Called after the identity is matched to a portal user. May deny the sign-in with a message.' as description,
          10 as display_seq
     from dual
   union all
   select 'BEFORE_MENU_BUILD', 'Before the menus are built',
          'Called before the menus of the user are shown. May only hide menu codes; it can never add one.', 20
     from dual
   union all
   select 'AFTER_PAGE_VISIT', 'After a page visit',
          'Called after a page visit is recorded. The result is ignored.', 30
     from dual
   union all
   select 'GREETING_DATA', 'Greeting figures',
          'Called when the landing page greeting is built. May return figures; the core escapes them.', 40
     from dual
) s
   on (t.hook_point_code = s.hook_point_code)
 when not matched then
   insert (hook_point_code, hook_point_name, description, display_seq)
   values (s.hook_point_code, s.hook_point_name, s.description, s.display_seq);

-- ---------------------------------------------------------------- feature switches (insert only)
merge into ptl_feature t
using (
   select 'QUICK_ACCESS' as feature_code, 'Quick access' as feature_name, 'Y' as is_enabled,
          'The Quick access card of the landing page (Continue, Recent pages, Most used).' as description
     from dual
   union all
   select 'RECENT_PAGES', 'Recent pages', 'Y', 'The Recent pages list inside Quick access.' from dual
   union all
   select 'MOST_USED', 'Most used applications', 'Y', 'The Most used applications list inside Quick access.' from dual
   union all
   select 'GLOBAL_SEARCH', 'Menu search', 'Y', 'The search box of the landing page and its search service.' from dual
   union all
   select 'NOTIFICATIONS', 'Notifications', 'N', 'The notification bell (not built yet; reserved).' from dual
   union all
   select 'THEME_CUSTOMIZER', 'Theme customizer', 'Y', 'The theme customizer of the Admin Console.' from dual
   union all
   select 'MENU_CUSTOMIZE_DIALOG', 'Menu layout choice', 'Y',
          'Users may choose the position and style of the application menu.' from dual
   union all
   select 'HOOKS_ENABLED', 'Client hooks', 'Y', 'Master switch of the client hooks; off runs no hook.' from dual
) s
   on (t.feature_code = s.feature_code)
 when not matched then
   insert (feature_code, feature_name, is_enabled, description)
   values (s.feature_code, s.feature_name, s.is_enabled, s.description);

-- ---------------------------------------------------------------- new parameters (insert only)
merge into ptl_config_param t
using (
   select 'CLIENT_PREFIXES' as param_code, 'NONE' as param_value, 'VARCHAR2' as data_type,
          'Comma separated object prefixes of the client hook packages, each ending in _. NONE: no hook may run.'
             as description
     from dual
   union all
   select 'HOOK_MAX_FAILURES', '3', 'NUMBER', 'Failures in a row after which a hook is switched off.' from dual
   union all
   select 'HOOK_SLOW_MS', '1000', 'NUMBER', 'A hook call longer than this many milliseconds is logged as slow.' from dual
   union all
   select 'LOGO_ALLOWED_MIME_TYPES', 'image/png,image/svg+xml,image/jpeg,image/webp', 'VARCHAR2',
          'File types allowed for the logo upload.' from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);

-- ---------------------------------------------------------------- parameter rules (core reference, insert only)
merge into ptl_config_param_rule t
using (
   select 'COMPANY_NAME' as param_code, 'Branding' as param_group, cast(null as number) as min_value,
          cast(null as number) as max_value, cast(null as varchar2(1000 char)) as allowed_values,
          '^.{2,40}$' as value_pattern, 'Company' as default_value, 'Y' as is_editable, 10 as display_seq
     from dual
   union all select 'COMPANY_SHORT_NAME', 'Branding', null, null, null, '^[A-Za-z0-9&]{1,5}$', 'ERP', 'Y', 20 from dual
   union all select 'PORTAL_TITLE', 'Branding', null, null, null, '^.{2,60}$', 'ERP Portal', 'Y', 30 from dual
   union all select 'LOGIN_HEADLINE', 'Branding', null, null, null, '^.{2,120}$',
                    'All your applications, one sign-in.', 'Y', 40 from dual
   union all select 'LOGIN_TEXT', 'Branding', null, null, null, '^.{2,400}$', null, 'Y', 50 from dual
   union all select 'LOGO_MAX_SIZE_KB', 'Branding', 10, 2048, null, null, '500', 'Y', 60 from dual
   union all select 'LOGO_ALLOWED_MIME_TYPES', 'Branding', null, null, null,
                    '^image/[a-z+.-]+(,image/[a-z+.-]+)*$', 'image/png,image/svg+xml,image/jpeg,image/webp', 'Y', 70
               from dual
   union all select 'APP_ICON_SINGLE_COLOUR', 'Theme', null, null, 'Y,N', null, 'N', 'Y', 10 from dual
   union all select 'DEFAULT_THEME_CODE', 'Theme', null, null, null, '^[A-Z0-9_]{1,50}$', 'ORIGINAL_WIREFRAME', 'N', 20
               from dual
   union all select 'DEFAULT_THEME_MODE', 'Theme', null, null, 'LIGHT,DARK,SYSTEM', null, 'LIGHT', 'N', 30 from dual
   union all select 'THEME_ALLOWED_CODES', 'Theme', null, null, null, '^(ALL|[A-Z0-9_]+(,[A-Z0-9_]+)*)$', 'ALL', 'N', 40
               from dual
   union all select 'RECENT_PAGE_COUNT', 'Landing page', 1, 20, null, null, '7', 'Y', 10 from dual
   union all select 'MOST_USED_APP_COUNT', 'Landing page', 1, 20, null, null, '5', 'Y', 20 from dual
   union all select 'MOST_USED_DAYS', 'Landing page', 1, 3650, null, null, '90', 'Y', 30 from dual
   union all select 'SEARCH_MAX_RESULTS', 'Landing page', 1, 50, null, null, '9', 'Y', 40 from dual
   union all select 'SEARCH_MIN_CHARS', 'Landing page', 1, 5, null, null, '1', 'Y', 50 from dual
   union all select 'GREETING_AFTERNOON_HOUR', 'Landing page', 0, 23, null, null, '12', 'Y', 60 from dual
   union all select 'GREETING_EVENING_HOUR', 'Landing page', 0, 23, null, null, '17', 'Y', 70 from dual
   union all select 'DEFAULT_MENU_POSITION', 'Application menu', null, null, 'TOP,LEFT,RIGHT', null, 'TOP', 'Y', 10
               from dual
   union all select 'DEFAULT_MENU_DISPLAY', 'Application menu', null, null, 'ICON_LABEL,LABEL,ICON', null,
                    'ICON_LABEL', 'Y', 20 from dual
   union all select 'PASSWORD_MIN_LENGTH', 'Sign-in and passwords', 8, 64, null, null, '10', 'Y', 10 from dual
   union all select 'PASSWORD_REQUIRE_DIGIT', 'Sign-in and passwords', null, null, 'Y,N', null, 'Y', 'Y', 20 from dual
   union all select 'PASSWORD_REQUIRE_LETTER', 'Sign-in and passwords', null, null, 'Y,N', null, 'Y', 'Y', 30 from dual
   union all select 'PASSWORD_HASH_ROUNDS', 'Sign-in and passwords', 10000, 1000000, null, null, '20000', 'Y', 40
               from dual
   union all select 'MAX_FAILED_LOGINS', 'Sign-in and passwords', 3, 20, null, null, '5', 'Y', 50 from dual
   union all select 'LOGIN_LOCK_MINUTES', 'Sign-in and passwords', 1, 1440, null, null, '30', 'Y', 60 from dual
   union all select 'ACTIVITY_LOG_RETENTION_DAYS', 'System', 30, 3650, null, null, '365', 'Y', 10 from dual
   union all select 'CONFIG_CACHE_SECONDS', 'System', 0, 3600, null, null, '60', 'Y', 20 from dual
   union all select 'PORTAL_APP_ALIAS', 'System', null, null, null, '^[A-Z0-9_-]{1,255}$', 'PTL-PORTAL', 'N', 30 from dual
   union all select 'PORTAL_BASE_URL', 'System', null, null, null, '^(NOT_SET|https:[^ ]+)$', 'NOT_SET', 'N', 40
               from dual
   union all select 'CLIENT_PREFIXES', 'Hooks', null, null, null, '^(NONE|[a-z][a-z0-9]{1,9}_(,[a-z][a-z0-9]{1,9}_)*)$',
                    'NONE', 'Y', 10 from dual
   union all select 'HOOK_MAX_FAILURES', 'Hooks', 1, 100, null, null, '3', 'Y', 20 from dual
   union all select 'HOOK_SLOW_MS', 'Hooks', 10, 60000, null, null, '1000', 'Y', 30 from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_group, min_value, max_value, allowed_values, value_pattern, default_value, is_editable,
           display_seq)
   values (s.param_code, s.param_group, s.min_value, s.max_value, s.allowed_values, s.value_pattern, s.default_value,
           s.is_editable, s.display_seq);
