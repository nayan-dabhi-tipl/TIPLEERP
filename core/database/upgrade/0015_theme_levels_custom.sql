-- module_version: 1.8.0
-- adds-rows: ptl_config_param
-- ====================================================================================================
-- 0015_theme_levels_custom.sql - Phase D: APEX theme styles (D-167), custom user themes (D-168) and the three
-- theme levels portal default > application default > the user's own (D-169).
-- 1. ptl_user_theme_pref: two new columns. apex_style_code (static id of an APEX Universal Theme style) and
--    custom_theme_code (a theme of ptl_user_custom_theme) name the user's choice when it is not a TIPL theme;
--    theme_code keeps the last TIPL theme (not null, foreign key unchanged), used when the other two are empty.
-- 2. ptl_user_custom_theme (class K): up to 10 themes per user made of four colours (header, accent, button,
--    page); the Light and Dark variants are derived from them by ptl_theme_pkg.
-- 3. ptl_app_theme (class K): the default theme and mode of one application and whether its users may choose
--    their own theme there (null = the portal setting THEME_USER_CHOICE_ALLOWED).
-- 4. Parameter THEME_USER_CHOICE_ALLOWED (inserted only when missing).
-- No client row is changed; nothing is dropped (D-087 rule 5.2).
-- ====================================================================================================

-- ---------------------------------------------------------------- 1. ptl_user_theme_pref
alter table ptl_user_theme_pref add (
   apex_style_code   varchar2(100 char),
   custom_theme_code varchar2(30 char)
);

comment on column ptl_user_theme_pref.apex_style_code is
   'Static id of the chosen APEX Universal Theme style (D-167); null when the choice is a TIPL or a custom theme.';
comment on column ptl_user_theme_pref.custom_theme_code is
   'Code of the chosen theme of ptl_user_custom_theme (D-168); null when the choice is a TIPL theme or an APEX style.';

-- ---------------------------------------------------------------- 2. ptl_user_custom_theme (client data)
-- index map:
--    ptl_uk_user_custom_theme (user_name, theme_code)   also serves the foreign key to ptl_user (leading column)
--    ptl_uk_user_custom_theme_name (user_name, theme_name)
create sequence ptl_user_custom_theme_seq;

create table ptl_user_custom_theme (
   id            number default ptl_user_custom_theme_seq.nextval not null,
   user_name     varchar2(255 char)                               not null,
   theme_code    varchar2(30 char)                                not null,
   theme_name    varchar2(60 char)                                not null,
   header_hex    varchar2(7 char)                                 not null,
   accent_hex    varchar2(7 char)                                 not null,
   button_hex    varchar2(7 char)                                 not null,
   page_hex      varchar2(7 char)                                 not null,
   created_by    varchar2(255 char)                               not null,
   created_at    timestamp with local time zone                   not null,
   updated_by    varchar2(255 char)                               not null,
   updated_at    timestamp with local time zone                   not null,
   row_version   number default 1                                 not null,
   constraint ptl_pk_user_custom_theme primary key (id),
   constraint ptl_uk_user_custom_theme unique (user_name, theme_code),
   constraint ptl_uk_user_custom_theme_name unique (user_name, theme_name),
   constraint ptl_fk_user_custom_theme_user foreign key (user_name) references ptl_user (user_name),
   constraint ptl_ck_user_custom_theme_code check (regexp_like(theme_code, '^MY_[0-9]{2}$')),
   constraint ptl_ck_user_custom_theme_hex check (
      regexp_like(header_hex, '^#[0-9a-f]{6}$') and regexp_like(accent_hex, '^#[0-9a-f]{6}$')
      and regexp_like(button_hex, '^#[0-9a-f]{6}$') and regexp_like(page_hex, '^#[0-9a-f]{6}$'))
);

comment on table ptl_user_custom_theme is
   'Themes a user made from four colours (Phase D, D-168); at most THEME_CUSTOM_MAX per user (ptl_theme_pkg).';
comment on column ptl_user_custom_theme.id is 'Surrogate key. Used only for joins.';
comment on column ptl_user_custom_theme.user_name is 'Business key of the portal user who owns the theme.';
comment on column ptl_user_custom_theme.theme_code is 'Code of the theme for its user: MY_01 to MY_10.';
comment on column ptl_user_custom_theme.theme_name is 'Name the user gave the theme, unique per user.';
comment on column ptl_user_custom_theme.header_hex is 'Header colour (#rrggbb, lower case).';
comment on column ptl_user_custom_theme.accent_hex is 'Accent and link colour (#rrggbb, lower case).';
comment on column ptl_user_custom_theme.button_hex is 'Primary button colour (#rrggbb, lower case).';
comment on column ptl_user_custom_theme.page_hex is 'Page colour of the Light variant (#rrggbb, lower case).';
comment on column ptl_user_custom_theme.created_by is 'User who created the row.';
comment on column ptl_user_custom_theme.created_at is 'Time the row was created.';
comment on column ptl_user_custom_theme.updated_by is 'User who last updated the row.';
comment on column ptl_user_custom_theme.updated_at is 'Time the row was last updated.';
comment on column ptl_user_custom_theme.row_version is 'Optimistic locking counter, incremented on every update.';

