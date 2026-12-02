-- ====================================================================================================
-- table : dcm_menu_display
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence dcm_menu_display_seq;

create table dcm_menu_display (
   id           number default dcm_menu_display_seq.nextval not null,
   display_code varchar2(30 char)                          not null,
   display_name varchar2(100 char)                         not null,
   display_seq  number(5)                                  not null,
   created_by   varchar2(255 char)                         not null,
   created_at   timestamp with local time zone             not null,
   updated_by   varchar2(255 char)                         not null,
   updated_at   timestamp with local time zone             not null,
   row_version  number default 1                           not null,
   constraint dcm_pk_menu_display primary key (id),
   constraint dcm_uk_menu_display_display_code unique (display_code)
);

comment on table dcm_menu_display is
   'Lookup of menu item styles a user can choose: icon and label, label only, icon only.';
comment on column dcm_menu_display.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column dcm_menu_display.display_code is 'Business key: ICON_LABEL, LABEL or ICON.';
comment on column dcm_menu_display.display_name is 'Name shown in the customize dialog.';
comment on column dcm_menu_display.display_seq is 'Order in the customize dialog.';
comment on column dcm_menu_display.created_by is 'User who created the row.';
comment on column dcm_menu_display.created_at is 'Time the row was created.';
comment on column dcm_menu_display.updated_by is 'User who last updated the row.';
comment on column dcm_menu_display.updated_at is 'Time the row was last updated.';
comment on column dcm_menu_display.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger dcm_menu_display_biu
   for insert or update on dcm_menu_display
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

end dcm_menu_display_biu;
/
