-- ====================================================================================================
-- table : ptl_menu_position
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_menu_position_seq;

create table ptl_menu_position (
   id            number default ptl_menu_position_seq.nextval not null,
   position_code varchar2(30 char)                          not null,
   position_name varchar2(100 char)                         not null,
   display_seq   number(5)                                  not null,
   created_by    varchar2(255 char)                         not null,
   created_at    timestamp with local time zone             not null,
   updated_by    varchar2(255 char)                         not null,
   updated_at    timestamp with local time zone             not null,
   row_version   number default 1                           not null,
   constraint ptl_pk_menu_position primary key (id),
   constraint ptl_uk_menu_position_position_code unique (position_code)
);

comment on table ptl_menu_position is 'Lookup of menu positions a user can choose: top bar, left or right sidebar.';
comment on column ptl_menu_position.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_menu_position.position_code is 'Business key: TOP, LEFT or RIGHT.';
comment on column ptl_menu_position.position_name is 'Name shown in the customize dialog.';
comment on column ptl_menu_position.display_seq is 'Order in the customize dialog.';
comment on column ptl_menu_position.created_by is 'User who created the row.';
comment on column ptl_menu_position.created_at is 'Time the row was created.';
comment on column ptl_menu_position.updated_by is 'User who last updated the row.';
comment on column ptl_menu_position.updated_at is 'Time the row was last updated.';
comment on column ptl_menu_position.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger ptl_menu_position_biu
   for insert or update on ptl_menu_position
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

end ptl_menu_position_biu;
/
