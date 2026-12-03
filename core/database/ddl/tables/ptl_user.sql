-- ====================================================================================================
-- table : ptl_user
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_user_seq;

create table ptl_user (
   id          number default ptl_user_seq.nextval        not null,
   user_name   varchar2(255 char)                         not null,
   full_name   varchar2(200 char)                         not null,
   email       varchar2(320 char),
   designation varchar2(200 char),
   unit_name   varchar2(200 char),
   is_active   varchar2(1 char) default 'Y'               not null,
   created_by  varchar2(255 char)                         not null,
   created_at  timestamp with local time zone             not null,
   updated_by  varchar2(255 char)                         not null,
   updated_at  timestamp with local time zone             not null,
   row_version number default 1                           not null,
   constraint ptl_pk_user primary key (id),
   constraint ptl_uk_user_user_name unique (user_name),
   constraint ptl_ck_user_is_active check (is_active in ('Y', 'N')),
   constraint ptl_ck_user_user_name check (user_name = upper(user_name))
);

comment on table ptl_user is 'Portal users. user_name matches the APEX login name (APP_USER).';
comment on column ptl_user.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_user.user_name is 'Business key: APEX login name in upper case.';
comment on column ptl_user.full_name is 'Name shown in the header and greeting.';
comment on column ptl_user.email is 'Work email address.';
comment on column ptl_user.designation is 'Job title shown under the greeting.';
comment on column ptl_user.unit_name is 'Plant or office of the user.';
comment on column ptl_user.is_active is 'N blocks the user from the portal.';
comment on column ptl_user.created_by is 'User who created the row.';
comment on column ptl_user.created_at is 'Time the row was created.';
comment on column ptl_user.updated_by is 'User who last updated the row.';
comment on column ptl_user.updated_at is 'Time the row was last updated.';
comment on column ptl_user.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger ptl_user_biu
   for insert or update on ptl_user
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

end ptl_user_biu;
/
