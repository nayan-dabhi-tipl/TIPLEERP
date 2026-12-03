-- ====================================================================================================
-- table : ptl_brand_asset
-- index map:
--    none beyond primary and unique keys
-- ====================================================================================================
create sequence ptl_brand_asset_seq;

create table ptl_brand_asset (
   id            number default ptl_brand_asset_seq.nextval not null,
   asset_code    varchar2(50 char)                          not null,
   asset_name    varchar2(200 char)                         not null,
   file_name     varchar2(400 char),
   mime_type     varchar2(100 char),
   content       blob,
   show_on_plate varchar2(1 char) default 'Y'               not null,
   created_by    varchar2(255 char)                         not null,
   created_at    timestamp with local time zone             not null,
   updated_by    varchar2(255 char)                         not null,
   updated_at    timestamp with local time zone             not null,
   row_version   number default 1                           not null,
   constraint ptl_pk_brand_asset primary key (id),
   constraint ptl_uk_brand_asset_asset_code unique (asset_code),
   constraint ptl_ck_brand_asset_show_on_plate check (show_on_plate in ('Y', 'N'))
);

comment on table ptl_brand_asset is
   'Client branding files such as the header logo. Shown on every page of every application.';
comment on column ptl_brand_asset.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column ptl_brand_asset.asset_code is 'Business key of the asset, for example HEADER_LOGO.';
comment on column ptl_brand_asset.asset_name is 'Readable name of the asset.';
comment on column ptl_brand_asset.file_name is 'Original file name of the uploaded file.';
comment on column ptl_brand_asset.mime_type is 'MIME type of the file, for example image/svg+xml.';
comment on column ptl_brand_asset.content is 'File content. Null means the default text badge is shown.';
comment on column ptl_brand_asset.show_on_plate is 'Y shows the logo on a white plate for dark headers.';
comment on column ptl_brand_asset.created_by is 'User who created the row.';
comment on column ptl_brand_asset.created_at is 'Time the row was created.';
comment on column ptl_brand_asset.updated_by is 'User who last updated the row.';
comment on column ptl_brand_asset.updated_at is 'Time the row was last updated.';
comment on column ptl_brand_asset.row_version is 'Optimistic locking counter, incremented on every update.';

create or replace trigger ptl_brand_asset_biu
   for insert or update on ptl_brand_asset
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

end ptl_brand_asset_biu;
/
