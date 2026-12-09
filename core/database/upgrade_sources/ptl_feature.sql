-- ====================================================================================================
-- table : ptl_feature
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_feature_seq;

create table ptl_feature (
   id           number default ptl_feature_seq.nextval not null,
   feature_code varchar2(100 char)                    not null,
   feature_name varchar2(200 char)                    not null,
   is_enabled   varchar2(1 char) default 'N'           not null,
   description  varchar2(1000 char)                    not null,
   created_by   varchar2(255 char)                    not null,
   created_at   timestamp with local time zone        not null,
   updated_by   varchar2(255 char)                    not null,
   updated_at   timestamp with local time zone        not null,
   row_version  number default 1                      not null,
   constraint ptl_pk_feature primary key (id),
   constraint ptl_uk_feature_feature_code unique (feature_code),
   constraint ptl_ck_feature_is_enabled check (is_enabled in ('Y', 'N')),
   constraint ptl_ck_feature_feature_code check (feature_code = upper(feature_code))
);

comment on table ptl_feature is 'Client feature switches. A disabled feature has no user-facing behavior.';
comment on column ptl_feature.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_feature.feature_code is 'Business key of the feature.';
comment on column ptl_feature.feature_name is 'Feature name shown in configuration tools.';
comment on column ptl_feature.is_enabled is 'Y enables the feature; N disables it.';
comment on column ptl_feature.description is 'What the feature controls.';
comment on column ptl_feature.created_by is 'User who created the row.';
comment on column ptl_feature.created_at is 'Time the row was created.';
comment on column ptl_feature.updated_by is 'User who last updated the row.';
comment on column ptl_feature.updated_at is 'Time the row was last updated.';
comment on column ptl_feature.row_version is 'Optimistic locking counter, incremented on every update.';