-- ---------------------------------------------------------------- 3. ptl_app_theme (client configuration)
-- index map:
--    ptl_uk_app_theme (app_id)               also serves the foreign key to ptl_app
--    ptl_app_theme_theme_ix (theme_code)     foreign key to ptl_theme
create sequence ptl_app_theme_seq;

create table ptl_app_theme (
   id                  number default ptl_app_theme_seq.nextval not null,
   app_id              number                                   not null,
   theme_code          varchar2(50 char),
   apex_style_code     varchar2(100 char),
   mode_code           varchar2(10 char),
   user_choice_allowed varchar2(1 char),
   created_by          varchar2(255 char)                       not null,
   created_at          timestamp with local time zone           not null,
   updated_by          varchar2(255 char)                       not null,
   updated_at          timestamp with local time zone           not null,
   row_version         number default 1                         not null,
   constraint ptl_pk_app_theme primary key (id),
   constraint ptl_uk_app_theme unique (app_id),
   constraint ptl_fk_app_theme_app foreign key (app_id) references ptl_app (id),
   constraint ptl_fk_app_theme_theme foreign key (theme_code) references ptl_theme (theme_code),
   constraint ptl_ck_app_theme_one check (theme_code is null or apex_style_code is null),
   constraint ptl_ck_app_theme_mode check (mode_code in ('LIGHT', 'DARK', 'SYSTEM')),
   constraint ptl_ck_app_theme_choice check (user_choice_allowed in ('Y', 'N'))
);

create index ptl_app_theme_theme_ix on ptl_app_theme (theme_code);

comment on table ptl_app_theme is
   'Default theme of one application, set by its App Admin or the Module Admin (Phase D, D-169).';
comment on column ptl_app_theme.id is 'Surrogate key. Used only for joins.';
comment on column ptl_app_theme.app_id is 'Application (ptl_app).';
comment on column ptl_app_theme.theme_code is 'Default TIPL theme of the application; null = the portal default.';
comment on column ptl_app_theme.apex_style_code is
   'Default APEX Universal Theme style (static id) of the application, instead of a TIPL theme.';
comment on column ptl_app_theme.mode_code is 'Default mode LIGHT, DARK or SYSTEM; null = the portal default.';
comment on column ptl_app_theme.user_choice_allowed is
   'Y or N: users may choose their own theme in this application; null = THEME_USER_CHOICE_ALLOWED.';
comment on column ptl_app_theme.created_by is 'User who created the row.';
comment on column ptl_app_theme.created_at is 'Time the row was created.';
comment on column ptl_app_theme.updated_by is 'User who last updated the row.';
comment on column ptl_app_theme.updated_at is 'Time the row was last updated.';
comment on column ptl_app_theme.row_version is 'Optimistic locking counter, incremented on every update.';

-- ---------------------------------------------------------------- audit triggers
-- trigger ptl_user_custom_theme_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
create or replace trigger ptl_user_custom_theme_biu
   for insert or update on ptl_user_custom_theme
   compound trigger

   before each row is
      l_user varchar2(255 char);
   begin
      l_user := ptl_session_pkg.get_audit_user;
      if inserting then
         :new.created_by  := l_user;
         :new.created_at  := systimestamp;
         :new.row_version := 1;
      else
         :new.created_by  := :old.created_by;
         :new.created_at  := :old.created_at;
         :new.row_version := :old.row_version + 1;
      end if;
      :new.updated_by := l_user;
      :new.updated_at := systimestamp;
   end before each row;

end ptl_user_custom_theme_biu;
/

-- trigger ptl_app_theme_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
create or replace trigger ptl_app_theme_biu
   for insert or update on ptl_app_theme
   compound trigger

   before each row is
      l_user varchar2(255 char);
   begin
      l_user := ptl_session_pkg.get_audit_user;
      if inserting then
         :new.created_by  := l_user;
         :new.created_at  := systimestamp;
         :new.row_version := 1;
      else
         :new.created_by  := :old.created_by;
         :new.created_at  := :old.created_at;
         :new.row_version := :old.row_version + 1;
      end if;
      :new.updated_by := l_user;
      :new.updated_at := systimestamp;
   end before each row;

end ptl_app_theme_biu;
/

-- ---------------------------------------------------------------- 4. parameters (only when missing)
merge into ptl_config_param t
using (
   select 'THEME_USER_CHOICE_ALLOWED' as param_code, 'Y' as param_value, 'VARCHAR2' as data_type,
          'Y: users may choose their own theme; an application can override it in App settings (D-169).'
             as description
     from dual
   union all
   select 'THEME_CUSTOM_MAX', '10', 'NUMBER', 'Largest number of custom themes per user (D-168).' from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);
