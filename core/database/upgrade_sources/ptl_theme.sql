-- ====================================================================================================
-- table : ptl_theme
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_theme_seq;

create table ptl_theme (
   id                 number default ptl_theme_seq.nextval not null,
   theme_code         varchar2(50 char)                    not null,
   theme_name         varchar2(200 char)                   not null,
   theme_origin_code  varchar2(10 char)                    not null,
   is_active          varchar2(1 char) default 'Y'          not null,
   display_seq        number(5)                             not null,
   created_by         varchar2(255 char)                    not null,
   created_at         timestamp with local time zone        not null,
   updated_by         varchar2(255 char)                    not null,
   updated_at         timestamp with local time zone        not null,
   row_version        number default 1                      not null,
   constraint ptl_pk_theme primary key (id),
   constraint ptl_uk_theme_theme_code unique (theme_code),
   constraint ptl_ck_theme_origin check (theme_origin_code in ('CORE', 'CLIENT')),
   constraint ptl_ck_theme_is_active check (is_active in ('Y', 'N')),
   constraint ptl_ck_theme_code check (theme_code = upper(theme_code))
);

comment on table ptl_theme is
   'Theme catalogue. Core ships generic entries; a client may add client-owned themes.';
comment on column ptl_theme.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_theme.theme_code is 'Business key of the theme.';
comment on column ptl_theme.theme_name is 'Theme name shown to users.';
comment on column ptl_theme.theme_origin_code is 'CORE for generic shipped themes; CLIENT for client-owned themes.';
comment on column ptl_theme.is_active is 'N hides this theme from users.';
comment on column ptl_theme.display_seq is 'Theme order in the user switcher.';
comment on column ptl_theme.created_by is 'User who created the row.';
comment on column ptl_theme.created_at is 'Time the row was created.';
comment on column ptl_theme.updated_by is 'User who last updated the row.';
comment on column ptl_theme.updated_at is 'Time the row was last updated.';
comment on column ptl_theme.row_version is 'Optimistic locking counter, incremented on every update.';
