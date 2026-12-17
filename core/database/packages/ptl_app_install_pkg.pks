create or replace package ptl_app_install_pkg is
   -- =================================================================================================
   -- ptl_app_install_pkg - the technical steps of making and removing a business application (Phase 7 step 2b,
   -- D-175): calls of the provisioning robot (<ROBOT_OWNER>.PTL_PROVISION, D-173), grants of the portal's own objects
   -- to the application schema, the APEX install of a copy of PTL-STARTER, and the copies of the users and settings
   -- into the application schema's tables APP_USERS and APP_SETTINGS.
   -- Called only by ptl_registry_pkg (provision_app, remove_app) and ptl_access_pkg (sync of the users), which check
   -- the caller first. Every environment value comes from ptl_env_pkg (D-176): robot owner, workspace, starter id,
   -- schema prefix; no value of a particular database is written here.
   -- Dynamic SQL (reviewed exception, D-175, like the hooks of section 5.1): the robot's owner and the application
   -- schema are known only at run time. Every name is checked (dbms_assert, the configured schema prefix, the robot's
   -- package name), values are bind variables.
   -- Transactions: the robot's DDL, the grants and the APEX install commit by themselves (DDL and APEX import always
   -- do). sync_users and write_settings are DML only and do not commit.
   -- =================================================================================================

   -- keys of APP_SETTINGS written by write_settings
   co_setting_theme      constant varchar2(30 char) := 'DEFAULT_THEME';
   co_setting_logo_light constant varchar2(30 char) := 'LOGO_LIGHT';
   co_setting_logo_dark  constant varchar2(30 char) := 'LOGO_DARK';

   co_err_robot   constant pls_integer := -20190;
   co_err_install constant pls_integer := -20191;
   co_err_check   constant pls_integer := -20192;
   e_robot   exception;
   e_install exception;
   e_check   exception;
   pragma exception_init(e_robot, -20190);
   pragma exception_init(e_install, -20191);
   pragma exception_init(e_check, -20192);

   -- Null when the robot answers now (get_config read again through ptl_env_pkg.load_robot_config), else the reason.
   function robot_problem return varchar2;

   -- The schema name checked: capital letters, digits and _, at most 30 characters, starting with APP_SCHEMA_PREFIX.
   -- Raises e_check otherwise.
   function checked_schema(p_schema in varchar2) return varchar2;

   -- Y when a database user of this name exists, else N
   function schema_exists(p_schema in varchar2) return varchar2;

   -- ---------------------------------------------------------------- robot (each call commits: DDL)
   procedure create_schema(
      p_schema   in varchar2,
      p_quota_mb in number
   );
   procedure create_synonyms(p_schema in varchar2);
   procedure drop_schema(p_schema in varchar2);
   -- JSON of the robot: schema, exists, createdByRobot, inWorkspace, proxyOk, objectCount, quotaMb, usedMb
   function schema_info(p_schema in varchar2) return clob;

   -- ---------------------------------------------------------------- grants of the portal's own objects
   -- the active rows of ptl_app_schema_object as a comma separated list (the robot's create_synonyms format)
   function object_list return varchar2;
   procedure grant_objects(p_schema in varchar2);
   -- revokes what grant_objects gave and never raises for one object (fix 2b-1): a privilege that is not there or a
   -- grantee that is gone is skipped; any other error (for example ORA-04021 while the package is in use) is logged
   -- and the next object is tried. Returns null when everything is revoked, else "OBJECT (ORA-nnnnn), ...".
   -- Only needed while the schema exists: dropping the schema takes its grants with it.
   function revoke_objects(p_schema in varchar2) return varchar2;
   -- Y when APEX lists the schema as a parsing schema of the portal's workspace (a diagnostic for a failed install)
   function in_workspace(p_schema in varchar2) return varchar2;

   -- ---------------------------------------------------------------- APEX workspace of a job (fix 2b-3)
   -- The install and the removal of an APEX application run only in the provisioning jobs (ddl/jobs/
   -- ptl_provision_jobs.sql), made by and running as the portal schema, without an APEX session: the way SQLcl runs an
   -- export file. In an APEX session APEX refuses these APIs ("An API call has been prohibited", fix 2b-2), and a
   -- job created from a page runs as the web gateway user, which APEX does not accept (fix 2b-1).
   -- set_workspace_context refuses an APEX session and a session user other than PORTAL_SCHEMA, then sets
   -- WORKSPACE_NAME (apex_util.set_workspace) and checks it against WORKSPACE_ID; e_install with the context
   -- otherwise. workspace_context describes the context (as read in the calling session) for an error message.
   procedure set_workspace_context;
   function workspace_context return varchar2;

   -- ---------------------------------------------------------------- APEX application
   -- Installs a copy of the starter (STARTER_APP_ID, exported with apex_export) into WORKSPACE_NAME with the id
   -- p_app_id, a new offset, the parsing schema p_schema, the name and the alias. Before the install the export gets
   -- the application's name (substitution APP_NAME), its code (application setting APP_CODE) and a new checksum salt,
   -- and the starter's theme coverage test page is left out: the changes core/tools/new_app.py makes to a file copy.
   -- Must run in a database session that starts after the robot added p_schema to the workspace (a scheduler job
   -- session, fix 2b-1): inside the page request APEX refused the new schema as parsing schema.
   procedure install_app(
      p_app_id   in number,
      p_alias    in varchar2,
      p_name     in varchar2,
      p_app_code in varchar2,
      p_schema   in varchar2
   );
   -- Y when the workspace has the application p_app_id with the parsing schema p_schema (made by install_app)
   function app_installed(
      p_app_id in number,
      p_schema in varchar2
   ) return varchar2;
   -- removes the APEX application p_app_id, only when its parsing schema is p_schema
   procedure remove_app(
      p_app_id in number,
      p_schema in varchar2
   );

   -- ---------------------------------------------------------------- updates and the repository (Phase 7B, D-180)
   -- The last change a developer made to the application or one of its pages in App Builder (time of the database
   -- server); null when nothing changed since it was installed or imported. APEX stamps a page also when a portal user
   -- saves a report on it, so only changes by a developer account of the workspace count.
   function developer_change(p_app_id in number) return date;

   -- The steps of provisioning that a core update has to repeat for an application with its own schema: grants and
   -- synonyms of the portal objects that are missing (a new row of ptl_app_schema_object), APP_USERS and APP_SETTINGS.
   -- Only for SETUP, LIVE or DISABLED and a schema the portal made; returns one line with what was done. Called by
   -- core/tools/sync_apps.py in SQLcl as the portal schema, refused in an APEX session. The grants and the robot's DDL
   -- commit; the caller commits the rest.
   function refresh_app(p_app_code in varchar2) return varchar2;

   -- Y when the robot has its read-only package PTL_PROVISION_READ (admin_setup/upgrade_robot_002.sql)
   function robot_can_read return varchar2;
   -- The DDL of the objects in an application schema the robot made, as a JSON array of type, name, ddl, error
   -- (core/tools/pull_app.py). Raises e_robot when the robot has no read-only package.
   function schema_ddl(p_schema in varchar2) return clob;

   -- ---------------------------------------------------------------- copies into the application schema (no commit)
   -- Y when the portal can write the tables APP_USERS and APP_SETTINGS of p_schema (made by the robot)
   function has_app_tables(p_schema in varchar2) return varchar2;
   -- APP_USERS = the users with direct access of the application (ptl_app_user: level, name, e-mail, active). Access
   -- that comes only from a role is not copied (the portal checks it at sign-in). Nothing happens for an application
   -- without such a schema (linked applications, applications not provisioned yet).
   procedure sync_users(p_app_code in varchar2);
   -- APP_SETTINGS = DEFAULT_THEME (ptl_app_theme), LOGO_LIGHT and LOGO_DARK (ptl_app_logo); a missing one is removed
   procedure write_settings(p_app_code in varchar2);
end ptl_app_install_pkg;
/
