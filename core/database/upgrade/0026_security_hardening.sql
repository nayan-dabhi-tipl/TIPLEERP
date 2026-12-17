-- module_version: 1.16.0
-- adds-rows: ptl_env_config
-- ====================================================================================================
-- 0026_security_hardening.sql - Phase 10A (D-182): security hardening before PROD.
-- 1. ptl_user.is_demo: the user is a demo user (no sign-in when ENV_TYPE is PROD).
-- 2. ptl_user_password_history: hashes of earlier passwords, so a user can not go back to them.
-- 3. ptl_signin_log: one row per sign-in attempt, purged by ptl_auth_pkg during a sign-in.
-- 4. The keys of the group Security in ptl_env_config (source DEFAULT), inserted only when missing.
-- 5. The six sign-in parameters of ptl_config_param move to these keys: a value an administrator changed is carried
--    over (source ADMIN_SET), then the old rows are removed (reviewed block, c07_expected.txt).
-- No password hash is touched: an old hash is replaced at the next successful sign-in of its user.
-- ====================================================================================================

-- ---------------------------------------------------------------- 1. demo flag
alter table ptl_user add (
   is_demo varchar2(1 char) default 'N' not null
      constraint ptl_ck_user_is_demo check (is_demo in ('Y', 'N'))
);

comment on column ptl_user.is_demo is
   'Y = demo user: no sign-in when ENV_TYPE is PROD. Names with SECURITY_DEMO_USER_PREFIX count as demo users too.';

-- ---------------------------------------------------------------- 2. ptl_user_password_history (append-only)
-- index map:
--    ptl_ix_user_password_history_user (user_id, replaced_at)   foreign key, newest first per user
create sequence ptl_user_password_history_seq;

create table ptl_user_password_history (
   id              number default ptl_user_password_history_seq.nextval not null,
   user_id         number                                                not null,
   password_hash   varchar2(256 char)                                    not null,
   password_salt   varchar2(64 char)                                     not null,
   password_scheme varchar2(30 char)                                     not null,
   password_rounds number                                                not null,
   replaced_at     timestamp with local time zone default systimestamp   not null,
   constraint ptl_pk_user_password_history primary key (id),
   constraint ptl_fk_user_password_history_user foreign key (user_id) references ptl_user (id) on delete cascade
);

create index ptl_ix_user_password_history_user on ptl_user_password_history (user_id, replaced_at);

comment on table ptl_user_password_history is
   'Hashes of earlier passwords of a user (Phase 10A, D-182); only as many as SECURITY_PASSWORD_HISTORY needs.';
comment on column ptl_user_password_history.id is 'Surrogate key. Used only for joins and ordering.';
comment on column ptl_user_password_history.user_id is 'The user (ptl_user.id).';
comment on column ptl_user_password_history.password_hash is 'Hash of the earlier password, hex. Never the password.';
comment on column ptl_user_password_history.password_salt is 'Salt of this hash, hex.';
comment on column ptl_user_password_history.password_scheme is 'Hash scheme, as ptl_user.password_scheme.';
comment on column ptl_user_password_history.password_rounds is 'Iterations of this hash.';
comment on column ptl_user_password_history.replaced_at is 'Time the password was replaced.';

-- ---------------------------------------------------------------- 3. ptl_signin_log (append-only)
-- index map:
--    ptl_signin_log_idx1 (attempted_at)          purge and date filter
--    ptl_signin_log_idx2 (user_name_typed)       user filter
create sequence ptl_signin_log_seq;

create table ptl_signin_log (
   id              number default ptl_signin_log_seq.nextval           not null,
   attempted_at    timestamp with local time zone default systimestamp not null,
   user_name_typed varchar2(255 char),
   result_code     varchar2(20 char)                                   not null,
   client_ip       varchar2(64 char),
   forwarded_for   varchar2(500 char),
   user_agent      varchar2(500 char),
   app_alias       varchar2(255 char),
   constraint ptl_pk_signin_log primary key (id),
   constraint ptl_ck_signin_log_result check (
      result_code in ('OK', 'EXPIRED', 'WRONG_PASSWORD', 'LOCKED', 'UNKNOWN_USER', 'DEMO_BLOCKED', 'INACTIVE',
                      'NO_PASSWORD', 'RULE_DENIED')
   )
);

create index ptl_signin_log_idx1 on ptl_signin_log (attempted_at);
create index ptl_signin_log_idx2 on ptl_signin_log (user_name_typed);

comment on table ptl_signin_log is
   'One row per sign-in attempt (Phase 10A, D-182); rows older than SECURITY_SIGNIN_LOG_DAYS are purged at sign-in.';
comment on column ptl_signin_log.id is 'Surrogate key. Used only for ordering.';
comment on column ptl_signin_log.attempted_at is 'Time of the attempt.';
comment on column ptl_signin_log.user_name_typed is 'User name as typed, whether the user exists or not.';
comment on column ptl_signin_log.result_code is
   'Result; EXPIRED = right password that must be changed, RULE_DENIED = refused by a POST_AUTH hook.';
comment on column ptl_signin_log.client_ip is
   'First address of X-Forwarded-For, else REMOTE_ADDR. A client can forge it.';
comment on column ptl_signin_log.forwarded_for is
   'The whole X-Forwarded-For header; the last address is from the nearest proxy.';
comment on column ptl_signin_log.user_agent is 'Browser as it names itself.';
comment on column ptl_signin_log.app_alias is 'Alias of the application whose sign-in page was used.';

