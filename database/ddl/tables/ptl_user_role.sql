-- ====================================================================================================
-- table : ptl_user_role
-- index map:
--    ptl_user_role_idx1 : role_id (fk to ptl_role)
--    fk user_id to ptl_user : covered by ptl_uk_user_role_user_role (leading column)
-- ====================================================================================================
create sequence ptl_user_role_seq;

create table ptl_user_role (
   id          number default ptl_user_role_seq.nextval   not null,
   user_id     number                                     not null,
   role_id     number                                     not null,
   created_by  varchar2(255 char)                         not null,
   created_at  timestamp with local time zone             not null,
   updated_by  varchar2(255 char)                         not null,
   updated_at  timestamp with local time zone             not null,
   row_version number default 1                           not null,
   constraint ptl_pk_user_role primary key (id),
   constraint ptl_uk_user_role_user_role unique (user_id, role_id),
   constraint ptl_fk_user_role_user foreign key (user_id)
      references ptl_user (id),
   constraint ptl_fk_user_role_role foreign key (role_id)
      references ptl_role (id)
);

create index ptl_user_role_idx1 on ptl_user_role (role_id);

comment on table ptl_user_role is 'Roles assigned to each user.';
comment on column ptl_user_role.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_user_role.user_id is 'User who holds the role.';
comment on column ptl_user_role.role_id is 'Role held by the user.';
comment on column ptl_user_role.created_by is 'User who created the row.';
comment on column ptl_user_role.created_at is 'Time the row was created.';
comment on column ptl_user_role.updated_by is 'User who last updated the row.';
comment on column ptl_user_role.updated_at is 'Time the row was last updated.';
comment on column ptl_user_role.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger ptl_user_role_biu
   for insert or update on ptl_user_role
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

end ptl_user_role_biu;
/
