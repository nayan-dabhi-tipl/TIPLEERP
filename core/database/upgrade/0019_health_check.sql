-- module_version: 1.12.0
-- ====================================================================================================
-- 0019_health_check.sql - Phase 6 (D-177): the health check of the applications, schemas and App IDs.
-- 1. ptl_health_run (class L): one row per run of the check (ptl_health_pkg.run_check, on demand from the Admin
--    Console), with its counts (set at the end of the run) as a history of the runs.
-- 2. ptl_health_finding (class T): the findings of the latest run; replaced by the next run.
-- 3. ptl_health_known (class K): findings the Module Admin marked as known, with the reason; shown greyed, not as
--    problems. Mark and unmark write the change log.
-- The audit triggers live in ddl/triggers/ (class code, run after this script). The single entry point for new
-- applications (trigger ptl_app_entry_bi, D-177) is class code too. Nothing of the client is changed (D-087 5.2).
-- ====================================================================================================

-- ---------------------------------------------------------------- 1. ptl_health_run
-- index map:
--    ptl_uk_health_run (run_on)   business key
create sequence ptl_health_run_seq;

create table ptl_health_run (
   id            number default ptl_health_run_seq.nextval not null,
   run_on        timestamp with local time zone             not null,
   run_by        varchar2(255 char)                         not null,
   error_count   number                                     not null,
   warning_count number                                     not null,
   info_count    number                                     not null,
   known_count   number                                     not null,
   duration_ms   number                                     not null,
   created_by    varchar2(255 char)                         not null,
   created_at    timestamp with local time zone             not null,
   updated_by    varchar2(255 char)                         not null,
   updated_at    timestamp with local time zone             not null,
   row_version   number default 1                           not null,
   constraint ptl_pk_health_run primary key (id),
   constraint ptl_uk_health_run unique (run_on)
);

comment on table ptl_health_run is 'One run of the health check with its counts (Phase 6, D-177).';

-- ---------------------------------------------------------------- 2. ptl_health_finding
-- index map:
--    ptl_uk_health_finding (run_id, finding_key)   business key
--    ptl_ix_health_finding_run (run_id)            foreign key
create sequence ptl_health_finding_seq;

create table ptl_health_finding (
   id            number default ptl_health_finding_seq.nextval not null,
   run_id        number                                         not null,
   finding_key   varchar2(300 char)                             not null,
   finding_type  varchar2(30 char)                              not null,
   severity_code varchar2(10 char)                              not null,
   object_name   varchar2(255 char)                             not null,
   explanation   varchar2(1000 char)                            not null,
   action_code   varchar2(20 char)                              not null,
   action_value  varchar2(255 char),
   display_seq   number                                         not null,
   created_by    varchar2(255 char)                             not null,
   created_at    timestamp with local time zone                 not null,
   updated_by    varchar2(255 char)                             not null,
   updated_at    timestamp with local time zone                 not null,
   row_version   number default 1                               not null,
   constraint ptl_pk_health_finding primary key (id),
   constraint ptl_uk_health_finding unique (run_id, finding_key),
   constraint ptl_fk_health_finding_run foreign key (run_id) references ptl_health_run (id),
   constraint ptl_ck_health_finding_sev check (severity_code in ('ERROR', 'WARNING', 'INFO')),
   constraint ptl_ck_health_finding_action check (action_code in ('REGISTER', 'OPEN_APP', 'MARK'))
);

create index ptl_ix_health_finding_run on ptl_health_finding (run_id);

comment on table ptl_health_finding is 'Findings of the latest health check run (Phase 6, D-177).';

-- ---------------------------------------------------------------- 3. ptl_health_known
-- index map:
--    ptl_uk_health_known (finding_key)   business key
create sequence ptl_health_known_seq;

create table ptl_health_known (
   id          number default ptl_health_known_seq.nextval not null,
   finding_key varchar2(300 char)                           not null,
   reason      varchar2(1000 char)                          not null,
   marked_by   varchar2(255 char)                           not null,
   marked_on   timestamp with local time zone               not null,
   created_by  varchar2(255 char)                           not null,
   created_at  timestamp with local time zone               not null,
   updated_by  varchar2(255 char)                           not null,
   updated_at  timestamp with local time zone               not null,
   row_version number default 1                             not null,
   constraint ptl_pk_health_known primary key (id),
   constraint ptl_uk_health_known unique (finding_key)
);

comment on table ptl_health_known is 'Health check findings the Module Admin accepted as known, with the reason (D-177).';
