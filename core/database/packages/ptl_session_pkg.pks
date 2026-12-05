create or replace package ptl_session_pkg is
   -- =================================================================================================
   -- Identity seam (Phase 03b T31, D-088): the ONE place that says which portal user is signed in.
   -- Business code, views and APEX sources read the user through get_user_name and never directly from
   -- APP_USER. Login only answers "who is this" (own table today; LDAP, Entra, Google, OpenID Connect, SAML,
   -- header or database account later); the identity is mapped to a ptl_user row here, and roles and
   -- application access always come from ptl_ tables.
   -- Nothing here commits.
   -- =================================================================================================

   -- application item that holds the portal user of the session (master application, subscribed everywhere)
   co_item_user_name constant varchar2(30 char) := 'PTL_USER_NAME';

   -- the APEX public user (not signed in)
   co_public_user constant varchar2(30 char) := 'NOBODY';

   co_err_no_session_user constant pls_integer := -20301;

   e_no_session_user exception;
   pragma exception_init(e_no_session_user, -20301);

   -- Maps the identity that the authentication scheme delivered (APP_USER) to the portal user name. With the own-table
   -- login the identity IS the user name, so this returns it in upper case; the mapping of other identities
   -- (e-mail, external id, group claims) is added here without a change in any caller. Null stays null.
   function resolve_login_user(p_login in varchar2) return ptl_user.user_name%type;

   -- The signed-in portal user of the APEX session: the value of the item PTL_USER_NAME (set once per session by the
   -- master computation ptl-user-name); when the item is empty or does not exist in the application, the identity
   -- of the session (sys_context APEX$SESSION / APP_USER, passed through resolve_login_user). Raises
   -- e_no_session_user when there is no APEX session or the session is the public user.
   function get_user_name return ptl_user.user_name%type;

   -- Like get_user_name, but returns null instead of raising when there is no signed-in portal user. Used by the
   -- views, which return no row without a session.
   function find_user_name return ptl_user.user_name%type;

   -- The user to write into audit columns (created_by, updated_by, logged_by) and logs: the signed-in portal user as in
   -- get_user_name; when there is no APEX session (SQLcl, a job, an install script) or the session is the public user, the
   -- database user. Never raises and never logs, so it is safe in triggers and in the error log itself.
   function get_audit_user return varchar2;

   -- Session fixation guard (Phase 03c T03, D-115), called on the sign-in page of every application: at Before Header and
   -- again before the login process. When the current APEX session is already signed in (someone opens the sign-in page
   -- again, goes Back to it, or submits a form that was opened earlier), the session is deleted and the function returns
   -- the URL of the sign-in page of the same application without a session; the CALLER then commits (the deletion is
   -- transactional and a redirect rolls back what is not committed) and redirects, so the next sign-in always starts in a
   -- new public session with a new session id and none of the earlier user's state. Returns null in a public session.
   function end_signed_in_session return varchar2;

   -- Sign-out (Phase 03c T08a, DEF-03c-02, D-125): the URL of the sign-in page of the current application IN the current
   -- session. Every Sign Out entry uses it instead of APEX's logout URL: apex_authentication.logout replaces the browser's
   -- cookie but leaves the session on the server (with workspace session sharing), so the old cookie and the old session id
   -- stayed signed in. On the sign-in page the guard end_signed_in_session deletes the signed-in session (for every
   -- application of the shared session), commits and redirects to a fresh sign-in page.
   function get_sign_out_url return varchar2;
end ptl_session_pkg;
/
