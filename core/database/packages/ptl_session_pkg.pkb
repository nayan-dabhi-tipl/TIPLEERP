create or replace package body ptl_session_pkg is

   co_module_name constant varchar2(30 char) := 'ptl_session_pkg';

   -- page alias of the sign-in page of every application (D-018) and the session id that asks APEX for a new session
   co_login_page_alias constant varchar2(30 char) := 'LOGIN';
   co_no_session       constant pls_integer := 0;

   function resolve_login_user(p_login in varchar2) return ptl_user.user_name%type is
   begin
      return upper(trim(p_login));
   end resolve_login_user;

   -- the portal user of the session as far as it can be known: item first, then the identity of the session; no checks
   function session_user_or_null return ptl_user.user_name%type is
      l_name ptl_user.user_name%type;
   begin
      if sys_context('APEX$SESSION', 'APP_ID') is not null then
         l_name := resolve_login_user(p_login => v(co_item_user_name));
      end if;
      if l_name is null then
         l_name := resolve_login_user(p_login => sys_context('APEX$SESSION', 'APP_USER'));
      end if;
      return l_name;
   end session_user_or_null;

   function get_user_name return ptl_user.user_name%type is
      l_name ptl_user.user_name%type := session_user_or_null;
   begin
      if l_name is null or l_name = co_public_user then
         raise_application_error(co_err_no_session_user, 'there is no signed-in portal user in this session');
      end if;
      return l_name;
   exception
      when e_no_session_user then
         raise;
      when others then
         ptl_log_pkg.log_error(
            p_module    => co_module_name,
            p_message   => sqlerrm,
            p_backtrace => dbms_utility.format_error_backtrace,
            p_context   => 'get_user_name'
         );
         raise;
   end get_user_name;

   function find_user_name return ptl_user.user_name%type is
      l_name ptl_user.user_name%type := session_user_or_null;
   begin
      return case when l_name = co_public_user then null else l_name end;
   end find_user_name;

   function get_audit_user return varchar2 is
      l_name ptl_user.user_name%type := session_user_or_null;
   begin
      return case
                when l_name is null or l_name = co_public_user then sys_context('USERENV', 'SESSION_USER')
                else l_name
             end;
   end get_audit_user;

   function end_signed_in_session return varchar2 is
      l_session_id number;
      l_url        varchar2(4000 char);
   begin
      if apex_authentication.is_authenticated then
         l_session_id := to_number(sys_context('APEX$SESSION', 'APP_SESSION'));
         l_url := apex_page.get_url(
                     p_page      => co_login_page_alias,
                     p_session   => co_no_session,
                     p_plain_url => true
                  );
         apex_session.delete_session(p_session_id => l_session_id);
      end if;
      return l_url;
   exception
      when others then
         ptl_log_pkg.log_error(
            p_module    => co_module_name,
            p_message   => sqlerrm,
            p_backtrace => dbms_utility.format_error_backtrace,
            p_context   => 'end_signed_in_session'
         );
         raise;
   end end_signed_in_session;

   function get_sign_out_url return varchar2 is
   begin
      return apex_page.get_url(p_page => co_login_page_alias);
   exception
      when others then
         ptl_log_pkg.log_error(
            p_module    => co_module_name,
            p_message   => sqlerrm,
            p_backtrace => dbms_utility.format_error_backtrace,
            p_context   => 'get_sign_out_url'
         );
         raise;
   end get_sign_out_url;

end ptl_session_pkg;
/