-- ---------------------------------------------------------------- 4. keys (only when missing)
merge into ptl_env_config t
using (
   select 'ENV_TYPE' as config_key, 'DEV' as config_value, 'TEXT' as value_type,
          'DEV, TEST or PROD. DEV and TEST show a badge in every header. In PROD demo users can not sign in and the '
          || 'demo scripts refuse to run.' as description
     from dual
   union all
   select 'SECURITY_HASH_ITERATIONS', '50000', 'NUMBER',
          'Iterations of the password hash PBKDF2-HMAC-SHA512 (10000 to 1000000). 50000 takes about half a second '
          || 'per sign-in. Existing hashes follow at the next sign-in.'
     from dual
   union all
   select 'SECURITY_MAX_FAILED_LOGINS', '5', 'NUMBER', 'Wrong passwords in a row that lock a user (3 to 20).' from dual
   union all
   select 'SECURITY_LOCK_MINUTES', '15', 'NUMBER',
          'Minutes until a lock after wrong passwords ends by itself (1 to 1440). The Module Admin can unlock earlier.'
     from dual
   union all
   select 'SECURITY_PASSWORD_MIN_LENGTH', '10', 'NUMBER', 'Least number of characters of a password (8 to 64).'
     from dual
   union all
   select 'SECURITY_PASSWORD_CLASSES', 'LETTER,DIGIT', 'TEXT',
          'Characters a password must contain, separated by commas: LETTER, UPPER, LOWER, DIGIT, SPECIAL; or NONE.'
     from dual
   union all
   select 'SECURITY_PASSWORD_HISTORY', '3', 'NUMBER',
          'A new password must not be one of this many last passwords, the current one included (0 to 24; 0 = no '
          || 'check).'
     from dual
   union all
   select 'SECURITY_PASSWORD_EXPIRY_DAYS', '0', 'NUMBER',
          'Days after which a user must change the password (0 to 1095; 0 = never).'
     from dual
   union all
   select 'SECURITY_SIGNIN_LOG_DAYS', '90', 'NUMBER', 'Days a row of the sign-in log is kept (1 to 3650).' from dual
   union all
   select 'SECURITY_SIGNIN_PURGE_ROWS', '500', 'NUMBER',
          'Most rows of the sign-in log that one sign-in purges, so that it stays fast (10 to 10000).'
     from dual
   union all
   select 'SECURITY_DEMO_USER_PREFIX', 'DEMO_', 'TEXT',
          'Users whose name starts with this are demo users, besides those with the switch Demo user; NONE = only '
          || 'the switch.'
     from dual
) s
   on (t.config_key = s.config_key)
 when not matched then
   insert (config_key, config_value, value_type, category, source_code, is_editable, description)
   values (s.config_key, s.config_value, s.value_type, 'PROVISIONING', 'DEFAULT', 'Y', s.description);

-- ---------------------------------------------------------------- 5. the old sign-in parameters
-- c06-allow: block D-182 (Phase 10A): the six sign-in parameters of ptl_config_param are replaced by the Security keys;
-- a value that differs from the shipped default is carried over first; exactly these six rows (c07_expected.txt)
declare
   procedure carry_over(p_param in varchar2, p_key in varchar2) is
   begin
      update ptl_env_config e
         set (e.config_value, e.source_code) =
                (select p.param_value, 'ADMIN_SET' from ptl_config_param p where p.param_code = p_param)
       where e.config_key = p_key
         and e.source_code = 'DEFAULT'
         and exists (select null
                       from ptl_config_param p
                       join ptl_config_param_rule r
                         on r.param_code = p.param_code
                      where p.param_code = p_param
                        and p.param_value <> r.default_value);
   end carry_over;
begin
   carry_over('MAX_FAILED_LOGINS', 'SECURITY_MAX_FAILED_LOGINS');
   carry_over('LOGIN_LOCK_MINUTES', 'SECURITY_LOCK_MINUTES');
   carry_over('PASSWORD_MIN_LENGTH', 'SECURITY_PASSWORD_MIN_LENGTH');
   update ptl_env_config e
      set (e.config_value, e.source_code) =
             (select case
                        when max(case when p.param_code = 'PASSWORD_REQUIRE_LETTER' then p.param_value end) = 'Y'
                           then 'LETTER'
                        when max(case when p.param_code = 'PASSWORD_REQUIRE_DIGIT' then p.param_value end) = 'Y'
                           then 'DIGIT'
                        else 'NONE'
                     end,
                     'ADMIN_SET'
                from ptl_config_param p
               where p.param_code in ('PASSWORD_REQUIRE_LETTER', 'PASSWORD_REQUIRE_DIGIT'))
    where e.config_key = 'SECURITY_PASSWORD_CLASSES'
      and e.source_code = 'DEFAULT'
      and exists (select null
                    from ptl_config_param p
                   where p.param_code in ('PASSWORD_REQUIRE_LETTER', 'PASSWORD_REQUIRE_DIGIT')
                     and p.param_value = 'N');
   delete from ptl_config_param_rule r
    where r.param_code in ('MAX_FAILED_LOGINS', 'LOGIN_LOCK_MINUTES', 'PASSWORD_MIN_LENGTH', 'PASSWORD_REQUIRE_LETTER',
                           'PASSWORD_REQUIRE_DIGIT', 'PASSWORD_HASH_ROUNDS');
   delete from ptl_config_param p
    where p.param_code in ('MAX_FAILED_LOGINS', 'LOGIN_LOCK_MINUTES', 'PASSWORD_MIN_LENGTH', 'PASSWORD_REQUIRE_LETTER',
                           'PASSWORD_REQUIRE_DIGIT', 'PASSWORD_HASH_ROUNDS');
end;
/
