-- ====================================================================================================
-- table : ptl_menu
-- index map:
--    ptl_menu_idx1 : category_code (fk to ptl_menu_category)
--    fk app_id to ptl_app : covered by ptl_uk_menu_app_menu_code (leading column)
-- ====================================================================================================
create sequence ptl_menu_seq;

create table ptl_menu (
   id              number default ptl_menu_seq.nextval        not null,
   app_id          number                                     not null,
   menu_code       varchar2(60 char)                          not null,
   menu_name       varchar2(200 char)                         not null,
   category_code   varchar2(30 char)                          not null,
   apex_page_alias varchar2(255 char)                         not null,
   icon_class      varchar2(100 char)                         not null,
   display_seq     number(5)                                  not null,
   is_active       varchar2(1 char) default 'Y'               not null,
   created_by      varchar2(255 char)                         not null,
   created_at      timestamp with local time zone             not null,
   updated_by      varchar2(255 char)                         not null,
   updated_at      timestamp with local time zone             not null,
   row_version     number default 1                           not null,
   constraint ptl_pk_menu primary key (id),
   constraint ptl_uk_menu_app_menu_code unique (app_id, menu_code),
   constraint ptl_fk_menu_app foreign key (app_id)
      references ptl_app (id),
   constraint ptl_fk_menu_menu_category foreign key (category_code)
      references ptl_menu_category (category_code),
   constraint ptl_ck_menu_is_active check (is_active in ('Y', 'N'))
);

create index ptl_menu_idx1 on ptl_menu (category_code);

comment on table ptl_menu is
   'Menu entries of each application, grouped by category. Drives the landing page menu panel and app menus.';
comment on column ptl_menu.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_menu.app_id is 'Application the menu belongs to.';
comment on column ptl_menu.menu_code is 'Business key of the menu inside its application.';
comment on column ptl_menu.menu_name is 'Name shown to users.';
comment on column ptl_menu.category_code is 'Menu category, for example REPORT.';
comment on column ptl_menu.apex_page_alias is 'APEX page alias the menu opens. Upper case.';
comment on column ptl_menu.icon_class is 'Font APEX icon class of the menu entry.';
comment on column ptl_menu.display_seq is 'Order of the menu inside its category.';
comment on column ptl_menu.is_active is 'N hides the menu.';
comment on column ptl_menu.created_by is 'User who created the row.';
comment on column ptl_menu.created_at is 'Time the row was created.';
comment on column ptl_menu.updated_by is 'User who last updated the row.';
comment on column ptl_menu.updated_at is 'Time the row was last updated.';
comment on column ptl_menu.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger ptl_menu_biu
   for insert or update on ptl_menu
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

end ptl_menu_biu;
/
