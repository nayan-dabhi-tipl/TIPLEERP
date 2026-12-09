-- ====================================================================================================
-- table : ptl_user_theme_pref
-- index map:
--    ptl_user_theme_pref_idx1 : theme_code (fk to ptl_theme)
--    user_name fk is covered by ptl_uk_user_theme_pref_user_name
-- ====================================================================================================
create sequence ptl_user_theme_pref_seq;

create table ptl_user_theme_pref (
   id          number default ptl_user_theme_pref_seq.nextval not null,
   user_name   varchar2(255 char)                            not null,
   theme_code  varchar2(50 char)                             not null,
   mode_code   varchar2(10 char)                             not null,
   created_by  varchar2(255 char)                            not null,
   created_at  timestamp with local time zone                not null,
   updated_by  varchar2(255 char)                            not null,
   updated_at  timestamp with local time zone                not null,
   row_version number default 1                              not null,
   constraint ptl_pk_user_theme_pref primary key (id),
   constraint ptl_uk_user_theme_pref_user_name unique (user_name),
   constraint ptl_fk_user_theme_pref_user foreign key (user_name)
      references ptl_user (user_name),
   constraint ptl_fk_user_theme_pref_theme foreign key (theme_code)
      references ptl_theme (theme_code),
   constraint ptl_ck_user_theme_pref_mode check (mode_code in ('LIGHT', 'DARK', 'SYSTEM'))
);

create index ptl_user_theme_pref_idx1 on ptl_user_theme_pref (theme_code);

comment on table ptl_user_theme_pref is
   'One global theme and mode choice per portal user, shared by every application.';
comment on column ptl_user_theme_pref.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_user_theme_pref.user_name is 'Business key of the portal user who owns this preference.';
comment on column ptl_user_theme_pref.theme_code is 'Chosen theme business key.';
comment on column ptl_user_theme_pref.mode_code is 'LIGHT, DARK or SYSTEM.';
comment on column ptl_user_theme_pref.created_by is 'User who created the row.';
comment on column ptl_user_theme_pref.created_at is 'Time the row was created.';
comment on column ptl_user_theme_pref.updated_by is 'User who last updated the row.';
comment on column ptl_user_theme_pref.updated_at is 'Time the row was last updated.';
comment on column ptl_user_theme_pref.row_version is 'Optimistic locking counter, incremented on every update.';
