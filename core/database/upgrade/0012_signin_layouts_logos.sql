-- module_version: 1.5.0
-- adds-rows: ptl_signin_layout, ptl_brand_asset, ptl_config_param, ptl_config_param_rule
-- ====================================================================================================
-- 0012_signin_layouts_logos.sql - module-v2b: sign-in page layouts and logos (D-160 to D-163).
-- 1. ptl_signin_layout (class R): the five sign-in layouts of the core (SPLIT, CENTERED_CARD, HERO, SIDE_PANEL,
--    MINIMAL_CORPORATE). The look of each layout is in the static file ptl-login.css; the rows only name them.
-- 2. ptl_brand_asset: image_width and image_height of the uploaded file (read at upload; the page reserves the box,
--    no layout shift) and two new slots, inserted only when missing: HEADER_LOGO_DARK (logo for dark mode) and
--    SIGNIN_BACKGROUND (picture of the HERO and SIDE_PANEL sign-in layouts).
-- 3. ptl_app_logo (class K): the logo of an application, a LIGHT and an optional DARK file per application.
-- 4. New parameters, inserted only when missing: SIGNIN_LAYOUT_CODE (default SPLIT = the sign-in page as before),
--    SIGNIN_BG_MAX_SIZE_KB, SIGNIN_BG_ALLOWED_MIME_TYPES, with their rules.
-- No client row is changed; nothing is dropped or deleted (D-087 rule 5.2).
-- ====================================================================================================

-- ---------------------------------------------------------------- ptl_signin_layout (core reference)
-- index map:
--    none beyond primary and unique keys
create sequence ptl_signin_layout_seq;

create table ptl_signin_layout (
   id                  number default ptl_signin_layout_seq.nextval not null,
   signin_layout_code  varchar2(30 char)                            not null,
   layout_name         varchar2(100 char)                           not null,
   description         varchar2(400 char),
   uses_background     varchar2(1 char) default 'N'                 not null,
   display_seq         number(5)                                    not null,
   is_active           varchar2(1 char) default 'Y'                 not null,
   created_by          varchar2(255 char)                           not null,
   created_at          timestamp with local time zone               not null,
   updated_by          varchar2(255 char)                           not null,
   updated_at          timestamp with local time zone               not null,
   row_version         number default 1                             not null,
   constraint ptl_pk_signin_layout primary key (id),
   constraint ptl_uk_signin_layout_code unique (signin_layout_code),
   constraint ptl_ck_signin_layout_code check (regexp_like(signin_layout_code, '^[A-Z][A-Z0-9_]{1,29}$')),
   constraint ptl_ck_signin_layout_uses_bg check (uses_background in ('Y', 'N')),
   constraint ptl_ck_signin_layout_is_active check (is_active in ('Y', 'N'))
);

comment on table ptl_signin_layout is
   'Sign-in page layouts of the core (module-v2b). The look is in ptl-login.css; parameter SIGNIN_LAYOUT_CODE picks one.';
comment on column ptl_signin_layout.id is 'Surrogate key. Used only for joins.';
comment on column ptl_signin_layout.signin_layout_code is 'Business key of the layout, for example HERO.';
comment on column ptl_signin_layout.layout_name is 'Name shown in the Admin Console.';
comment on column ptl_signin_layout.description is 'Line under the layout card in the Admin Console.';
comment on column ptl_signin_layout.uses_background is 'Y when the layout shows the SIGNIN_BACKGROUND picture.';
comment on column ptl_signin_layout.display_seq is 'Order in the Admin Console.';
comment on column ptl_signin_layout.is_active is 'N retires the layout (it can no longer be chosen).';
comment on column ptl_signin_layout.created_by is 'User who created the row.';
comment on column ptl_signin_layout.created_at is 'Time the row was created.';
comment on column ptl_signin_layout.updated_by is 'User who last updated the row.';
comment on column ptl_signin_layout.updated_at is 'Time the row was last updated.';
comment on column ptl_signin_layout.row_version is 'Optimistic locking counter, incremented on every update.';

-- ---------------------------------------------------------------- ptl_brand_asset: picture size
alter table ptl_brand_asset add (
   image_width  number(6),
   image_height number(6)
);

comment on column ptl_brand_asset.image_width is 'Width of the picture in pixels, read at upload; null when unknown.';
comment on column ptl_brand_asset.image_height is 'Height of the picture in pixels, read at upload; null when unknown.';

-- ---------------------------------------------------------------- ptl_app_logo (client configuration)
-- index map:
--    ptl_uk_app_logo (app_code, variant_code)   also serves the foreign key to ptl_app (leading column)
create sequence ptl_app_logo_seq;

create table ptl_app_logo (
   id            number default ptl_app_logo_seq.nextval not null,
   app_code      varchar2(30 char)                       not null,
   variant_code  varchar2(10 char)                       not null,
   file_name     varchar2(400 char)                      not null,
   mime_type     varchar2(100 char)                      not null,
   content       blob                                    not null,
   image_width   number(6),
   image_height  number(6),
   created_by    varchar2(255 char)                      not null,
   created_at    timestamp with local time zone          not null,
   updated_by    varchar2(255 char)                      not null,
   updated_at    timestamp with local time zone          not null,
   row_version   number default 1                        not null,
   constraint ptl_pk_app_logo primary key (id),
   constraint ptl_uk_app_logo unique (app_code, variant_code),
   constraint ptl_fk_app_logo_app foreign key (app_code) references ptl_app (app_code),
   constraint ptl_ck_app_logo_variant check (variant_code in ('LIGHT', 'DARK')),
   constraint ptl_ck_app_logo_mime check (mime_type in ('image/png', 'image/jpeg', 'image/webp', 'image/svg+xml'))
);

