create or replace package body ptl_auth_pkg is

   co_apex_session_ctx constant varchar2(30 char) := 'APEX$SESSION';
   co_apex_app_id_attr constant varchar2(30 char) := 'APP_ID';
   co_apex_app_alias   constant varchar2(30 char) := 'APP_ALIAS';
   co_module_name constant varchar2(30 char) := 'ptl_auth_pkg';

   co_yes constant varchar2(1 char) := 'Y';
   co_no  constant varchar2(1 char) := 'N';

   -- hash formats (password_scheme); the iterations are stored per user in password_rounds
   co_scheme_pbkdf2       constant ptl_user.password_scheme%type := 'PBKDF2-SHA512';
   co_scheme_sha512_chain constant ptl_user.password_scheme%type := 'SHA512-CHAIN';   -- before Phase 10A, only verified
   co_hash_algorithm      constant varchar2(10 char) := 'SHA512';
   co_salt_bytes          constant pls_integer := 16;
   co_block_one           constant raw(4) := hextoraw('00000001');   -- PBKDF2 block number; one block = 64 bytes
   -- one round of the old chain takes about as long as this many PBKDF2 iterations (measured 2026-12-16)
   co_chain_round_cost    constant number := 1.4;
   -- salt used only to spend the same hashing time when no real salt exists (unknown user); not a secret
   co_dummy_salt          constant varchar2(32 char) := '00112233445566778899AABBCCDDEEFF';
   co_interval_minute     constant varchar2(6 char)  := 'MINUTE';
   co_interval_day        constant varchar2(3 char)  := 'DAY';
   co_msg_hook_denied     constant varchar2(60 char) := 'Sign-in refused by a company rule.';

   -- character classes of SECURITY_PASSWORD_CLASSES
   co_class_letter  constant varchar2(10 char) := 'LETTER';
   co_class_upper   constant varchar2(10 char) := 'UPPER';
   co_class_lower   constant varchar2(10 char) := 'LOWER';
   co_class_digit   constant varchar2(10 char) := 'DIGIT';
   co_class_special constant varchar2(10 char) := 'SPECIAL';
   co_class_sep     constant varchar2(1 char) := ',';
   co_min_name_part constant pls_integer := 3;   -- shorter (parts of) user names are not searched in a password
   -- generated passwords: without the characters that are easy to mix up (I, l, O, 0, 1) or that scripts quote
   co_gen_upper     constant varchar2(30 char) := 'ABCDEFGHJKLMNPQRSTUVWXYZ';
   co_gen_lower     constant varchar2(30 char) := 'abcdefghijkmnopqrstuvwxyz';
   co_gen_digits    constant varchar2(10 char) := '23456789';
   co_gen_special   constant varchar2(10 char) := '#%+-=?@';
   co_gen_length    constant pls_integer := 12;

   -- result codes of ptl_signin_log
   co_res_ok           constant ptl_signin_log.result_code%type := 'OK';
   co_res_expired      constant ptl_signin_log.result_code%type := 'EXPIRED';
   co_res_wrong        constant ptl_signin_log.result_code%type := 'WRONG_PASSWORD';
   co_res_locked       constant ptl_signin_log.result_code%type := 'LOCKED';
   co_res_unknown      constant ptl_signin_log.result_code%type := 'UNKNOWN_USER';
   co_res_demo         constant ptl_signin_log.result_code%type := 'DEMO_BLOCKED';
   co_res_inactive     constant ptl_signin_log.result_code%type := 'INACTIVE';
   co_res_no_password  constant ptl_signin_log.result_code%type := 'NO_PASSWORD';
   co_res_rule         constant ptl_signin_log.result_code%type := 'RULE_DENIED';
   -- fix round 1 (TP1-07): APEX's own login throttle refused the attempt before authenticate was called
   co_res_throttled    constant ptl_signin_log.result_code%type := 'THROTTLED';

   -- set by authenticate, read by login: did APEX call the authentication function in this request (TP1-07)
   g_checked boolean := false;

   -- one row of ptl_user as far as the login needs it
   type r_login_type is record (
      password_hash   ptl_user.password_hash%type,
      password_salt   ptl_user.password_salt%type,
      password_scheme ptl_user.password_scheme%type,
      password_rounds ptl_user.password_rounds%type,
      changed_at      ptl_user.password_changed_at%type,
      is_active       ptl_user.is_active%type,
      is_locked       ptl_user.is_locked%type,
      locked_at       ptl_user.locked_at%type,
      failed_count    ptl_user.failed_login_count%type,
      is_demo         ptl_user.is_demo%type
   );

   -- a hash with everything that is needed to check it
   type r_hash_type is record (
      password_hash   ptl_user.password_hash%type,
      password_salt   ptl_user.password_salt%type,
      password_scheme ptl_user.password_scheme%type,
      password_rounds ptl_user.password_rounds%type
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

   -- The format before Phase 10A: h1 = sha512(salt || password); h(n) = sha512(h(n-1) || salt). Result is hex.
   -- STANDARD_HASH is a SQL function, so every round is a select from dual (D-030).
   function hash_sha512_chain(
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
   end hash_sha512_chain;

   -- PBKDF2-HMAC-SHA512 (RFC 8018), one block of 64 bytes. Result is hex.
   function hash_pbkdf2(
      p_password in varchar2,
      p_salt_hex in varchar2,
      p_rounds   in pls_integer
   ) return varchar2 is
      l_key  raw(2000) := utl_raw.cast_to_raw(p_password);
      l_u    raw(64);
      l_hash raw(64);
   begin
      l_u := dbms_crypto.mac(
                src => utl_raw.concat(hextoraw(p_salt_hex), co_block_one),
                typ => dbms_crypto.hmac_sh512,
                key => l_key
             );
      l_hash := l_u;
      for i in 2 .. p_rounds loop
         l_u    := dbms_crypto.mac(src => l_u, typ => dbms_crypto.hmac_sh512, key => l_key);
         l_hash := utl_raw.bit_xor(l_hash, l_u);
      end loop;
      return rawtohex(l_hash);
   end hash_pbkdf2;

   function current_iterations return pls_integer is
   begin
      return ptl_env_pkg.get_number(ptl_env_pkg.co_sec_hash_iterations);
   end current_iterations;

   -- a new hash in the current format, with a new random salt
   function new_hash(p_password in varchar2) return r_hash_type is
      l_new r_hash_type;
   begin
      l_new.password_scheme := co_scheme_pbkdf2;
      l_new.password_rounds := current_iterations;
      l_new.password_salt   := rawtohex(dbms_crypto.randombytes(co_salt_bytes));
      l_new.password_hash   := hash_pbkdf2(
                                  p_password => p_password,
                                  p_salt_hex => l_new.password_salt,
                                  p_rounds   => l_new.password_rounds
                               );
      return l_new;
   end new_hash;

   -- true when p_password gives the stored hash, whatever format it has; false for an unknown format
   function matches(
      p_password in varchar2,
      p_stored   in r_hash_type
   ) return boolean is
   begin
      return coalesce(
                case p_stored.password_scheme
                   when co_scheme_pbkdf2 then
                      hash_pbkdf2(p_password, p_stored.password_salt, p_stored.password_rounds)
                   when co_scheme_sha512_chain then
                      hash_sha512_chain(p_password, p_stored.password_salt, p_stored.password_rounds)
                end = p_stored.password_hash,
                false
             );
   end matches;

   -- spends the time of p_iterations iterations, so that a refused attempt does not answer faster
   procedure burn(p_iterations in number) is
      l_unused varchar2(256 char);
   begin
      if p_iterations >= 1 then
         l_unused := hash_pbkdf2(co_dummy_salt, co_dummy_salt, trunc(p_iterations));
      end if;
   end burn;

   function has_class(p_class in varchar2) return boolean is
   begin
      return instr(co_class_sep || ptl_env_pkg.get(ptl_env_pkg.co_sec_classes) || co_class_sep,
                   co_class_sep || p_class || co_class_sep) > 0;
   end has_class;

   procedure check_class(
      p_password in varchar2,
      p_class    in varchar2,
      p_regex    in varchar2,
      p_text     in varchar2
   ) is
   begin
      if has_class(p_class) and not regexp_like(p_password, p_regex) then
         raise_application_error(
            co_err_password_rule_violated,
            'The password must contain at least one ' || p_text || '.'
         );
      end if;
   end check_class;

   -- length, characters and user name; the last passwords are checked by check_history
   procedure check_password_rules(
      p_user_name in ptl_user.user_name%type,
      p_password  in varchar2
   ) is
      l_min_length pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_sec_min_length);
      l_password   varchar2(4000 char) := upper(p_password);
      l_local_part ptl_user.user_name%type := regexp_substr(p_user_name, '^[^@]+');
   begin
      if p_password is null or length(p_password) < l_min_length then
         raise_application_error(
            co_err_password_rule_violated,
            'The password must have at least ' || l_min_length || ' characters.'
         );
      end if;
      check_class(p_password, co_class_letter, '[[:alpha:]]', 'letter');
      check_class(p_password, co_class_upper, '[[:upper:]]', 'capital letter');
      check_class(p_password, co_class_lower, '[[:lower:]]', 'small letter');
      check_class(p_password, co_class_digit, '[[:digit:]]', 'digit');
      check_class(p_password, co_class_special, '[[:punct:]]', 'special character');
      -- the whole user name, and for an e-mail address also the part before the @
      if length(l_local_part) >= co_min_name_part and instr(l_password, l_local_part) > 0 then
         raise_application_error(co_err_password_rule_violated, 'The password must not contain the user name.');
      end if;
   end check_password_rules;

   -- Refuses one of the last SECURITY_PASSWORD_HISTORY passwords; the current one counts as the first of them.
   procedure check_history(
      p_user_name in ptl_user.user_name%type,
      p_password  in varchar2
   ) is
      l_keep   pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_sec_history);
      l_stored r_hash_type;
   begin
      if l_keep = 0 then
         return;
      end if;
      for r in (
         select h.password_hash,
                h.password_salt,
                h.password_scheme,
                h.password_rounds
           from (
                   select u.password_hash, u.password_salt, u.password_scheme, u.password_rounds,
                          0 as age_group, u.password_changed_at as replaced_at, 0 as history_seq
                     from ptl_user u
                    where u.user_name = p_user_name
                      and u.password_hash is not null
                   union all
                   select ph.password_hash, ph.password_salt, ph.password_scheme, ph.password_rounds,
                          1, ph.replaced_at, ph.id
                     from ptl_user_password_history ph
                     join ptl_user u
                       on u.id = ph.user_id
                    where u.user_name = p_user_name
                ) h
          order by h.age_group, h.replaced_at desc, h.history_seq desc
          fetch first l_keep rows only
      ) loop
         l_stored.password_hash   := r.password_hash;
         l_stored.password_salt   := r.password_salt;
         l_stored.password_scheme := r.password_scheme;
         l_stored.password_rounds := r.password_rounds;
         if matches(p_password => p_password, p_stored => l_stored) then
            raise_application_error(
               co_err_password_rule_violated,
               case when l_keep = 1 then 'The new password must differ from the current one.'
                    else 'The password must not be one of the last ' || l_keep || ' passwords.' end
            );
         end if;
      end loop;
   end check_history;

   -- Keeps the current hash as an earlier password before it is replaced, and only as many as the rule needs.
   procedure archive_password(p_user_name in ptl_user.user_name%type) is
      l_keep pls_integer := greatest(ptl_env_pkg.get_number(ptl_env_pkg.co_sec_history) - 1, 0);
   begin
      if l_keep > 0 then
         insert into ptl_user_password_history (
            user_id, password_hash, password_salt, password_scheme, password_rounds
         )
         select u.id, u.password_hash, u.password_salt, u.password_scheme, u.password_rounds
           from ptl_user u
          where u.user_name = p_user_name
            and u.password_hash is not null;
      end if;
      delete from ptl_user_password_history ph
       where ph.user_id = (select u.id from ptl_user u where u.user_name = p_user_name)
         and ph.id not in (
                select k.id
                  from ptl_user_password_history k
                 where k.user_id = (select u.id from ptl_user u where u.user_name = p_user_name)
                 order by k.replaced_at desc, k.id desc
                 fetch first l_keep rows only
             );
   end archive_password;

   -- Stores a new password. p_reset Y: by an administrator (must be changed at the next sign-in, lock removed).
   procedure store_password(
      p_user_name in ptl_user.user_name%type,
      p_password  in varchar2,
      p_reset     in varchar2
   ) is
      l_new r_hash_type := new_hash(p_password);
   begin
      archive_password(p_user_name);
      update ptl_user u
         set u.password_hash        = l_new.password_hash,
             u.password_salt        = l_new.password_salt,
             u.password_scheme      = l_new.password_scheme,
             u.password_rounds      = l_new.password_rounds,
             u.password_changed_at  = systimestamp,
             u.must_change_password = p_reset,
             u.failed_login_count   = case when p_reset = co_yes then 0 else u.failed_login_count end,
             u.is_locked            = case when p_reset = co_yes then co_no else u.is_locked end,
             u.locked_at            = case when p_reset = co_yes then null else u.locked_at end
       where u.user_name = p_user_name;
   end store_password;

   -- Counts one failed attempt and locks the user at SECURITY_MAX_FAILED_LOGINS. Autonomous (D-031): the count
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

   -- Replaces a hash in an older format after the password proved right (D-182). Autonomous like reset_counter. Only
   -- while the stored hash is still the one that was checked. A failure is logged and never stops the sign-in: the old
   -- hash stays valid and the next sign-in tries again. password_changed_at stays: it is the same password.
   procedure upgrade_hash(
      p_user_name in ptl_user.user_name%type,
      p_password  in varchar2,
      p_old_hash  in ptl_user.password_hash%type
   ) is
      pragma autonomous_transaction;
      l_new r_hash_type;
   begin
      l_new := new_hash(p_password);
      update ptl_user u
         set u.password_hash   = l_new.password_hash,
             u.password_salt   = l_new.password_salt,
             u.password_scheme = l_new.password_scheme,
             u.password_rounds = l_new.password_rounds
       where u.user_name = p_user_name
         and u.password_hash = p_old_hash;
      commit;
   exception
      when others then
         rollback;
         log_unexpected(p_routine => 'upgrade_hash', p_context => p_user_name);
   end upgrade_hash;

   -- a header of the web request; null outside a web request
   function cgi(p_name in varchar2) return varchar2 is
   begin
      return owa_util.get_cgi_env(p_name);
   exception
      when value_error then
         return null; -- no web request (SQLcl, tests): there is no CGI environment
   end cgi;

   -- A small purge of old rows of the sign-in log (no scheduler job), in its own autonomous transaction after the row of
   -- the attempt is committed (fix round 1, TP1-02). On the HIGH and MEDIUM services of an Autonomous Database the delete
   -- may run in parallel, and a table changed in parallel can not be changed again in the same transaction (ORA-12839,
   -- the family of fix 7B-2): the statement runs serially and alone. A failure is logged and never decides a sign-in.
   procedure purge_signin_log is
      pragma autonomous_transaction;
      l_days pls_integer;
      l_rows pls_integer;
   begin
      l_days := ptl_env_pkg.get_number(ptl_env_pkg.co_sec_signin_log_days);
      l_rows := ptl_env_pkg.get_number(ptl_env_pkg.co_sec_signin_purge_rows);
      delete /*+ disable_parallel_dml no_parallel(l) */ from ptl_signin_log l
       where l.attempted_at < systimestamp - numtodsinterval(l_days, co_interval_day)
         and rownum <= l_rows;
      commit;
   exception
      when others then
         rollback;
         log_unexpected(p_routine => 'purge_signin_log');
   end purge_signin_log;

   -- One row of the sign-in log. Autonomous: the row of a refused attempt must survive its rollback. The row is committed
   -- before the purge, so a failing purge never takes it away (TP1-02). A failure is logged in ptl_error_log and never
   -- decides a sign-in.
   procedure log_signin(
      p_user_name_typed in varchar2,
      p_result_code     in ptl_signin_log.result_code%type
   ) is
      pragma autonomous_transaction;
      l_forwarded varchar2(4000 char);
      l_client_ip varchar2(4000 char);
      l_agent     varchar2(4000 char);
      l_alias     varchar2(4000 char);
   begin
      l_forwarded := coalesce(cgi('X-Forwarded-For'), cgi('HTTP_X_FORWARDED_FOR'));
      l_client_ip := coalesce(trim(regexp_substr(l_forwarded, '[^,]+')), cgi('REMOTE_ADDR'));
      l_agent     := cgi('HTTP_USER_AGENT');
      l_alias     := v(co_apex_app_alias);
      insert /*+ disable_parallel_dml no_parallel */ into ptl_signin_log (
         user_name_typed, result_code, client_ip, forwarded_for, user_agent, app_alias
      ) values (
         substr(p_user_name_typed, 1, 255),
         p_result_code,
         substr(l_client_ip, 1, 64),
         substr(l_forwarded, 1, 500),
         substr(l_agent, 1, 500),
         substr(l_alias, 1, 255)
      );
      commit;
      purge_signin_log;
   exception
      when others then
         rollback;
         log_unexpected(p_routine => 'log_signin', p_context => p_result_code);
   end log_signin;

   function is_demo_user(
      p_user_name in ptl_user.user_name%type,
      p_is_demo   in ptl_user.is_demo%type
   ) return boolean is
      l_prefix varchar2(60 char) := ptl_env_pkg.get(ptl_env_pkg.co_sec_demo_prefix);
   begin
      return p_is_demo = co_yes
             or (l_prefix <> ptl_env_pkg.co_none and substr(p_user_name, 1, length(l_prefix)) = l_prefix);
   end is_demo_user;

   function is_expired(p_changed_at in ptl_user.password_changed_at%type) return boolean is
      l_days pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_sec_expiry_days);
   begin
      return l_days > 0 and p_changed_at < systimestamp - numtodsinterval(l_days, co_interval_day);
   end is_expired;

   -- The check behind authenticate and change_password. p_result_code is for the sign-in log only.
   function check_login(
      p_username    in varchar2,
      p_password    in varchar2,
      p_result_code out nocopy varchar2
   ) return boolean is
      l_user_name    ptl_user.user_name%type := substr(upper(trim(p_username)), 1, 255);
      l_row          r_login_type;
      l_stored       r_hash_type;
      l_found        boolean := true;
      l_matches      boolean := false;
      l_iterations   pls_integer := current_iterations;
      l_max_failed   pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_sec_max_failed);
      l_lock_min     pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_sec_lock_minutes);
      l_hook_message varchar2(400 char);
   begin
      begin
         select u.password_hash,
                u.password_salt,
                u.password_scheme,
                u.password_rounds,
                u.password_changed_at,
                u.is_active,
                u.is_locked,
                u.locked_at,
                u.failed_login_count,
                u.is_demo
           into l_row
           from ptl_user u
          where u.user_name = l_user_name;
      exception
         when no_data_found then
            l_found := false;
      end;

      -- a lock older than SECURITY_LOCK_MINUTES is released first (D-034)
      if l_found and l_row.is_locked = co_yes
         and l_row.locked_at <= systimestamp - numtodsinterval(l_lock_min, co_interval_minute) then
         reset_counter(p_user_name => l_user_name);
         l_row.is_locked    := co_no;
         l_row.failed_count := 0;
      end if;

      -- every case does about the same hashing work, so the time does not tell which case it was
      if l_found and l_row.password_hash is not null and p_password is not null then
         l_stored.password_hash   := l_row.password_hash;
         l_stored.password_salt   := l_row.password_salt;
         l_stored.password_scheme := l_row.password_scheme;
         l_stored.password_rounds := l_row.password_rounds;
         l_matches := matches(p_password => p_password, p_stored => l_stored);
         if not l_matches then
            burn(l_iterations
                 - l_row.password_rounds
                   * case when l_row.password_scheme = co_scheme_sha512_chain then co_chain_round_cost else 1 end);
         end if;
      else
         burn(l_iterations);
      end if;

      p_result_code :=
         case
            when not l_found then co_res_unknown
            when l_row.is_active <> co_yes then co_res_inactive
            when l_row.password_hash is null then co_res_no_password
            when is_demo_user(l_user_name, l_row.is_demo) and ptl_env_pkg.is_prod = co_yes then co_res_demo
            when l_row.is_locked = co_yes then co_res_locked
            when not l_matches then co_res_wrong
            when is_expired(l_row.changed_at) then co_res_expired
            else co_res_ok
         end;

      if p_result_code = co_res_wrong then
         record_failure(p_user_name => l_user_name, p_max => l_max_failed);
      end if;
      if p_result_code not in (co_res_ok, co_res_expired) then
         return false;
      end if;

      if l_row.failed_count > 0 then
         reset_counter(p_user_name => l_user_name);
      end if;
      -- D-182: an old hash, or one with other iterations, is replaced while the password is at hand
      if l_row.password_scheme <> co_scheme_pbkdf2 or l_row.password_rounds <> l_iterations then
         upgrade_hash(p_user_name => l_user_name, p_password => p_password, p_old_hash => l_row.password_hash);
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
         p_result_code := co_res_rule;
         return false;
      end if;
      return true;
   end check_login;

   -- -------------------------------------------------------------------------------------------------
   -- public routines
   -- -------------------------------------------------------------------------------------------------

   function authenticate(
      p_username in varchar2,
      p_password in varchar2
   ) return boolean is
      l_result_code ptl_signin_log.result_code%type;
      l_signed_in   boolean;
   begin
      g_checked := true;
      l_signed_in := check_login(
                        p_username    => p_username,
                        p_password    => p_password,
                        p_result_code => l_result_code
                     );
      log_signin(p_user_name_typed => p_username, p_result_code => l_result_code);
      return l_signed_in;
   exception
      when others then
         log_unexpected(p_routine => 'authenticate', p_context => substr(p_username, 1, 255));
         raise;
   end authenticate;

   procedure login(
      p_username in varchar2,
      p_password in varchar2
   ) is
      -- an attempt that APEX refused without calling authenticate (its login throttle) gets its own sign-in log row
      procedure log_if_blocked is
      begin
         if not g_checked then
            log_signin(p_user_name_typed => p_username, p_result_code => co_res_throttled);
         end if;
      end log_if_blocked;
   begin
      g_checked := false;
      apex_authentication.login(p_username => p_username, p_password => p_password);
      log_if_blocked;
   exception
      when apex_application.e_stop_apex_engine then
         -- the redirect after a successful sign-in, or APEX stopped the request on purpose
         log_if_blocked;
         raise;
      when others then
         log_if_blocked;
         log_unexpected(p_routine => 'login', p_context => substr(p_username, 1, 255));
         raise;
   end login;

   procedure set_password(
      p_username     in ptl_user.user_name%type,
      p_new_password in varchar2
   ) is
      l_user_name ptl_user.user_name%type := upper(trim(p_username));
      l_count     pls_integer;
   begin
      check_password_rules(p_user_name => l_user_name, p_password => p_new_password);
      select count(*) into l_count from ptl_user u where u.user_name = l_user_name;
      if l_count = 0 then
         raise_application_error(co_err_user_not_found, 'User ' || l_user_name || ' not found.');
      end if;
      check_history(p_user_name => l_user_name, p_password => p_new_password);
      store_password(p_user_name => l_user_name, p_password => p_new_password, p_reset => co_yes);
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
      l_user_name   ptl_user.user_name%type := upper(trim(p_username));
      l_result_code ptl_signin_log.result_code%type;
   begin
      -- same checks, lock and failed-attempt counting as a login; only a refused check is written to the sign-in log
      if not check_login(
                p_username    => l_user_name,
                p_password    => p_old_password,
                p_result_code => l_result_code
             ) then
         log_signin(p_user_name_typed => l_user_name, p_result_code => l_result_code);
         raise_application_error(co_err_wrong_old_password, 'The current password is incorrect.');
      end if;

      check_password_rules(p_user_name => l_user_name, p_password => p_new_password);
      if p_new_password = p_old_password then
         raise_application_error(co_err_same_password, 'The new password must differ from the current one.');
      end if;
      check_history(p_user_name => l_user_name, p_password => p_new_password);
      store_password(p_user_name => l_user_name, p_password => p_new_password, p_reset => co_no);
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
      l_text    varchar2(1000 char);
      l_history pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_sec_history);
      l_days    pls_integer := ptl_env_pkg.get_number(ptl_env_pkg.co_sec_expiry_days);

      procedure add_class(p_class in varchar2, p_text in varchar2) is
      begin
         if has_class(p_class) then
            l_text := l_text || ', one ' || p_text;
         end if;
      end add_class;
   begin
      l_text := 'At least ' || ptl_env_pkg.get_number(ptl_env_pkg.co_sec_min_length) || ' characters';
      add_class(co_class_letter, 'letter');
      add_class(co_class_upper, 'capital letter');
      add_class(co_class_lower, 'small letter');
      add_class(co_class_digit, 'digit');
      add_class(co_class_special, 'special character');
      l_text := l_text || '. It must not contain the user name'
                || case
                      when l_history > 1 then ' or be one of the last ' || l_history || ' passwords.'
                      else ' and must differ from the current password.'
                   end;
      if l_days > 0 then
         l_text := l_text || ' It must be changed after ' || l_days || ' days.';
      end if;
      return l_text;
   exception
      when others then
         log_unexpected(p_routine => 'get_password_rules_text');
         raise;
   end get_password_rules_text;

   function generate_password return varchar2 is
      l_length   pls_integer := greatest(co_gen_length, ptl_env_pkg.get_number(ptl_env_pkg.co_sec_min_length));
      l_all      varchar2(100 char) := co_gen_upper || co_gen_lower || co_gen_digits;
      l_password varchar2(200 char);

      function pick(p_from in varchar2) return varchar2 is
      begin
         return substr(p_from,
                       mod(to_number(rawtohex(dbms_crypto.randombytes(4)), 'XXXXXXXX'), length(p_from)) + 1, 1);
      end pick;
   begin
      -- one capital letter, small letter and digit first, so every class but SPECIAL always holds
      l_password := pick(co_gen_upper) || pick(co_gen_lower) || pick(co_gen_digits);
      if has_class(co_class_special) then
         l_password := l_password || pick(co_gen_special);
      end if;
      while length(l_password) < l_length loop
         l_password := l_password || pick(l_all);
      end loop;
      return l_password;
   exception
      when others then
         log_unexpected(p_routine => 'generate_password');
         raise;
   end generate_password;

   function needs_password_change(p_username in ptl_user.user_name%type) return varchar2 is
      l_must_change ptl_user.must_change_password%type;
      l_changed_at  ptl_user.password_changed_at%type;
   begin
      select max(u.must_change_password), max(u.password_changed_at)
        into l_must_change, l_changed_at
        from ptl_user u
       where u.user_name = upper(trim(p_username));
      return case when l_must_change = co_yes or is_expired(l_changed_at) then co_yes else co_no end;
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
