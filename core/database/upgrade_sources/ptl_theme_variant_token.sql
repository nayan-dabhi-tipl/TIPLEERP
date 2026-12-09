-- ====================================================================================================
-- table : ptl_theme_variant_token
-- index map:
--    ptl_theme_variant_token_idx1 : token_code (fk to ptl_theme_token)
--    the variant fk is covered by the leading columns of the unique key
-- ====================================================================================================
create sequence ptl_theme_variant_token_seq;

create table ptl_theme_variant_token (
   id          number default ptl_theme_variant_token_seq.nextval not null,
   theme_code  varchar2(50 char)                                 not null,
   mode_code   varchar2(10 char)                                 not null,
   token_code  varchar2(50 char)                                 not null,
   token_value varchar2(7 char)                                  not null,
   created_by  varchar2(255 char)                                not null,
   created_at  timestamp with local time zone                    not null,
   updated_by  varchar2(255 char)                                not null,
   updated_at  timestamp with local time zone                    not null,
   row_version number default 1                                  not null,
   constraint ptl_pk_theme_variant_token primary key (id),
   constraint ptl_uk_theme_variant_token unique (theme_code, mode_code, token_code),
   constraint ptl_fk_theme_variant_token_variant foreign key (theme_code, mode_code)
      references ptl_theme_variant (theme_code, mode_code),
   constraint ptl_fk_theme_variant_token_token foreign key (token_code)
      references ptl_theme_token (token_code),
   constraint ptl_ck_theme_variant_token_value check (regexp_like(token_value, '^#[0-9a-fA-F]{6}$'))
);

create index ptl_theme_variant_token_idx1 on ptl_theme_variant_token (token_code);

comment on table ptl_theme_variant_token is 'One color token value in a theme variant.';
comment on column ptl_theme_variant_token.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_theme_variant_token.theme_code is 'Theme business key.';
comment on column ptl_theme_variant_token.mode_code is 'LIGHT or DARK.';
comment on column ptl_theme_variant_token.token_code is 'Business key of the token in ptl_theme_token.';
comment on column ptl_theme_variant_token.token_value is 'Variant colour as #rrggbb.';
comment on column ptl_theme_variant_token.created_by is 'User who created the row.';
comment on column ptl_theme_variant_token.created_at is 'Time the row was created.';
comment on column ptl_theme_variant_token.updated_by is 'User who last updated the row.';
comment on column ptl_theme_variant_token.updated_at is 'Time the row was last updated.';
comment on column ptl_theme_variant_token.row_version is 'Optimistic locking counter, incremented on every update.';
