create or replace package body ptl_auth_pkg is

   co_apex_session_ctx constant varchar2(30 char) := 'APEX$SESSION';
   co_apex_app_id_attr constant varchar2(30 char) := 'APP_ID';
   co_module_name constant varchar2(30 char) := 'ptl_auth_pkg';

   co_yes constant varchar2(1 char) := 'Y';
   co_no  constant varchar2(1 char) := 'N';

   -- configuration parameter codes (values live in ptl_config_param)
   co_param_max_failed  constant ptl_config_param.param_code%type := 'MAX_FAILED_LOGINS';
   co_param_lock_min    constant ptl_config_param.param_code%type := 'LOGIN_LOCK_MINUTES';
   co_param_min_length  constant ptl_config_param.param_code%type := 'PASSWORD_MIN_LENGTH';
   co_param_need_letter constant ptl_config_param.param_code%type := 'PASSWORD_REQUIRE_LETTER';
   co_param_need_digit  constant ptl_config_param.param_code%type := 'PASSWORD_REQUIRE_DIGIT';
   co_param_rounds      constant ptl_config_param.param_code%type := 'PASSWORD_HASH_ROUNDS';

   -- technical values of the hash scheme
   co_scheme_sha512_chain constant ptl_user.password_scheme%type := 'SHA512-CHAIN';
   co_hash_algorithm      constant varchar2(10 char) := 'SHA512';
   co_salt_algorithm      constant varchar2(10 char) := 'SHA256';
   co_regex_letter        constant varchar2(20 char) := '[[:alpha:]]';
   co_regex_digit         constant varchar2(20 char) := '[[:digit:]]';
   co_interval_minute     constant varchar2(6 char)  := 'MINUTE';
   -- salt used only to spend the same hashing time when no real salt exists (unknown user); not a secret
   co_dummy_salt          constant varchar2(32 char) := '00112233445566778899AABBCCDDEEFF';
   co_msg_hook_denied     constant varchar2(60 char) := 'Sign-in refused by a company rule.';

   -- one row of ptl_user as far as the login needs it
   type r_login_type is record (
      password_hash   ptl_user.password_hash%type,
      password_salt   ptl_user.password_salt%type,
      password_scheme ptl_user.password_scheme%type,
      password_rounds ptl_user.password_rounds%type,
      is_active       ptl_user.is_active%type,
      is_locked       ptl_user.is_locked%type,
      locked_at       ptl_user.locked_at%type,
      failed_count    ptl_user.failed_login_count%type
   );

   -- -------------------------------------------------------------------------------------------------
   -- private helpers
   -- -------------------------------------------------------------------------------------------------

   -- the context never holds a password
   procedure log_unexpected(
      p_routine in varchar2,
      p_context in varchar2 default null
   ) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name || '.' || p_routine,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_context
      );
   end log_unexpected;

   -- Hash chain: h1 = sha512(salt || password); h(n) = sha512(h(n-1) || salt). Result is hex.
   -- STANDARD_HASH is a SQL function, so every round is a select from dual (D-030).
   function hash_password(
      p_password in varchar2,
      p_salt_hex in varchar2,
      p_rounds   in pls_integer
   ) return varchar2 is
      l_salt raw(64) := hextoraw(p_salt_hex);
      l_hash raw(64);
   begin
      select standard_hash(utl_raw.concat(l_salt, utl_raw.cast_to_raw(p_password)), co_hash_algorithm)
        into l_hash
        from dual;
      for i in 2 .. p_rounds loop
         select standard_hash(utl_raw.concat(l_hash, l_salt), co_hash_algorithm)
           into l_hash
           from dual;
      end loop;
      return rawtohex(l_hash);
   end hash_password;

   -- 32 random-looking bytes as hex. It only has to be unique per user (option A, D-030).
   function new_salt return varchar2 is
      l_seed raw(200);
      l_salt raw(32);
   begin
      l_seed := utl_raw.concat(
                   sys_guid(),
                   utl_raw.cast_to_raw(to_char(dbms_random.value) || to_char(systimestamp, 'FF9HH24MISS'))
                );
      select standard_hash(l_seed, co_salt_algorithm)
        into l_salt
        from dual;
      return rawtohex(l_salt);
   end new_salt;

   procedure check_password_rules(p_password in varchar2) is
      l_min_length pls_integer;
   begin
      l_min_length := ptl_config_pkg.get_number(p_param_code => co_param_min_length);
      if p_password is null or length(p_password) < l_min_length then
         raise_application_error(
            co_err_password_rule_violated,
            'The password must have at least ' || l_min_length || ' characters.'
         );
      end if;
      if ptl_config_pkg.get_text(p_param_code => co_param_need_letter) = co_yes
         and not regexp_like(p_password, co_regex_letter) then
         raise_application_error(co_err_password_rule_violated, 'The password must contain at least one letter.');
      end if;
      if ptl_config_pkg.get_text(p_param_code => co_param_need_digit) = co_yes
         and not regexp_like(p_password, co_regex_digit) then
         raise_application_error(co_err_password_rule_violated, 'The password must contain at least one digit.');
      end if;
   end check_password_rules;

   -- Counts one failed attempt and locks the user at MAX_FAILED_LOGINS. Autonomous (D-031): the count
   -- must survive the rollback of the failed login request. Updates by business key.
   procedure record_failure(
      p_user_name in ptl_user.user_name%type,
      p_max       in pls_integer
   ) is
      pragma autonomous_transaction;
   begin
      update ptl_user u
         set u.failed_login_count = u.failed_login_count + 1,
             u.is_locked          = case when u.failed_login_count + 1 >= p_max then co_yes else u.is_locked end,
             u.locked_at          = case
                                       when u.failed_login_count + 1 >= p_max and u.is_locked = co_no
                                          then systimestamp
                                       else u.locked_at
                                    end
       where u.user_name = p_user_name;
      commit;
   exception
      when others then
         rollback;
         log_unexpected(p_routine => 'record_failure', p_context => p_user_name);
         raise;
   end record_failure;

   -- Back to a clean state after a good login or after an expired lock. Autonomous for the same reason
   -- as record_failure: no row of ptl_user may be held by the calling transaction.
   procedure reset_counter(p_user_name in ptl_user.user_name%type) is
      pragma autonomous_transaction;
   begin
      update ptl_user u
         set u.failed_login_count = 0,
             u.is_locked          = co_no,
             u.locked_at          = null
       where u.user_name = p_user_name;
      commit;
   exception
      when others then
         rollback;
         log_unexpected(p_routine => 'reset_counter', p_context => p_user_name);
         raise;
   end reset_counter;

   -- -------------------------------------------------------------------------------------------------
   -- public routines
   -- -------------------------------------------------------------------------------------------------

   function authenticate(
      p_username in varchar2,
      p_password in varchar2
   ) return boolean is
      l_user_name  ptl_user.user_name%type := upper(trim(p_username));
      l_row        r_login_type;
      l_found      boolean := true;
      l_eligible   boolean;
      l_rounds     pls_integer;
      l_salt       varchar2(64 char);
      l_calculated varchar2(256 char);
      l_max_failed pls_integer;
      l_lock_min   pls_integer;
      l_hook_message varchar2(400 char);
   begin
      begin
         select u.password_hash,
                u.password_salt,
                u.password_scheme,
                u.password_rounds,
                u.is_active,
                u.is_locked,
                u.locked_at,
                u.failed_login_count
           into l_row
           from ptl_user u
          where u.user_name = l_user_name;
      exception
         when no_data_found then
            l_found := false;
      end;

      l_max_failed := ptl_config_pkg.get_number(p_param_code => co_param_max_failed);
      l_lock_min   := ptl_config_pkg.get_number(p_param_code => co_param_lock_min);

      -- a lock older than LOGIN_LOCK_MINUTES is released first (D-034)
      if l_found and l_row.is_locked = co_yes
         and l_row.locked_at <= systimestamp - numtodsinterval(l_lock_min, co_interval_minute) then
         reset_counter(p_user_name => l_user_name);
         l_row.is_locked    := co_no;
         l_row.failed_count := 0;
      end if;

      l_eligible := l_found
                    and l_row.is_active = co_yes
                    and l_row.is_locked = co_no
                    and l_row.password_hash is not null
                    and l_row.password_scheme = co_scheme_sha512_chain;

      -- every case does the same hashing work, so the time does not tell which case it was
      if l_found and l_row.password_hash is not null then
         l_salt   := l_row.password_salt;
         l_rounds := l_row.password_rounds;
      else
         l_salt   := co_dummy_salt;
         l_rounds := ptl_config_pkg.get_number(p_param_code => co_param_rounds);
      end if;
      l_calculated := hash_password(
                         p_password => coalesce(p_password, co_dummy_salt),
                         p_salt_hex => l_salt,
                         p_rounds   => l_rounds
                      );

      if l_eligible and p_password is not null and l_calculated = l_row.password_hash then
         if l_row.failed_count > 0 or l_row.is_locked = co_yes then
            reset_counter(p_user_name => l_user_name);
         end if;
         -- a sign-in in an APEX session that already exists (Back button to a sign-in page) keeps the session id: the
         -- cached authorization results of the earlier user must not carry over to this user (DEF-03b-01)
         if sys_context(co_apex_session_ctx, co_apex_app_id_attr) is not null then
            apex_util.reset_authorizations;
         end if;
         -- client hook POST_AUTH (module-v2 PART C1, D-152): may deny a sign-in whose password matched; it never counts
         -- as a failed password. Nothing happens when HOOKS_ENABLED is off or no POST_AUTH hook is enabled.
         if ptl_hook_pkg.post_auth_denied(p_user_name => l_user_name, p_message => l_hook_message) = co_yes then
            apex_util.set_custom_auth_status(p_status => coalesce(l_hook_message, co_msg_hook_denied));
            return false;
         end if;
         return true;
      end if;

      if l_eligible then
         record_failure(p_user_name => l_user_name, p_max => l_max_failed);
      end if;
      return false;
   exception
      when others then
         log_unexpected(p_routine => 'authenticate', p_context => l_user_name);
         raise;
   end authenticate;

   procedure set_password(
      p_username     in ptl_user.user_name%type,
      p_new_password in varchar2
   ) is
      l_user_name ptl_user.user_name%type := upper(trim(p_username));
      l_salt      varchar2(64 char);
      l_hash      varchar2(256 char);
      l_rounds    pls_integer;
   begin
      check_password_rules(p_password => p_new_password);

      l_rounds := ptl_config_pkg.get_number(p_param_code => co_param_rounds);
      l_salt   := new_salt;
      l_hash   := hash_password(p_password => p_new_password, p_salt_hex => l_salt, p_rounds => l_rounds);

      update ptl_user u
         set u.password_hash        = l_hash,
             u.password_salt        = l_salt,
             u.password_scheme      = co_scheme_sha512_chain,
             u.password_rounds      = l_rounds,
             u.password_changed_at  = systimestamp,
             u.must_change_password = co_yes,
             u.failed_login_count   = 0,
             u.is_locked            = co_no,
             u.locked_at            = null
       where u.user_name = l_user_name;

      if sql%rowcount = 0 then
         raise_application_error(co_err_user_not_found, 'User ' || l_user_name || ' not found.');
      end if;
   exception
      when e_password_rule_violated or e_user_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_password', p_context => l_user_name);
         raise;
   end set_password;

   procedure change_password(
      p_username     in ptl_user.user_name%type,
      p_old_password in varchar2,
      p_new_password in varchar2
   ) is
      l_user_name ptl_user.user_name%type := upper(trim(p_username));
      l_salt      varchar2(64 char);
      l_hash      varchar2(256 char);
      l_rounds    pls_integer;
   begin
      -- same checks, lock and failed-attempt counting as a login
      if not authenticate(p_username => l_user_name, p_password => p_old_password) then
         raise_application_error(co_err_wrong_old_password, 'The current password is incorrect.');
      end if;

      check_password_rules(p_password => p_new_password);
      if p_new_password = p_old_password then
         raise_application_error(co_err_same_password, 'The new password must differ from the current one.');
      end if;

      l_rounds := ptl_config_pkg.get_number(p_param_code => co_param_rounds);
      l_salt   := new_salt;
      l_hash   := hash_password(p_password => p_new_password, p_salt_hex => l_salt, p_rounds => l_rounds);

      update ptl_user u
         set u.password_hash        = l_hash,
             u.password_salt        = l_salt,
             u.password_scheme      = co_scheme_sha512_chain,
             u.password_rounds      = l_rounds,
             u.password_changed_at  = systimestamp,
             u.must_change_password = co_no
       where u.user_name = l_user_name;
   exception
      when e_wrong_old_password or e_password_rule_violated or e_same_password then
         raise;
      when others then
         log_unexpected(p_routine => 'change_password', p_context => l_user_name);
         raise;
   end change_password;

   procedure unlock_user(p_username in ptl_user.user_name%type) is
      l_user_name ptl_user.user_name%type := upper(trim(p_username));
   begin
      update ptl_user u
         set u.failed_login_count = 0,
             u.is_locked          = co_no,
             u.locked_at          = null
       where u.user_name = l_user_name;

      if sql%rowcount = 0 then
         raise_application_error(co_err_user_not_found, 'User ' || l_user_name || ' not found.');
      end if;
   exception
      when e_user_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'unlock_user', p_context => l_user_name);
         raise;
   end unlock_user;

   function get_password_rules_text return varchar2 is
      l_text varchar2(500 char);
   begin
      l_text := 'At least ' || ptl_config_pkg.get_number(p_param_code => co_param_min_length) || ' characters';
      if ptl_config_pkg.get_text(p_param_code => co_param_need_letter) = co_yes then
         l_text := l_text || ', one letter';
      end if;
      if ptl_config_pkg.get_text(p_param_code => co_param_need_digit) = co_yes then
         l_text := l_text || ', one digit';
      end if;
      return l_text || '. It must differ from the current password.';
   exception
      when others then
         log_unexpected(p_routine => 'get_password_rules_text');
         raise;
   end get_password_rules_text;

   function needs_password_change(p_username in ptl_user.user_name%type) return varchar2 is
      l_result varchar2(1 char);
   begin
      select case
                when exists (
                   select null
                     from ptl_user u
                    where u.user_name = upper(trim(p_username))
                      and u.must_change_password = co_yes
                ) then co_yes
                else co_no
             end
        into l_result
        from dual;
      return l_result;
   exception
      when others then
         log_unexpected(p_routine => 'needs_password_change', p_context => p_username);
         raise;
   end needs_password_change;

   function is_active_user(p_username in ptl_user.user_name%type) return varchar2 is
   begin
      return ptl_portal_pkg.is_active_user(p_user_name => p_username);
   end is_active_user;

end ptl_auth_pkg;
/
