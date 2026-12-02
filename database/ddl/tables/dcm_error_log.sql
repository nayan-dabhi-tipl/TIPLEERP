-- ====================================================================================================
-- table : dcm_error_log
-- note  : Exempt from business key and audit columns: append-only log (see exemption list in CLAUDE.md).
-- index map:
--    dcm_error_log_idx1 : logged_at (error log browsing by time)
-- ====================================================================================================
create sequence dcm_error_log_seq;

create table dcm_error_log (
   id              number default dcm_error_log_seq.nextval   not null,
   module_name     varchar2(200 char)                         not null,
   error_message   varchar2(4000 char)                        not null,
   error_backtrace varchar2(4000 char),
   context_info    varchar2(4000 char),
   logged_by       varchar2(255 char)                         not null,
   logged_at       timestamp with local time zone default systimestamp not null,
   constraint dcm_pk_error_log primary key (id)
);

create index dcm_error_log_idx1 on dcm_error_log (logged_at);

comment on table dcm_error_log is 'Unexpected errors logged by dcm_log_pkg with message and backtrace.';
comment on column dcm_error_log.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column dcm_error_log.module_name is 'Package and subprogram that raised the error.';
comment on column dcm_error_log.error_message is 'sqlerrm at the time of the error.';
comment on column dcm_error_log.error_backtrace is 'dbms_utility.format_error_backtrace output.';
comment on column dcm_error_log.context_info is 'Business keys involved, for example the app_code.';
comment on column dcm_error_log.logged_by is 'APEX user or database user that hit the error.';
comment on column dcm_error_log.logged_at is 'Time the error was logged.';
