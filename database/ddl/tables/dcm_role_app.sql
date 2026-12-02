-- ====================================================================================================
-- table : dcm_role_app
-- index map:
--    dcm_role_app_idx1 : app_id (fk to dcm_app)
--    fk role_id to dcm_role : covered by dcm_uk_role_app_role_app (leading column)
-- ====================================================================================================
create sequence dcm_role_app_seq;

create table dcm_role_app (
   id          number default dcm_role_app_seq.nextval    not null,
   role_id     number                                     not null,
   app_id      number                                     not null,
   created_by  varchar2(255 char)                         not null,
   created_at  timestamp with local time zone             not null,
   updated_by  varchar2(255 char)                         not null,
   updated_at  timestamp with local time zone             not null,
   row_version number default 1                           not null,
   constraint dcm_pk_role_app primary key (id),
   constraint dcm_uk_role_app_role_app unique (role_id, app_id),
   constraint dcm_fk_role_app_role foreign key (role_id)
      references dcm_role (id),
   constraint dcm_fk_role_app_app foreign key (app_id)
      references dcm_app (id)
);

create index dcm_role_app_idx1 on dcm_role_app (app_id);

comment on table dcm_role_app is 'Applications granted by each role.';
comment on column dcm_role_app.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column dcm_role_app.role_id is 'Role that grants the application.';
comment on column dcm_role_app.app_id is 'Application granted by the role.';
comment on column dcm_role_app.created_by is 'User who created the row.';
comment on column dcm_role_app.created_at is 'Time the row was created.';
comment on column dcm_role_app.updated_by is 'User who last updated the row.';
comment on column dcm_role_app.updated_at is 'Time the row was last updated.';
comment on column dcm_role_app.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger dcm_role_app_biu
   for insert or update on dcm_role_app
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

end dcm_role_app_biu;
/
