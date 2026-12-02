create or replace package dcm_auth_pkg is
   -- =================================================================================================
   -- Custom login against dcm_user (D-020).
   --    authenticate     : function of the APEX custom authentication scheme.
   --    set_password     : administrator or script sets a password; the user must change it at first login.
   --    change_password  : the user changes the own password.
   --    unlock_user      : administrator removes a lock without changing the password.
   -- Hashing is option A (D-030): per-user salt and chained SHA-512 with STANDARD_HASH, rounds from
   -- PASSWORD_HASH_ROUNDS and stored per user, so users can be moved to PBKDF2 later (option B).
   -- The password is never logged, stored or returned. The caller controls the transaction; nothing here
   -- commits except the failed-login counter and the lock, which use a private autonomous transaction (D-031).
   -- Caution: because of that autonomous transaction, authenticate and change_password must run in a
   -- transaction that has not yet changed the same dcm_user row (otherwise the two transactions wait for
   -- each other and Oracle raises ORA-00060).
   -- =================================================================================================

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
   -- (unknown, inactive, locked, no password, wrong password) returns false after the same hashing work and
   -- without telling which one it was. A wrong password counts as a failed attempt; a lock older than
   -- LOGIN_LOCK_MINUTES is released first. Parameters are named as APEX expects for a custom scheme.
   function authenticate(
      p_username in varchar2,
      p_password in varchar2
   ) return boolean;

   -- Administrator reset. Checks the password rules, makes a new salt and hash, sets must_change_password to Y,
   -- clears the failed count and the lock. Raises e_user_not_found and e_password_rule_violated.
   procedure set_password(
      p_username     in dcm_user.user_name%type,
      p_new_password in varchar2
   );

   -- The user changes the own password. The old password is checked like at login (a wrong one counts as a
   -- failed attempt and raises e_wrong_old_password). Then the rules (e_password_rule_violated) and that the
   -- new password differs from the old one (e_same_password). Sets must_change_password to N.
   procedure change_password(
      p_username     in dcm_user.user_name%type,
      p_old_password in varchar2,
      p_new_password in varchar2
   );

   -- Sets is_locked to N, the failed count to 0 and locked_at to null; the password is unchanged.
   procedure unlock_user(p_username in dcm_user.user_name%type);

   -- The password rules as one sentence for the change-password page, built from the PASSWORD_* parameters.
   function get_password_rules_text return varchar2;

   -- Y when the user must set an own password before anything else (must_change_password = Y), else N.
   function needs_password_change(p_username in dcm_user.user_name%type) return varchar2;

   -- Y for an active user, else N. Delegates to dcm_portal_pkg.is_active_user.
   function is_active_user(p_username in dcm_user.user_name%type) return varchar2;

end dcm_auth_pkg;
/
