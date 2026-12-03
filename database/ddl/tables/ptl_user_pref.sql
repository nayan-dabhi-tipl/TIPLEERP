-- ====================================================================================================
-- table : ptl_user_pref
-- index map:
--    ptl_user_pref_idx1 : app_id (fk to ptl_app)
--    ptl_user_pref_idx2 : position_code (fk to ptl_menu_position)
--    ptl_user_pref_idx3 : display_code (fk to ptl_menu_display)
--    fk user_id to ptl_user : covered by ptl_uk_user_pref_user_app (leading column)
-- ====================================================================================================
create sequence ptl_user_pref_seq;

create table ptl_user_pref (
   id            number default ptl_user_pref_seq.nextval   not null,
   user_id       number                                     not null,
   app_id        number,
   position_code varchar2(30 char)                          not null,
   display_code  varchar2(30 char)                          not null,
   created_by    varchar2(255 char)                         not null,
   created_at    timestamp with local time zone             not null,
   updated_by    varchar2(255 char)                         not null,
   updated_at    timestamp with local time zone             not null,
   row_version   number default 1                           not null,
   constraint ptl_pk_user_pref primary key (id),
   constraint ptl_uk_user_pref_user_app unique (user_id, app_id),
   constraint ptl_fk_user_pref_user foreign key (user_id)
      references ptl_user (id),
   constraint ptl_fk_user_pref_app foreign key (app_id)
      references ptl_app (id),
   constraint ptl_fk_user_pref_menu_position foreign key (position_code)
      references ptl_menu_position (position_code),
   constraint ptl_fk_user_pref_menu_display foreign key (display_code)
      references ptl_menu_display (display_code)
);

create index ptl_user_pref_idx1 on ptl_user_pref (app_id);
create index ptl_user_pref_idx2 on ptl_user_pref (position_code);
create index ptl_user_pref_idx3 on ptl_user_pref (display_code);

comment on table ptl_user_pref is
   'Menu layout chosen by a user. A row with null app_id applies to all applications of the user.';
comment on column ptl_user_pref.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_user_pref.user_id is 'User who owns the preference.';
comment on column ptl_user_pref.app_id is 'Application the preference is for. Null means all applications.';
comment on column ptl_user_pref.position_code is 'Chosen menu position: TOP, LEFT or RIGHT.';
comment on column ptl_user_pref.display_code is 'Chosen menu style: ICON_LABEL, LABEL or ICON.';
comment on column ptl_user_pref.created_by is 'User who created the row.';
comment on column ptl_user_pref.created_at is 'Time the row was created.';
comment on column ptl_user_pref.updated_by is 'User who last updated the row.';
comment on column ptl_user_pref.updated_at is 'Time the row was last updated.';
comment on column ptl_user_pref.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger ptl_user_pref_biu
   for insert or update on ptl_user_pref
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

end ptl_user_pref_biu;
/
