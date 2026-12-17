create or replace package ptl_hook_pkg is
   -- =================================================================================================
   -- ptl_hook_pkg - client hooks (Phase 03c T17, moved to the Admin Console by D-127; module-v1 STEP 5, D-151).
   -- A hook is a client procedure with the fixed signature
   --    procedure <name>(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob,
   --                     p_result_json out clob)
   -- registered in ptl_hook for a hook point of ptl_hook_point. Rules (CLAUDE.md 5.1):
   --   - the package prefix must be listed in CLIENT_PREFIXES; ptl_ is never allowed; the name passes
   --     dbms_assert.qualified_sql_name and must exist in the current schema with exactly that signature;
   --   - dynamic SQL only here, with bind variables, inside a savepoint; an error is rolled back to the savepoint,
   --     logged (ptl_log_pkg), counted, and after HOOK_MAX_FAILURES failures in a row the hook is switched off;
   --   - fail open: a failing hook never breaks the core flow, except POST_AUTH with on_error DENY_ON_ERROR;
   --   - nothing runs when the feature HOOKS_ENABLED is off. No commit.
   -- =================================================================================================
   co_point_post_auth         constant ptl_hook_point.hook_point_code%type := 'POST_AUTH';
   co_point_before_menu_build constant ptl_hook_point.hook_point_code%type := 'BEFORE_MENU_BUILD';
   co_point_after_page_visit  constant ptl_hook_point.hook_point_code%type := 'AFTER_PAGE_VISIT';
   co_point_greeting_data     constant ptl_hook_point.hook_point_code%type := 'GREETING_DATA';
   co_on_error_continue       constant ptl_hook.on_error_code%type := 'CONTINUE';
   co_on_error_deny           constant ptl_hook.on_error_code%type := 'DENY_ON_ERROR';

   -- null when the procedure may be registered and called; otherwise the reason in plain words
   function validate_procedure(p_procedure_name in ptl_hook.procedure_name%type) return varchar2;

   -- runs every enabled hook of the point in run_seq order; returns a JSON array of the results (objects returned by
   -- the hooks; an invalid result is logged and left out). p_denied = 'Y' when a POST_AUTH hook denied the sign-in
   -- ({"deny":true}) or failed with DENY_ON_ERROR; p_message is the hook's "message" then.
   function run(
      p_hook_point_code in ptl_hook_point.hook_point_code%type,
      p_user_name       in varchar2,
      p_context_json    in clob,
      p_denied          out varchar2,
      p_message         out varchar2
   ) return clob;

   -- fire and forget (the result is ignored), for AFTER_PAGE_VISIT
   procedure run(
      p_hook_point_code in ptl_hook_point.hook_point_code%type,
      p_user_name       in varchar2,
      p_context_json    in clob
   );

   -- Admin Console test call: runs one hook once inside a savepoint that is always rolled back (its own changes are
   -- undone); no failure counter. Returns the result JSON or the error text.
   function test_call(
      p_hook_point_code in ptl_hook_point.hook_point_code%type,
      p_procedure_name  in ptl_hook.procedure_name%type
   ) return varchar2;

   -- ------------------------------------------------------------- calls from the core flows (module-v2 PART C1)
   -- Each one does nothing when HOOKS_ENABLED is off or no enabled hook is registered for its point (the core result is
   -- then exactly the result without hooks). Context JSON is built here with json_object (escaped); results are checked.

   -- POST_AUTH, from ptl_auth_pkg.authenticate after the password matched: 'Y' when a hook denied the sign-in
   -- (result {"deny":true,"message":"..."}) or failed with DENY_ON_ERROR; p_message is the hook's message (may be null)
   function post_auth_denied(
      p_user_name in varchar2,
      p_message   out varchar2
   ) return varchar2;

   -- BEFORE_MENU_BUILD, from the application process PTL_MENU_HOOK (before header, every page) and the menu search Ajax
   -- callback: runs the hooks once and keeps the menus they hide (result {"hideMenus":["APP_CODE/MENU_CODE", ...]}) for
   -- the user; a hook can only hide a menu the user may see, never add one. p_app_code null = the portal (all apps).
   procedure prepare_menu_filter(
      p_user_name in varchar2,
      p_app_code  in varchar2 default null
   );

   -- 'Y' when a BEFORE_MENU_BUILD hook hid the menu for this user in the last co_filter_seconds (prepared above);
   -- otherwise 'N'. Reads only the package cache (no DML, no hook call): safe inside a SQL query.
   function is_menu_hidden(
      p_user_name in varchar2,
      p_app_code  in varchar2,
      p_menu_code in varchar2
   ) return varchar2;

   -- GREETING_DATA, from ptl_portal_ui_pkg.get_greeting_html: at most co_max_figures figures as a JSON array
   -- [{"label":"...","value":"..."}] (hook result {"figures":[...]}; label at most 40, value at most 20 characters; the
   -- caller escapes them). '[]' when nothing applies.
   function get_greeting_figures(p_user_name in varchar2) return clob;

   -- AFTER_PAGE_VISIT, from ptl_portal_pkg.record_page_visit after the visit row is written (result ignored)
   procedure after_page_visit(
      p_user_name  in varchar2,
      p_app_code   in varchar2,
      p_page_alias in varchar2,
      p_page_title in varchar2
   );

   co_filter_seconds constant pls_integer := 10;
   co_max_figures    constant pls_integer := 3;

   -- check C-08: one line per enabled hook that is not valid ("<point> <procedure>: <reason>"); empty = PASS
   function check_enabled_hooks return sys.odcivarchar2list;
end ptl_hook_pkg;
/
