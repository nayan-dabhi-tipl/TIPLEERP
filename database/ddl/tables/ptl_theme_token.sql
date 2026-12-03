-- ====================================================================================================
-- table : ptl_theme_token
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_theme_token_seq;

create table ptl_theme_token (
   id            number default ptl_theme_token_seq.nextval not null,
   token_code    varchar2(50 char)                          not null,
   token_name    varchar2(200 char)                         not null,
   token_group   varchar2(100 char)                         not null,
   css_variable  varchar2(60 char)                          not null,
   token_value   varchar2(7 char)                           not null,
   default_value varchar2(7 char)                           not null,
   display_seq   number(5)                                  not null,
   created_by    varchar2(255 char)                         not null,
   created_at    timestamp with local time zone             not null,
   updated_by    varchar2(255 char)                         not null,
   updated_at    timestamp with local time zone             not null,
   row_version   number default 1                           not null,
   constraint ptl_pk_theme_token primary key (id),
   constraint ptl_uk_theme_token_token_code unique (token_code),
   constraint ptl_uk_theme_token_css_variable unique (css_variable),
   constraint ptl_ck_theme_token_token_value check (regexp_like(token_value, '^#[0-9a-fA-F]{6}$')),
   constraint ptl_ck_theme_token_default_value check (regexp_like(default_value, '^#[0-9a-fA-F]{6}$'))
);

comment on table ptl_theme_token is
   'Colour tokens of the portal theme. Each token maps to one CSS variable used by all applications.';
comment on column ptl_theme_token.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_theme_token.token_code is 'Business key of the token, for example HEADER_BG.';
comment on column ptl_theme_token.token_name is 'Label shown in the theme customizer.';
comment on column ptl_theme_token.token_group is 'Group heading in the theme customizer, for example Buttons.';
comment on column ptl_theme_token.css_variable is 'CSS custom property written for this token, for example --ptl-hd.';
comment on column ptl_theme_token.token_value is 'Current colour as #rrggbb.';
comment on column ptl_theme_token.default_value is 'DCM default colour as #rrggbb, used by Reset.';
comment on column ptl_theme_token.display_seq is 'Order inside its group in the theme customizer.';
comment on column ptl_theme_token.created_by is 'User who created the row.';
comment on column ptl_theme_token.created_at is 'Time the row was created.';
comment on column ptl_theme_token.updated_by is 'User who last updated the row.';
comment on column ptl_theme_token.updated_at is 'Time the row was last updated.';
comment on column ptl_theme_token.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger ptl_theme_token_biu
   for insert or update on ptl_theme_token
   compound trigger

   before each row is
      l_user varchar2(255 char);
   begin
      l_user := coalesce(sys_context('APEX$SESSION', 'APP_USER'), sys_context('USERENV', 'SESSION_USER'));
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

end ptl_theme_token_biu;
/
