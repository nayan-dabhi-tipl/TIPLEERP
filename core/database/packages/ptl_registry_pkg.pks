create or replace package ptl_registry_pkg is
   -- =================================================================================================
   -- ptl_registry_pkg - registration and life cycle of the business applications (Phase 4, D-170 to D-172).
   -- Only the Module Admin registers an application; no application reaches the portal without it.
   -- Status (ptl_app.status_code, D-170):
   --    REGISTERED    registered; provision_app creates its schema and APEX application next (Retry setup: again)
   --    PROVISIONING  the background run of provision_app is going on (Phase 7 step 2b and fix 2b-1, D-175)
   --    SETUP         the APEX application exists (created, or an existing one was linked, D-172); the App Admin adds
   --                  users and checks the settings, then the Module Admin makes it live
   --    LIVE          open to every user with access
   --    DISABLED      hidden from everybody, can be enabled again
   --    ARCHIVED      hidden from everybody; its schema is never dropped
   --    FAILED        provision_app failed (the step and the error are in status_message, everything made was undone);
   --                  Retry setup runs it again from the start
   -- REGISTERED, PROVISIONING, SETUP and FAILED are seen only by the Module Admin and the App Admins of the application,
   -- with the badge In setup (ptl_access_pkg.has_app_access). is_active follows the status (trigger ptl_app_status_biu).
   -- Planned names (D-171): schema <APP_SCHEMA_PREFIX><NAME> (at most 30 characters, _2, _3 ... when taken), APEX
   -- application id the first free number of APP_ID_RANGE, reserved on save. Both are environment values of
   -- ptl_env_config, read through ptl_env_pkg (D-176).
   -- Every status change writes the change log. No commit: the caller controls the transaction - except provision_app,
   -- run_provision and remove_app, which commit (the robot's DDL, the scheduler jobs and the APEX install and removal
   -- commit by themselves, D-175).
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

   -- where the APEX source of an application is kept (ptl_app.source_code, Phase 7B, D-180)
   co_source_repo   constant varchar2(10 char) := 'REPO';     -- in the repository
   co_source_portal constant varchar2(10 char) := 'PORTAL';   -- made or linked by Register application, not pulled yet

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
   co_err_entry         constant pls_integer := -20706;   -- an insert into ptl_app outside this package (D-177)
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
   e_entry         exception;
   pragma exception_init(e_entry, -20706);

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
   -- links the user, a new one creates it with the temporary password), the default theme and the change log. The
   -- logos are saved by the caller (ptl_admin_pkg.save_app_logo_upload) in the same transaction; with CREATE the caller
   -- then runs provision_app (it commits that transaction first). Returns the application code. Module Admin only.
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

   -- ---------------------------------------------------------------- single entry point (Phase 6, D-177)
   -- A ptl_app row is created only by this package: register_app (Register application in the Admin Console, every
   -- new business application) and add_repo_app (an application whose APEX source is kept in the repository). The
   -- trigger ptl_app_entry_bi refuses every other insert (e_entry); insert_allowed tells it whether this package is
   -- inserting right now. ptl_admin_pkg.save_app only updates existing rows.
   function insert_allowed return varchar2;

   -- Y when a provisioning run of this portal created the schema (its step 2 line is in the change log); the health
   -- check (ptl_health_pkg) treats any other schema with the prefix as external and never touches it
   function made_by_portal(p_schema in varchar2) return varchar2;

   -- An application kept in the repository (its APEX application is made with core/tools/new_app.py and imported
   -- with tools/apex_import.sh): used by new_app.py --register, the client list loader (ptl_loader_pkg), the demo
   -- data (samples/demo) and the tests. Inserts the row only when the code is new and returns its id; an existing
   -- row is returned unchanged. The status follows is_active (no lifecycle, as every row from before 1.9.0: LIVE or
   -- DISABLED). Refused in an APEX session (pages use register_app) and for a core alias (PTL-...), a bad code or an
   -- alias or App ID another application uses.
   function add_repo_app(
      p_app_code        in ptl_app.app_code%type,
      p_app_name        in ptl_app.app_name%type,
      p_apex_app_alias  in ptl_app.apex_app_alias%type,
      p_icon_class      in ptl_app.icon_class%type,
      p_color_hex       in ptl_app.color_hex%type,
      p_display_seq     in ptl_app.display_seq%type,
      p_description     in ptl_app.description%type default null,
      p_app_group_name  in ptl_app.app_group_name%type default null,
      p_home_page_alias in ptl_app.home_page_alias%type default null,
      p_is_active       in ptl_app.is_active%type default 'Y',
      p_apex_app_id     in ptl_app.apex_app_id%type default null
   ) return ptl_app.id%type;

   -- "Portal-created (not in repo)", "In repo" or "In repo - last pulled <date> (<path>)"
   function source_text(
      p_source_code    in ptl_app.source_code%type,
      p_last_pulled_on in ptl_app.last_pulled_on%type,
      p_repo_path      in ptl_app.repo_path%type
   ) return varchar2;

   -- Called by core/tools/pull_app.py after it wrote the application into the repository: source_code REPO, the time
   -- the export started (so a change made in App Builder during the export is still newer) and the folder. Refused
   -- in an APEX session. Writes the change log; no commit.
   procedure mark_pulled(
      p_app_code  in ptl_app.app_code%type,
      p_repo_path in ptl_app.repo_path%type,
      p_pulled_on in ptl_app.last_pulled_on%type
   );

   -- Admin Console markup (escaped, D-063 route R3): the status card of the application page (badge, next step,
   -- App ID, schema, source, registration) and the read-only list "What the new app gets" of Register application
   procedure render_status_card(p_app_code in ptl_app.app_code%type);
   procedure render_checklist;

   -- The message shown after the registration: what happens next
   function next_step_message(p_app_code in ptl_app.app_code%type) return varchar2;

   -- Phase 7 step 2b and fixes 2b-1 to 2b-3 (D-175): makes a REGISTERED application, every value from ptl_env_pkg
   -- (D-176). In the page request: commits the caller's transaction, then 0: checks (robot reachable, schema name and
   -- prefix, quota within the robot's largest quota, workspace and portal schema of the robot, App ID in APP_ID_RANGE
   -- and free, starter installed); a problem gives FAILED "Not started: ..." and nothing is made. 1: PROVISIONING and
   -- the background run starts (job PTL_PROV_PART_1). Never raises for a failed step: the status shows it.
   -- Module Admin only.
   procedure provision_app(p_app_code in ptl_app.app_code%type);

   -- The background run, called only by its own scheduler job (refused elsewhere). The jobs PTL_PROV_PART_1,
   -- PTL_PROV_PART_2 and PTL_PROV_REMOVE are made by the portal schema (ddl/jobs/ptl_provision_jobs.sql) and run as
   -- it, without an APEX session; each part first sets the workspace (ptl_app_install_pkg.set_workspace_context). A
   -- FAILED message ends with the context the job had [workspace ...]. p_requested_by is the Module Admin who
   -- started the run. Part 1: 2 the robot creates the schema with APP_SCHEMA_QUOTA_MB; 3 the portal grants the
   -- objects of ptl_app_schema_object and the robot makes their synonyms; then it starts part 2 (a new session that
   -- APEX sees the new workspace schema in): 4 the copy of the starter is installed; 5 APP_USERS and APP_SETTINGS are
   -- written; 6 SETUP "Ready for set-up". Each step is in status_message and the change log (column provision_step)
   -- and committed. On an error the run undoes, each part on its own: the APEX application, the schema made in this
   -- run (with its grants and synonyms), and the grants only while the schema is still there; the status is FAILED
   -- "Failed at step N: <error> Undone: <each part and its result>". Part R (Remove application): removes the APEX
   -- application of the application's schema; on an error the status is FAILED "Removal stopped at the APEX
   -- application: ...". Never raises.
   procedure run_provision(
      p_app_code     in varchar2,
      p_part         in varchar2,
      p_requested_by in varchar2
   );

   -- Y while a job of the application's run is running, or its last step was less than PROVISION_START_GRACE_SECONDS ago
   function provision_running(p_app_code in ptl_app.app_code%type) return varchar2;

   -- Y when an application with this code exists; page 31 shows render_app_not_found otherwise (fix 2b-2)
   function app_exists(p_app_code in ptl_app.app_code%type) return varchar2;
   procedure render_app_not_found;

   -- Y when the application may be removed: Registered, In setup, Failed, or Provisioning with a stopped run (no
   -- job), and never live
   function can_remove(p_app_code in ptl_app.app_code%type) return varchar2;

   -- Removes an application that never went live (can_remove), after the name was typed exactly (p_confirm_name):
   -- when the robot made its schema, the APEX application of that schema (by the job PTL_PROV_REMOVE, this request
   -- waits for it: APEX refuses the removal API in a page), then the schema with its grants and
   -- synonyms (the robot refuses a schema with objects it did not make: its message is raised as is and the status
   -- becomes FAILED); a linked APEX application is kept. Then the portal rows (activity of the set-up, preferences,
   -- role and user access, theme, logos, menus, the application) and one change log line. Commits before the robot
   -- steps. Module Admin only.
   procedure remove_app(
      p_app_code     in ptl_app.app_code%type,
      p_confirm_name in varchar2
   );

   -- Admin Console markup (escaped, R3): the warning of the Remove application dialog, and the Schema card of the
   -- application page (live schema_info of the robot for a schema it made, and the connect hint
   -- <PORTAL_SCHEMA>[<schema>]; a planned or linked schema is only named)
   procedure render_remove_summary(p_app_code in ptl_app.app_code%type);
   -- the progress panel of Register application (hidden; ptl-admin.js shows it when the page is submitted and
   -- hides it again when errors come back)
   procedure render_register_progress;
   -- page 30: a marker that makes ptl-admin.js reload the page while a background run is going on (the status card
   -- of page 31 has its own)
   procedure render_poll_marker;
   procedure render_schema_card(p_app_code in ptl_app.app_code%type);

   -- One status action (co_action_*), checked against the current status:
   --    GO_LIVE  SETUP -> LIVE, only when the APEX application exists
   --    DISABLE  LIVE, SETUP, REGISTERED, FAILED -> DISABLED
   --    ENABLE   DISABLED -> LIVE when it was live before, else SETUP or REGISTERED
   --    ARCHIVE  every status but ARCHIVED and PROVISIONING -> ARCHIVED (the schema is never dropped)
   --    RETRY    FAILED or REGISTERED -> REGISTERED, then provision_app (it commits and starts the background run)
   -- Writes the change log. Module Admin only.
   procedure change_status(
      p_app_code in ptl_app.app_code%type,
      p_action   in varchar2
   );
end ptl_registry_pkg;
/