comment on table ptl_app_logo is
   'Logo of an application (module-v2b): LIGHT, and optionally DARK for dark mode. Shown instead of the icon.';
comment on column ptl_app_logo.id is 'Surrogate key. Used only for joins.';
comment on column ptl_app_logo.app_code is 'Application (ptl_app).';
comment on column ptl_app_logo.variant_code is 'LIGHT (always used) or DARK (dark mode; falls back to LIGHT).';
comment on column ptl_app_logo.file_name is 'Original file name of the uploaded file.';
comment on column ptl_app_logo.mime_type is 'Checked MIME type of the file (PNG, JPEG, WebP or SVG).';
comment on column ptl_app_logo.content is 'File content.';
comment on column ptl_app_logo.image_width is 'Width of the picture in pixels, read at upload; null when unknown.';
comment on column ptl_app_logo.image_height is 'Height of the picture in pixels, read at upload; null when unknown.';
comment on column ptl_app_logo.created_by is 'User who created the row.';
comment on column ptl_app_logo.created_at is 'Time the row was created.';
comment on column ptl_app_logo.updated_by is 'User who last updated the row.';
comment on column ptl_app_logo.updated_at is 'Time the row was last updated.';
comment on column ptl_app_logo.row_version is 'Optimistic locking counter, incremented on every update; part of the logo url.';

-- ---------------------------------------------------------------- audit triggers of the new tables
-- trigger ptl_signin_layout_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
create or replace trigger ptl_signin_layout_biu
   for insert or update on ptl_signin_layout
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

end ptl_signin_layout_biu;
/

-- trigger ptl_app_logo_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
create or replace trigger ptl_app_logo_biu
   for insert or update on ptl_app_logo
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

end ptl_app_logo_biu;
/

-- ---------------------------------------------------------------- the five layouts (core reference, insert only)
merge into ptl_signin_layout t
using (
   select 'SPLIT' as signin_layout_code, 'Split' as layout_name,
          'Two panels: brand and headline on one side, the form on the other (the original sign-in page).'
             as description,
          'N' as uses_background, 10 as display_seq
     from dual
   union all
   select 'CENTERED_CARD', 'Centered card', 'One card in the middle of the page with the logo above the form.', 'N', 20
     from dual
   union all
   select 'HERO', 'Hero', 'Full-screen picture or theme gradient with the form on a glass card.', 'Y', 30 from dual
   union all
   select 'SIDE_PANEL', 'Side panel', 'A narrow form panel on one side, the brand and a picture on the other.', 'Y', 40
     from dual
   union all
   select 'MINIMAL_CORPORATE', 'Minimal corporate', 'A logo bar on top and a simple form below: a plain office look.',
          'N', 50
     from dual
) s
   on (t.signin_layout_code = s.signin_layout_code)
 when not matched then
   insert (signin_layout_code, layout_name, description, uses_background, display_seq)
   values (s.signin_layout_code, s.layout_name, s.description, s.uses_background, s.display_seq);

-- ---------------------------------------------------------------- new brand asset slots (insert only)
merge into ptl_brand_asset t
using (
   select 'HEADER_LOGO_DARK' as asset_code, 'Header logo for dark mode' as asset_name, 'N' as show_on_plate from dual
   union all
   select 'SIGNIN_BACKGROUND', 'Sign-in background picture', 'N' from dual
) s
   on (t.asset_code = s.asset_code)
 when not matched then
   insert (asset_code, asset_name, show_on_plate)
   values (s.asset_code, s.asset_name, s.show_on_plate);

-- ---------------------------------------------------------------- new parameters (insert only)
merge into ptl_config_param t
using (
   select 'SIGNIN_LAYOUT_CODE' as param_code, 'SPLIT' as param_value, 'VARCHAR2' as data_type,
          'Layout of the sign-in page of every application (ptl_signin_layout). Set in the Admin Console.'
             as description
     from dual
   union all
   select 'SIGNIN_BG_MAX_SIZE_KB', '1024', 'NUMBER', 'Largest sign-in background picture in KB.' from dual
   union all
   select 'SIGNIN_BG_ALLOWED_MIME_TYPES', 'image/png,image/jpeg,image/webp', 'VARCHAR2',
          'File types allowed for the sign-in background picture (never SVG).' from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);

merge into ptl_config_param_rule t
using (
   select 'SIGNIN_LAYOUT_CODE' as param_code, 'Branding' as param_group, cast(null as number) as min_value,
          cast(null as number) as max_value, cast(null as varchar2(1000 char)) as allowed_values,
          '^[A-Z][A-Z0-9_]{1,29}$' as value_pattern, 'SPLIT' as default_value, 'N' as is_editable,
          80 as display_seq
     from dual
   union all select 'SIGNIN_BG_MAX_SIZE_KB', 'Branding', 50, 1024, null, null, '1024', 'Y', 90 from dual
   union all select 'SIGNIN_BG_ALLOWED_MIME_TYPES', 'Branding', null, null, null,
                    '^image/(png|jpeg|webp)(,image/(png|jpeg|webp))*$', 'image/png,image/jpeg,image/webp', 'Y', 100
               from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_group, min_value, max_value, allowed_values, value_pattern, default_value, is_editable,
           display_seq)
   values (s.param_code, s.param_group, s.min_value, s.max_value, s.allowed_values, s.value_pattern, s.default_value,
           s.is_editable, s.display_seq);
