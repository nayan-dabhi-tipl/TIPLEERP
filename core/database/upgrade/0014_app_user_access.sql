-- module_version: 1.7.0
-- ====================================================================================================
-- 0014_app_user_access.sql - Phase C (D-166): two access levels inside an application.
-- 1. ptl_app_user (class K): direct access of a user to an application, level APP_ADMIN (full use of the
--    application and manages its users in the Admin Console) or APP_USER (full use, no admin functions).
--    A user's applications are the applications of the user's roles (ptl_user_role, ptl_role_app, unchanged)
--    UNION the applications of this table. Menu, page and button permissions are not part of the model.
-- 2. Audit trigger ptl_app_user_biu.
-- No row is inserted; no client row is changed; nothing is dropped (D-087 rule 5.2).
-- ====================================================================================================

-- ---------------------------------------------------------------- ptl_app_user (client configuration)
-- index map:
--    ptl_uk_app_user (app_id, user_id)   also serves the foreign key to ptl_app (leading column)
--    ptl_app_user_user_ix (user_id)      foreign key to ptl_user
create sequence ptl_app_user_seq;

create table ptl_app_user (
   id            number default ptl_app_user_seq.nextval not null,
   app_id        number                                  not null,
   user_id       number                                  not null,
   access_level  varchar2(10 char)                       not null,
   granted_by    varchar2(255 char)                      not null,
   granted_on    timestamp with local time zone          not null,
   created_by    varchar2(255 char)                      not null,
   created_at    timestamp with local time zone          not null,
   updated_by    varchar2(255 char)                      not null,
   updated_at    timestamp with local time zone          not null,
   row_version   number default 1                        not null,
   constraint ptl_pk_app_user primary key (id),
   constraint ptl_uk_app_user unique (app_id, user_id),
   constraint ptl_fk_app_user_app foreign key (app_id) references ptl_app (id),
   constraint ptl_fk_app_user_user foreign key (user_id) references ptl_user (id),
   constraint ptl_ck_app_user_level check (access_level in ('APP_ADMIN', 'APP_USER'))
);

create index ptl_app_user_user_ix on ptl_app_user (user_id);

comment on table ptl_app_user is
   'Direct access of a user to an application (Phase C, D-166). Union with the role access of ptl_role_app.';
comment on column ptl_app_user.id is 'Surrogate key. Used only for joins.';
comment on column ptl_app_user.app_id is 'Application (ptl_app).';
comment on column ptl_app_user.user_id is 'User (ptl_user).';
comment on column ptl_app_user.access_level is
   'APP_ADMIN: full use and manages the users of the application; APP_USER: full use, no admin functions.';
comment on column ptl_app_user.granted_by is 'Portal user who gave or last changed the access.';
comment on column ptl_app_user.granted_on is 'Time the access was given or last changed.';
comment on column ptl_app_user.created_by is 'User who created the row.';
comment on column ptl_app_user.created_at is 'Time the row was created.';
comment on column ptl_app_user.updated_by is 'User who last updated the row.';
comment on column ptl_app_user.updated_at is 'Time the row was last updated.';
comment on column ptl_app_user.row_version is 'Optimistic locking counter, incremented on every update.';

-- ---------------------------------------------------------------- audit trigger
-- trigger ptl_app_user_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
create or replace trigger ptl_app_user_biu
   for insert or update on ptl_app_user
   compound trigger

   before each row is
      l_user varchar2(255 char);
   begin
      l_user := ptl_session_pkg.get_audit_user;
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

end ptl_app_user_biu;
/
