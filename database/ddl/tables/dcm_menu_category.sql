-- ====================================================================================================
-- table : dcm_menu_category
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence dcm_menu_category_seq;

create table dcm_menu_category (
   id            number default dcm_menu_category_seq.nextval not null,
   category_code varchar2(30 char)                          not null,
   category_name varchar2(100 char)                         not null,
   icon_class    varchar2(100 char)                         not null,
   display_seq   number(5)                                  not null,
   created_by    varchar2(255 char)                         not null,
   created_at    timestamp with local time zone             not null,
   updated_by    varchar2(255 char)                         not null,
   updated_at    timestamp with local time zone             not null,
   row_version   number default 1                           not null,
   constraint dcm_pk_menu_category primary key (id),
   constraint dcm_uk_menu_category_category_code unique (category_code)
);

comment on table dcm_menu_category is 'Lookup of menu categories used to group menus, for example Masters or Reports.';
comment on column dcm_menu_category.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column dcm_menu_category.category_code is 'Business key of the category, for example REPORT.';
comment on column dcm_menu_category.category_name is 'Name shown to users.';
comment on column dcm_menu_category.icon_class is 'Font APEX icon class, for example fa-bar-chart.';
comment on column dcm_menu_category.display_seq is 'Order of the category in menus.';
comment on column dcm_menu_category.created_by is 'User who created the row.';
comment on column dcm_menu_category.created_at is 'Time the row was created.';
comment on column dcm_menu_category.updated_by is 'User who last updated the row.';
comment on column dcm_menu_category.updated_at is 'Time the row was last updated.';
comment on column dcm_menu_category.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger dcm_menu_category_biu
   for insert or update on dcm_menu_category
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

end dcm_menu_category_biu;
/
