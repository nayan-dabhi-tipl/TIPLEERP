create or replace package body ptl_session_pkg is

   co_module_name constant varchar2(30 char) := 'ptl_session_pkg';

   function resolve_login_user(p_login in varchar2) return ptl_user.user_name%type is
   begin
      return upper(trim(p_login));
   end resolve_login_user;

   function get_user_name return ptl_user.user_name%type is
      l_name ptl_user.user_name%type;
   begin
      if sys_context('APEX$SESSION', 'APP_ID') is not null then
         l_name := resolve_login_user(p_login => v(co_item_user_name));
      end if;
      if l_name is null then
         l_name := resolve_login_user(p_login => sys_context('APEX$SESSION', 'APP_USER'));
      end if;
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

end ptl_session_pkg;
/
