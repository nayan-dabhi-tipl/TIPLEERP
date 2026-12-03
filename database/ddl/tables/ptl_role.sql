-- ====================================================================================================
-- table : ptl_role
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_role_seq;

create table ptl_role (
   id          number default ptl_role_seq.nextval        not null,
   role_code   varchar2(60 char)                          not null,
   role_name   varchar2(200 char)                         not null,
   description varchar2(1000 char),
   is_active   varchar2(1 char) default 'Y'               not null,
   created_by  varchar2(255 char)                         not null,
   created_at  timestamp with local time zone             not null,
   updated_by  varchar2(255 char)                         not null,
   updated_at  timestamp with local time zone             not null,
   row_version number default 1                           not null,
   constraint ptl_pk_role primary key (id),
   constraint ptl_uk_role_role_code unique (role_code),
   constraint ptl_ck_role_is_active check (is_active in ('Y', 'N'))
);

comment on table ptl_role is
   'Access roles. A role grants a set of applications; users get applications through their roles.';
comment on column ptl_role.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_role.role_code is 'Business key of the role, for example STORE_OFFICER.';
comment on column ptl_role.role_name is 'Name shown to administrators.';
comment on column ptl_role.description is 'What the role is for.';
comment on column ptl_role.is_active is 'N stops the role granting access.';
comment on column ptl_role.created_by is 'User who created the row.';
comment on column ptl_role.created_at is 'Time the row was created.';
comment on column ptl_role.updated_by is 'User who last updated the row.';
comment on column ptl_role.updated_at is 'Time the row was last updated.';
comment on column ptl_role.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger ptl_role_biu
   for insert or update on ptl_role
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

end ptl_role_biu;
/
