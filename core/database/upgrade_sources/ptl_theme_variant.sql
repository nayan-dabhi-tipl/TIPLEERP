-- ====================================================================================================
-- table : ptl_theme_variant
-- index map:
--    ptl_theme_variant_idx1 : theme_code (fk to ptl_theme)
-- ====================================================================================================
create sequence ptl_theme_variant_seq;

create table ptl_theme_variant (
   id               number default ptl_theme_variant_seq.nextval not null,
   theme_code       varchar2(50 char)                            not null,
   mode_code        varchar2(10 char)                            not null,
   logo_plate_code  varchar2(10 char) default 'NONE'              not null,
   created_by       varchar2(255 char)                           not null,
   created_at       timestamp with local time zone               not null,
   updated_by       varchar2(255 char)                           not null,
   updated_at       timestamp with local time zone               not null,
   row_version      number default 1                             not null,
   constraint ptl_pk_theme_variant primary key (id),
   constraint ptl_uk_theme_variant_theme_mode unique (theme_code, mode_code),
   constraint ptl_fk_theme_variant_theme foreign key (theme_code)
      references ptl_theme (theme_code),
   constraint ptl_ck_theme_variant_mode check (mode_code in ('LIGHT', 'DARK')),
   constraint ptl_ck_theme_variant_logo check (logo_plate_code in ('NONE', 'WHITE'))
);

create index ptl_theme_variant_idx1 on ptl_theme_variant (theme_code);

comment on table ptl_theme_variant is
   'Light or dark variant of a theme and its dark-mode logo plate choice.';
comment on column ptl_theme_variant.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_theme_variant.theme_code is 'Theme business key.';
comment on column ptl_theme_variant.mode_code is 'LIGHT or DARK.';
comment on column ptl_theme_variant.logo_plate_code is 'NONE or WHITE for the logo plate.';
comment on column ptl_theme_variant.created_by is 'User who created the row.';
comment on column ptl_theme_variant.created_at is 'Time the row was created.';
comment on column ptl_theme_variant.updated_by is 'User who last updated the row.';
comment on column ptl_theme_variant.updated_at is 'Time the row was last updated.';
comment on column ptl_theme_variant.row_version is 'Optimistic locking counter, incremented on every update.';
