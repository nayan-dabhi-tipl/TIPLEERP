-- ====================================================================================================
-- table : ptl_app
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_app_seq;

create table ptl_app (
   id              number default ptl_app_seq.nextval         not null,
   app_code        varchar2(30 char)                          not null,
   app_name        varchar2(200 char)                         not null,
   description     varchar2(1000 char),
   apex_app_alias  varchar2(255 char)                         not null,
   home_page_alias varchar2(255 char) default 'HOME'          not null,
   icon_class      varchar2(100 char)                         not null,
   color_hex       varchar2(7 char)                           not null,
   display_seq     number(5)                                  not null,
   is_active       varchar2(1 char) default 'Y'               not null,
   created_by      varchar2(255 char)                         not null,
   created_at      timestamp with local time zone             not null,
   updated_by      varchar2(255 char)                         not null,
   updated_at      timestamp with local time zone             not null,
   row_version     number default 1                           not null,
   constraint ptl_pk_app primary key (id),
   constraint ptl_uk_app_app_code unique (app_code),
   constraint ptl_uk_app_apex_app_alias unique (apex_app_alias),
   constraint ptl_ck_app_is_active check (is_active in ('Y', 'N')),
   constraint ptl_ck_app_color_hex check (regexp_like(color_hex, '^#[0-9a-fA-F]{6}$'))
);

comment on table ptl_app is
   'Business applications listed on the portal landing page. One row per Oracle APEX application.';
comment on column ptl_app.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_app.app_code is 'Business key of the application, for example FIN.';
comment on column ptl_app.app_name is 'Name shown on the landing page.';
comment on column ptl_app.description is 'One line describing the application.';
comment on column ptl_app.apex_app_alias is
   'APEX application alias for links, upper case DEMO-<app_code>. Same in every environment, unlike the id.';
comment on column ptl_app.home_page_alias is 'APEX page alias opened by Open app. Upper case.';
comment on column ptl_app.icon_class is 'Font APEX icon class of the application tile.';
comment on column ptl_app.color_hex is 'Accent colour of the application tile as #rrggbb.';
comment on column ptl_app.display_seq is 'Order of the application on the landing page.';
comment on column ptl_app.is_active is 'N hides the application from every user.';
comment on column ptl_app.created_by is 'User who created the row.';
comment on column ptl_app.created_at is 'Time the row was created.';
comment on column ptl_app.updated_by is 'User who last updated the row.';
comment on column ptl_app.updated_at is 'Time the row was last updated.';
comment on column ptl_app.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger ptl_app_biu
   for insert or update on ptl_app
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

end ptl_app_biu;
/
