create or replace package ptl_auth_pkg is
   -- =================================================================================================
   -- Custom login against ptl_user (D-020).
   --    authenticate     : function of the APEX custom authentication scheme.
   --    set_password     : administrator or script sets a password; the user must change it at first login.
   --    change_password  : the user changes the own password.
   --    unlock_user      : administrator removes a lock without changing the password.
   --    generate_password: a random password that follows the rules, for temporary passwords.
   -- Hashing (Phase 10A, D-182): PBKDF2-HMAC-SHA512 with DBMS_CRYPTO.MAC and a random salt per user. Algorithm,
   -- iterations, salt and hash are stored per user (password_scheme, password_rounds, password_salt, password_hash).
   -- A hash in the old format (SHA512-CHAIN, D-030) or with other iterations than SECURITY_HASH_ITERATIONS is replaced
   -- at the next successful sign-in. Needs execute on sys.dbms_crypto.
   -- All limits are the Security keys of ptl_env_config (Admin Console > System > Environment settings).
   -- The password is never logged, stored or returned. The caller controls the transaction; nothing here
   -- commits except the failed-login counter and the lock (D-031), the sign-in log and the new hash of a sign-in
   -- (D-182), which use private autonomous transactions.
   -- Caution: because of that autonomous transaction, authenticate and change_password must run in a
   -- transaction that has not yet changed the same ptl_user row (otherwise the two transactions wait for
   -- each other and Oracle raises ORA-00060).
   -- =================================================================================================

   -- the one message of every refused sign-in (D-033); also used for APEX's own login throttle (fix round 1, TP1-07)
   co_msg_signin_failed constant varchar2(100 char) := 'Invalid username or password.';

   co_err_password_rule_violated constant pls_integer := -20301;
   co_err_user_not_found         constant pls_integer := -20302;
   co_err_wrong_old_password     constant pls_integer := -20303;
   co_err_same_password          constant pls_integer := -20304;

   e_password_rule_violated exception;
   pragma exception_init(e_password_rule_violated, -20301);
   e_user_not_found exception;
   pragma exception_init(e_user_not_found, -20302);
   e_wrong_old_password exception;
   pragma exception_init(e_wrong_old_password, -20303);
   e_same_password exception;
   pragma exception_init(e_same_password, -20304);

   -- True only for an active, unlocked user with a password set and the right password. Every other case
   -- (unknown, inactive, locked, no password, wrong password, demo user in PROD) returns false after about the same
   -- hashing work and without telling which one it was; the sign-in log (ptl_signin_log) says it to the administrator.
   -- A wrong password counts as a failed attempt; a lock older than SECURITY_LOCK_MINUTES is released first.
   -- Parameters are named as APEX expects for a custom scheme.
   function authenticate(
      p_username in varchar2,
      p_password in varchar2
   ) return boolean;

   -- Administrator reset. Checks the password rules, makes a new salt and hash, sets must_change_password to Y,
   -- clears the failed count and the lock. Raises e_user_not_found and e_password_rule_violated.
   -- The sign-in of the login pages (fix round 1, TP1-07): apex_authentication.login with the authentication scheme of the
   -- application. When APEX refuses the attempt before the scheme calls authenticate (APEX's own login throttle after
   -- failed attempts), the attempt is written to the sign-in log with result THROTTLED. The message the user sees is the
   -- generic one (application text messages APEX.AUTHENTICATION.LOGIN_THROTTLE.*).
   procedure login(
      p_username in varchar2,
      p_password in varchar2
   );

   procedure set_password(
      p_username     in ptl_user.user_name%type,
      p_new_password in varchar2
   );

   -- The user changes the own password. The old password is checked like at login (a wrong one counts as a
   -- failed attempt and raises e_wrong_old_password). Then the rules (e_password_rule_violated) and that the
   -- new password differs from the old one (e_same_password). Sets must_change_password to N.
   procedure change_password(
      p_username     in ptl_user.user_name%type,
      p_old_password in varchar2,
      p_new_password in varchar2
   );

   -- Sets is_locked to N, the failed count to 0 and locked_at to null; the password is unchanged.
   procedure unlock_user(p_username in ptl_user.user_name%type);

   -- The password rules as text for every page with a new password, built from the Security keys.
   function get_password_rules_text return varchar2;

   -- A random password that follows the length and character rules (Generate password of the Admin Console).
   function generate_password return varchar2;

   -- Y when the user must set an own password before anything else: must_change_password = Y, or the password is older
   -- than SECURITY_PASSWORD_EXPIRY_DAYS. Else N.
   function needs_password_change(p_username in ptl_user.user_name%type) return varchar2;

   -- Y for an active user, else N. Delegates to ptl_portal_pkg.is_active_user.
   function is_active_user(p_username in ptl_user.user_name%type) return varchar2;

end ptl_auth_pkg;
/
