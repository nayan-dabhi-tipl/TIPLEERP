-- module_version: 1.11.0
-- ====================================================================================================
-- 0018_app_provisioning.sql - Phase 7 step 2b (D-175): registration creates the schema and installs the app.
-- 1. ptl_app_schema_object (class R, core reference): the ONE list of the portal's own objects that a business
--    application made from PTL-STARTER uses (its pages, the shared code subscribed from PTL-MASTER and the static
--    sources). At provisioning the portal grants each of them to the new application schema (EXECUTE on a package,
--    SELECT on a view) and the robot makes a private synonym for each, so the unqualified names of the starter work.
--    A new core object used by the starter gets a row in a later upgrade script.
-- 2. The rows (inserted only when missing; a core row may be corrected by a later upgrade: class R).
-- The audit trigger lives in ddl/triggers/ptl_app_schema_object_biu.sql (class code, run after this script); the
-- rows below therefore give their audit columns themselves. Nothing of the client is changed (D-087 rule 5.2).
-- ====================================================================================================

-- ---------------------------------------------------------------- 1. ptl_app_schema_object (core reference)
-- index map:
--    ptl_uk_app_schema_object (object_name)   business key
create sequence ptl_app_schema_object_seq;

create table ptl_app_schema_object (
   id             number default ptl_app_schema_object_seq.nextval not null,
   object_name    varchar2(128 char)                                not null,
   object_type    varchar2(20 char)                                 not null,
   privilege_code varchar2(20 char)                                 not null,
   note           varchar2(400 char)                                not null,
   is_active      varchar2(1 char) default 'Y'                      not null,
   display_seq    number                                            not null,
   created_by     varchar2(255 char)                                not null,
   created_at     timestamp with local time zone                    not null,
   updated_by     varchar2(255 char)                                not null,
   updated_at     timestamp with local time zone                    not null,
   row_version    number default 1                                  not null,
   constraint ptl_pk_app_schema_object primary key (id),
   constraint ptl_uk_app_schema_object unique (object_name),
   constraint ptl_ck_app_schema_object_name check (regexp_like(object_name, '^PTL_[A-Z0-9_]{1,124}$')),
   constraint ptl_ck_app_schema_object_type check (object_type in ('PACKAGE', 'VIEW')),
   constraint ptl_ck_app_schema_object_priv check (privilege_code in ('EXECUTE', 'SELECT')),
   constraint ptl_ck_app_schema_object_pair check (object_type = 'PACKAGE' and privilege_code = 'EXECUTE'
                                                   or object_type = 'VIEW' and privilege_code = 'SELECT'),
   constraint ptl_ck_app_schema_object_act check (is_active in ('Y', 'N'))
);

comment on table ptl_app_schema_object is
   'Portal objects granted to an application schema at provisioning, each with a synonym (D-175).';

-- ---------------------------------------------------------------- 2. the rows (insert only when missing)
merge into ptl_app_schema_object t
using (
   select 'PTL_SESSION_PKG' as object_name, 'PACKAGE' as object_type, 'EXECUTE' as privilege_code, 10 as display_seq,
          'Signed-in portal user: authorization, application computations and processes, sign-in and change password.'
             as note
     from dual
   union all
   select 'PTL_AUTH_PKG', 'PACKAGE', 'EXECUTE', 20,
          'Authentication scheme of the portal (sign-in, password change) and its application processes.'
     from dual
   union all
   select 'PTL_PORTAL_PKG', 'PACKAGE', 'EXECUTE', 30,
          'Access check of the authorization scheme ptl-has-app-access, application computations and processes.'
     from dual
   union all
   select 'PTL_PORTAL_UI_PKG', 'PACKAGE', 'EXECUTE', 40,
          'Sign-in page body (page 9999) and the header markup of the application processes.'
     from dual
   union all
   select 'PTL_SHELL_PKG', 'PACKAGE', 'EXECUTE', 50,
          'Application shell: Page 0, home page, Coming soon page, breadcrumb and page URLs.'
     from dual
   union all
   select 'PTL_SHELL_UI_PKG', 'PACKAGE', 'EXECUTE', 60,
          'Application menu (top, left or right) on Page 0 and its Ajax processes.'
     from dual
   union all
   select 'PTL_THEME_PKG', 'PACKAGE', 'EXECUTE', 70,
          'Theme of the application: CSS variables, theme picker and its save process, theme list.'
     from dual
   union all
   select 'PTL_BRAND_PKG', 'PACKAGE', 'EXECUTE', 80,
          'Logos of the company and of the application (application process ptl-brand-logo).'
     from dual
   union all
   select 'PTL_CONFIG_PKG', 'PACKAGE', 'EXECUTE', 90,
          'Configuration values read by the application computations (company name, portal URL).'
     from dual
   union all
   select 'PTL_HOOK_PKG', 'PACKAGE', 'EXECUTE', 100,
          'Client hook points called by the application processes (menu hook).'
     from dual
   union all
   select 'PTL_LOG_PKG', 'PACKAGE', 'EXECUTE', 110,
          'Error and activity logging of the application processes (page visits).'
     from dual
   union all
   select 'PTL_ERROR_PKG', 'PACKAGE', 'EXECUTE', 120,
          'Error handling function of the application (application definition).'
     from dual
   union all
   select 'PTL_APP_MENU_LIST_V', 'VIEW', 'SELECT', 130,
          'Source of the dynamic list ptl-app-menu (left menu), subscribed from PTL-MASTER.'
     from dual
) s
on (t.object_name = s.object_name)
when not matched then
   insert (object_name, object_type, privilege_code, note, is_active, display_seq,
           created_by, created_at, updated_by, updated_at, row_version)
   values (s.object_name, s.object_type, s.privilege_code, s.note, 'Y', s.display_seq,
           user, systimestamp, user, systimestamp, 1);

commit;
