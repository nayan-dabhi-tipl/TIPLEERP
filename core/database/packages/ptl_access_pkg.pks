create or replace package ptl_access_pkg is
   -- ==================================================================================================
   -- ptl_access_pkg - who may use which application (Phase C, D-166).
   -- Inside an application there are only two levels:
   --    APP_ADMIN  full use of the application and manages that application's users in the Admin Console
   --    APP_USER   full use of the application, no admin functions
   -- A user's applications = the applications of the user's active roles (ptl_user_role, ptl_role_app; the
   -- legacy path, unchanged) UNION the applications of ptl_app_user (direct access). Only an active user and an
   -- active application count. The Module Admin (role ERP_ADMIN) may do everything.
   -- has_app_access is the one access check of the module: the page check of the business applications,
   -- the landing tiles, the application switcher, the search, deep links and Recent pages all reach it
   -- through ptl_portal_pkg.
   -- Write rules: every change writes the change log (ptl_change_log, who, application/user, old -> new).
   -- No commit (the caller controls the transaction).
   -- ==================================================================================================

   co_level_admin constant ptl_app_user.access_level%type := 'APP_ADMIN';
   co_level_user  constant ptl_app_user.access_level%type := 'APP_USER';
   co_yes         constant varchar2(1 char) := 'Y';
   co_no          constant varchar2(1 char) := 'N';

   co_err_not_allowed   constant pls_integer := -20611;
   co_err_invalid_value constant pls_integer := -20612;
   co_err_not_found     constant pls_integer := -20613;
   co_err_last_admin    constant pls_integer := -20614;

   e_not_allowed exception;
   pragma exception_init(e_not_allowed, -20611);
   e_invalid_value exception;
   pragma exception_init(e_invalid_value, -20612);
   e_not_found exception;
   pragma exception_init(e_not_found, -20613);
   e_last_admin exception;
   pragma exception_init(e_last_admin, -20614);

   -- ---------------------------------------------------------------- checks (Y or N)
   -- Y when the active user may use the application. LIVE: through an active role or a ptl_app_user row.
   -- REGISTERED, PROVISIONING, SETUP, FAILED (Phase 4, D-170): only the Module Admin and its App Admins.
   -- DISABLED, ARCHIVED: nobody.
   function has_app_access(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return varchar2;

   -- Y when the user is an active Module Admin (active role ERP_ADMIN)
   function is_module_admin(p_user_name in ptl_user.user_name%type) return varchar2;

   -- Y for a Module Admin, or a user with level APP_ADMIN on the active application
   function is_app_admin(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return varchar2;

   -- Y for a Module Admin, or an APP_ADMIN of at least one active application (opens the Admin Console)
   function is_console_user(p_user_name in ptl_user.user_name%type) return varchar2;

   -- ---------------------------------------------------------------- Module Admin
   -- Replaces the user's DIRECT access in one call. Lists are application codes separated by ':'.
   -- A code in both lists becomes APP_ADMIN. Applications of the roles are not touched.
   procedure set_user_apps(
      p_user_name  in ptl_user.user_name%type,
      p_admin_apps in varchar2,
      p_user_apps  in varchar2
   );

   -- ---------------------------------------------------------------- Module Admin or the application's APP_ADMIN
   procedure add_app_user(
      p_app_code     in ptl_app.app_code%type,
      p_user_name    in ptl_user.user_name%type,
      p_access_level in ptl_app_user.access_level%type
   );

   -- refuses to downgrade the last APP_ADMIN of the application
   procedure set_app_user_level(
      p_app_code     in ptl_app.app_code%type,
      p_user_name    in ptl_user.user_name%type,
      p_access_level in ptl_app_user.access_level%type
   );

   -- removes the direct access only (role access stays); refuses to remove the last APP_ADMIN
   procedure remove_app_user(
      p_app_code  in ptl_app.app_code%type,
      p_user_name in ptl_user.user_name%type
   );

   -- New e-mail: creates the user (user name = the e-mail in capitals) with the temporary password; the
   -- password rules of ptl_auth_pkg apply and the user must change it at the first sign-in.
   -- Known e-mail: links the existing user; the password is not touched.
   -- Then gives the access. Returns the user name.
   function create_user_for_app(
      p_app_code      in ptl_app.app_code%type,
      p_email         in ptl_user.email%type,
      p_full_name     in ptl_user.full_name%type,
      p_temp_password in varchar2,
      p_access_level  in ptl_app_user.access_level%type
   ) return ptl_user.user_name%type;

   -- The direct level of the user on the application (APP_ADMIN, APP_USER), null without a ptl_app_user row
   function get_direct_level(
      p_app_code  in ptl_app.app_code%type,
      p_user_name in ptl_user.user_name%type
   ) return ptl_app_user.access_level%type;

   -- p_app_code when the user may manage it, else the first application (by name) the user may manage, else null
   function admin_app_or_default(
      p_user_name in ptl_user.user_name%type,
      p_app_code  in ptl_app.app_code%type
   ) return ptl_app.app_code%type;

   -- Name of the user with this e-mail (or user name), null when there is none. For the Add user form.
   function find_user_by_email(p_email in ptl_user.email%type) return ptl_user.full_name%type;

   -- Fix C-1: the access of one user for the page User app access (Ajax, no page reload). Module Admin only.
   -- {"user": user name, "label": "Full name - e-mail (status)", "status": status text, "userApps": [codes],
   --  "adminApps": [codes], "roleApps": ["Name (CODE)"]}; {"user": null} when the user does not exist.
   function get_user_access_json(p_user_name in ptl_user.user_name%type) return clob;

   -- Phase D (D0, D-166): the applications that would have no App Admin after set_user_apps with this admin list:
   -- the user is their only APP_ADMIN today and p_admin_apps leaves them out. ["Name (CODE)", ...]. Module Admin only.
   -- Saving stays allowed for the Module Admin; the page warns before it saves.
   function apps_left_without_admin_json(
      p_user_name  in ptl_user.user_name%type,
      p_admin_apps in varchar2
   ) return clob;

   -- Fix C-1: e-mail lookup of the Add user form (Ajax). {"name": full name or null}. Console users only.
   function find_user_json(p_email in ptl_user.email%type) return clob;

   -- A temporary password that meets the password rules (letters and digits, at least 12 characters)
   function generate_password return varchar2;

   -- Phase 7 step 2b (D-175): copies the users with direct access of the application into the table APP_USERS of
   -- the application's own schema (made by the robot); nothing for an application without one. Every add, remove and
   -- level change of this package copies them too (same transaction). Module Admin or the application's App Admin.
   procedure sync_app_users(p_app_code in ptl_app.app_code%type);
end ptl_access_pkg;
/
