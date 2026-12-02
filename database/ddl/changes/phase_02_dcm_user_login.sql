-- ====================================================================================================
-- change : phase_02_dcm_user_login
-- table  : dcm_user (closed in phase 01; changed here as D-035 requires, not by editing its bundle)
-- Adds the columns for the custom login against dcm_user (D-020, D-030 to D-034).
-- Run once, after the table exists and before dcm_auth_pkg is compiled. Not re-runnable (add column).
-- The audit trigger and row_version of dcm_user are unchanged.
-- Index map: no foreign key is added, so no new index.
-- ====================================================================================================
alter table dcm_user add (
   password_hash        varchar2(256 char),
   password_salt        varchar2(64 char),
   password_scheme      varchar2(30 char),
   password_rounds      number(9),
   password_changed_at  timestamp with local time zone,
   failed_login_count   number(3) default 0                  not null,
   is_locked            varchar2(1 char) default 'N'         not null,
   locked_at            timestamp with local time zone,
   must_change_password varchar2(1 char) default 'N'         not null
);

alter table dcm_user add constraint dcm_ck_user_is_locked check (is_locked in ('Y', 'N'));
alter table dcm_user add constraint dcm_ck_user_must_change_password check (must_change_password in ('Y', 'N'));
alter table dcm_user add constraint dcm_ck_user_failed_login_count check (failed_login_count >= 0);
alter table dcm_user add constraint dcm_ck_user_password_set check (
   (    password_hash is null
    and password_salt is null
    and password_scheme is null
    and password_rounds is null
    and password_changed_at is null)
   or
   (    password_hash is not null
    and password_salt is not null
    and password_scheme is not null
    and password_rounds is not null
    and password_changed_at is not null)
);

comment on column dcm_user.password_hash is
   'Hex of the derived key. Never the password. Null means no password is set and the user cannot log in.';
comment on column dcm_user.password_salt is 'Hex of the per-user random salt.';
comment on column dcm_user.password_scheme is
   'Name of the algorithm that made the hash, so users can be moved to a stronger one later.';
comment on column dcm_user.password_rounds is 'Number of iterations used for this hash.';
comment on column dcm_user.password_changed_at is 'Time the password was last set.';
comment on column dcm_user.failed_login_count is 'Failed login attempts since the last successful login.';
comment on column dcm_user.is_locked is
   'Y after MAX_FAILED_LOGINS failures. Cleared by an administrator or after LOGIN_LOCK_MINUTES.';
comment on column dcm_user.locked_at is 'Time the lock was set; used for the automatic unlock.';
comment on column dcm_user.must_change_password is
   'Y after an administrator or script set the password; the user must change it first.';
