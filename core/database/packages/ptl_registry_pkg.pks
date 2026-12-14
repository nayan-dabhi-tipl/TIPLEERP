create or replace package ptl_registry_pkg is
   -- =================================================================================================
   -- ptl_registry_pkg - registration and life cycle of the business applications (Phase 4, D-170 to D-172).
   -- Only the Module Admin registers an application; no application reaches the portal without it.
   -- Status (ptl_app.status_code, D-170):
   --    REGISTERED    registered; waits for the one-time ADMIN setup that creates its schema and APEX application
   --    PROVISIONING  that setup is running (phase 7)
   --    SETUP         the APEX application exists (created, or an existing one was linked, D-172); the App Admin adds
   --                  users and checks the settings, then the Module Admin makes it live
   --    LIVE          open to every user with access
   --    DISABLED      hidden from everybody, can be enabled again
   --    ARCHIVED      hidden from everybody; its schema is never dropped
   --    FAILED        the setup failed; Retry runs it again
   -- REGISTERED, PROVISIONING, SETUP and FAILED are seen only by the Module Admin and the App Admins of the application,
   -- with the badge In setup (ptl_access_pkg.has_app_access). is_active follows the status (trigger ptl_app_status_biu).
   -- Planned names (D-171): schema <APP_SCHEMA_PREFIX><NAME> (at most 30 characters, _2, _3 ... when taken), APEX
   -- application id the first free number of APP_ID_RANGE, reserved on save. Both are environment values of
   -- ptl_env_config, read through ptl_env_pkg (D-176).
   -- Every status change writes the change log. No commit: the caller controls the transaction.
   -- =================================================================================================

   co_status_registered   constant varchar2(20 char) := 'REGISTERED';
   co_status_provisioning constant varchar2(20 char) := 'PROVISIONING';
   co_status_setup        constant varchar2(20 char) := 'SETUP';
   co_status_live         constant varchar2(20 char) := 'LIVE';
   co_status_disabled     constant varchar2(20 char) := 'DISABLED';
   co_status_archived     constant varchar2(20 char) := 'ARCHIVED';
   co_status_failed       constant varchar2(20 char) := 'FAILED';

   co_action_go_live constant varchar2(20 char) := 'GO_LIVE';
   co_action_disable constant varchar2(20 char) := 'DISABLE';
   co_action_enable  constant varchar2(20 char) := 'ENABLE';
   co_action_archive constant varchar2(20 char) := 'ARCHIVE';
   co_action_retry   constant varchar2(20 char) := 'RETRY';

   -- how the APEX application of a new registration is found
   co_apex_create constant varchar2(10 char) := 'CREATE';
   co_apex_link   constant varchar2(10 char) := 'LINK';

   co_label_in_setup constant varchar2(30 char) := 'In setup';
   -- Admin Console pages that finish the set-up of an application (page aliases)
   co_page_users    constant varchar2(30 char) := 'USERS-OF-MY-APP';
   co_page_settings constant varchar2(30 char) := 'APP-SETTINGS';

   -- kept for the applications of the previous release; the key lives in ptl_env_config since D-176
   co_param_app_id_range constant varchar2(60 char) := 'APP_ID_RANGE';

   co_err_not_allowed   constant pls_integer := -20701;
   co_err_invalid_value constant pls_integer := -20702;
   co_err_not_found     constant pls_integer := -20703;
   co_err_no_app_id     constant pls_integer := -20704;
   co_err_wrong_status  constant pls_integer := -20705;
   e_not_allowed   exception;
   e_invalid_value exception;
   e_not_found     exception;
   e_no_app_id     exception;
   e_wrong_status  exception;
   pragma exception_init(e_not_allowed, -20701);
   pragma exception_init(e_invalid_value, -20702);
   pragma exception_init(e_not_found, -20703);
   pragma exception_init(e_no_app_id, -20704);
   pragma exception_init(e_wrong_status, -20705);

   -- The text of a status for the Admin Console (Registered, Provisioning, In setup, Live, ...)
   function status_label(p_status_code in varchar2) return varchar2 deterministic;

   -- <APP_SCHEMA_PREFIX><NAME>: the name in capitals, every character that is not a letter or a digit as _,
   -- repeated _ as one,
   -- no _ at the ends, at most 30 characters; _2, _3 ... when a database user has it or another application plans it.
   -- Null when the name has no letter or digit.
   function plan_schema_name(
      p_app_name in ptl_app.app_name%type,
      p_app_code in ptl_app.app_code%type default null
   ) return ptl_app.schema_name%type;

   -- The first number of APP_ID_RANGE (first-last) used by no application of ptl_app and no APEX application of the
   -- workspace. Null when the range is full.
   function next_app_id return ptl_app.apex_app_id%type;

   -- The APEX alias planned for a new application: the code with - for _ (DEMO_FIN -> DEMO-FIN)
   function plan_alias(p_app_code in ptl_app.app_code%type) return ptl_app.apex_app_alias%type;

   -- Live preview of the registration page (Ajax). Module Admin only.
   -- {"appId": n, "schema": "ERP_...", "alias": "...", "codeMessage": text or null, "linked": true|false}
   -- With p_apex_mode LINK the id, schema and alias come from the APEX application p_link_alias.
   function preview_json(
      p_app_name   in ptl_app.app_name%type,
      p_app_code   in ptl_app.app_code%type,
      p_apex_mode  in varchar2,
      p_link_alias in ptl_app.apex_app_alias%type
   ) return clob;

   -- Registers an application in one transaction (no commit): the ptl_app row (REGISTERED, or SETUP when an existing
   -- APEX application is linked), the App Admin (ptl_access_pkg.create_user_for_app, level APP_ADMIN: a known e-mail
   -- links the user, a new one creates it with the temporary password), the default theme and the change log; with
   -- CREATE it calls provision_app. The logos are saved by the caller (ptl_admin_pkg.save_app_logo_upload) in the same
   -- transaction. Returns the application code. Module Admin only.
   function register_app(
      p_app_name        in ptl_app.app_name%type,
      p_app_code        in ptl_app.app_code%type,
      p_app_group_name  in ptl_app.app_group_name%type,
      p_description     in ptl_app.description%type,
      p_icon_class      in ptl_app.icon_class%type,
      p_color_hex       in ptl_app.color_hex%type,
      p_apex_mode       in varchar2,
      p_link_alias      in ptl_app.apex_app_alias%type,
      p_admin_email     in ptl_user.email%type,
      p_admin_full_name in ptl_user.full_name%type,
      p_admin_password  in varchar2,
      p_theme_value     in varchar2
   ) return ptl_app.app_code%type;

   -- Admin Console markup (escaped, D-063 route R3): the status card of the application page (badge, next step,
   -- App ID, schema, registration) and the read-only list "What the new app gets" of Register application
   procedure render_status_card(p_app_code in ptl_app.app_code%type);
   procedure render_checklist;

   -- The message shown after the registration: what happens next
   function next_step_message(p_app_code in ptl_app.app_code%type) return varchar2;

   -- PHASE 7 STUB. Today it only records "Waiting for the one-time ADMIN setup" and leaves the status REGISTERED.
   -- Phase 7 puts here, run by an ADMIN-owned package: create the schema schema_name, install the copy of PTL-STARTER
   -- with the id apex_app_id, create the table APP_USERS in that schema, call ptl_access_pkg.sync_app_users, then
   -- set SETUP (or FAILED with the error in status_message). Module Admin only.
   procedure provision_app(p_app_code in ptl_app.app_code%type);

   -- One status action (co_action_*), checked against the current status:
   --    GO_LIVE  SETUP -> LIVE, only when the APEX application exists
   --    DISABLE  LIVE, SETUP, REGISTERED, FAILED -> DISABLED
   --    ENABLE   DISABLED -> LIVE when it was live before, else SETUP or REGISTERED
   --    ARCHIVE  every status but ARCHIVED -> ARCHIVED (the schema is never dropped)
   --    RETRY    FAILED -> REGISTERED, then provision_app
   -- Writes the change log. Module Admin only.
   procedure change_status(
      p_app_code in ptl_app.app_code%type,
      p_action   in varchar2
   );
end ptl_registry_pkg;
/
