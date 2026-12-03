-- ====================================================================================================
-- table : ptl_install_version
-- note  : Class C (core control table, README 5.2). Exempt from audit columns: insert-only control table (see the
--         exemption list in CLAUDE.md); a trigger refuses update and delete. The business identifier is the script
--         with its checksum and status: an edited script that was already applied is a different row, so the runner
--         can see it, and a failed run can be recorded and later repeated successfully without changing a row.
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_install_version_seq;

create table ptl_install_version (
   id              number default ptl_install_version_seq.nextval not null,
   module_version  varchar2(30 char)                          not null,
   script_name     varchar2(255 char)                         not null,
   script_checksum varchar2(64 char)                          not null,
   kind            varchar2(10 char)                          not null,
   status          varchar2(10 char)                          not null,
   applied_at      timestamp with local time zone default systimestamp not null,
   applied_by      varchar2(255 char)                         not null,
   duration_ms     number(12)                                 not null,
   notes           varchar2(4000 char),
   constraint ptl_pk_install_version primary key (id),
   constraint ptl_uk_install_version_script unique (script_name, script_checksum, status),
   constraint ptl_ck_install_version_kind check (kind in ('INSTALL', 'UPGRADE', 'SEED')),
   constraint ptl_ck_install_version_status check (status in ('OK', 'FAILED')),
   constraint ptl_ck_install_version_duration check (duration_ms >= 0)
);

comment on table ptl_install_version is
   'One row per applied install or upgrade script of the core: version, checksum, date, user and result. Insert only.';
comment on column ptl_install_version.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_install_version.module_version is 'Core release the script belongs to, for example 1.0.0.';
comment on column ptl_install_version.script_name is
   'Script path relative to core/database; business key together with checksum and status.';
comment on column ptl_install_version.script_checksum is 'SHA-256 of the script file, hexadecimal.';
comment on column ptl_install_version.kind is 'INSTALL (baseline), UPGRADE (numbered script) or SEED (default rows).';
comment on column ptl_install_version.status is 'OK or FAILED.';
comment on column ptl_install_version.applied_at is 'Time the script was applied.';
comment on column ptl_install_version.applied_by is 'Database user that ran the script.';
comment on column ptl_install_version.duration_ms is 'Run time in milliseconds.';
comment on column ptl_install_version.notes is 'Free text, for example the reason of a failure.';
