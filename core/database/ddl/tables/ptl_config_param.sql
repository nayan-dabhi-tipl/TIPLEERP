-- ====================================================================================================
-- table : ptl_config_param
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_config_param_seq;

create table ptl_config_param (
   id          number default ptl_config_param_seq.nextval not null,
   param_code  varchar2(100 char)                         not null,
   param_value varchar2(4000 char)                        not null,
   data_type   varchar2(10 char)                          not null,
   description varchar2(4000 char)                        not null,
   created_by  varchar2(255 char)                         not null,
   created_at  timestamp with local time zone             not null,
   updated_by  varchar2(255 char)                         not null,
   updated_at  timestamp with local time zone             not null,
   row_version number default 1                           not null,
   constraint ptl_pk_config_param primary key (id),
   constraint ptl_uk_config_param_param_code unique (param_code),
   constraint ptl_ck_config_param_data_type check (data_type in ('NUMBER', 'VARCHAR2', 'DATE'))
);

comment on table ptl_config_param is
   'Business and environment parameters read through ptl_config_pkg. Changing a value is a data update.';
comment on column ptl_config_param.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_config_param.param_code is 'Business key of the parameter, for example RECENT_PAGE_COUNT.';
comment on column ptl_config_param.param_value is 'Parameter value stored as text.';
comment on column ptl_config_param.data_type is 'NUMBER, VARCHAR2 or DATE. Decides which getter reads it.';
comment on column ptl_config_param.description is 'What the parameter controls.';
comment on column ptl_config_param.created_by is 'User who created the row.';
comment on column ptl_config_param.created_at is 'Time the row was created.';
comment on column ptl_config_param.updated_by is 'User who last updated the row.';
comment on column ptl_config_param.updated_at is 'Time the row was last updated.';
comment on column ptl_config_param.row_version is 'Optimistic locking counter, incremented on every update.';
