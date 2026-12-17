create or replace package body ptl_error_pkg is

   co_module_name   constant varchar2(30 char) := 'ptl_error_pkg';
   co_ref_length    constant pls_integer       := 8;
   co_app_error_min constant pls_integer       := -20999;
   co_app_error_max constant pls_integer       := -20000;
   -- fix round 1 (TP1-17): the error codes of APEX for a failed authorization (application, page or component)
   co_access_denied constant varchar2(40 char) := 'APEX.AUTHORIZATION.ACCESS_DENIED%';
   -- fix round 1 (TP1-07): APEX's own login throttle after failed sign-ins
   co_login_throttle constant varchar2(40 char) := 'APEX.AUTHENTICATION.LOGIN_THROTTLE%';

   -- logs the error with a new reference and turns the result into the friendly text with that reference
   procedure make_friendly(
      p_error  in            apex_error.t_error,
      p_result in out nocopy apex_error.t_error_result
   ) is
      l_ref varchar2(20 char) := dbms_random.string('X', co_ref_length);
   begin
      ptl_log_pkg.log_error(
         p_module    => 'APEX ' || v('APP_ALIAS') || ' page ' || v('APP_PAGE_ID'),
         p_message   => coalesce(p_error.ora_sqlerrm, p_error.message),
         p_backtrace => p_error.error_backtrace,
         p_context   => 'reference ' || l_ref || '; ' || p_error.component.type || ' ' || p_error.component.name
      );
      p_result.message          := co_friendly_text || ' ' || l_ref || '.';
      p_result.additional_info  := null;
      p_result.display_location := apex_error.c_inline_in_notification;
      p_result.page_item_name   := null;
      p_result.column_alias     := null;
   end make_friendly;

   function handle_error(p_error in apex_error.t_error) return apex_error.t_error_result is
      l_result apex_error.t_error_result;
   begin
      l_result := apex_error.init_error_result(p_error => p_error);
      if p_error.apex_error_code like co_login_throttle then
         -- the same generic message as every other refused sign-in; ptl_auth_pkg.login logs the attempt (THROTTLED)
         l_result.message         := ptl_auth_pkg.co_msg_signin_failed;
         l_result.additional_info := null;
      elsif p_error.is_internal_error then
         if not p_error.is_common_runtime_error then
            make_friendly(p_error => p_error, p_result => l_result);
         elsif p_error.apex_error_code like co_access_denied then
            -- the friendly text of the authorization scheme only, without APEX's technical second line
            -- ("Access denied by Application security check"); ptl-ui.js leads the button back to the portal
            l_result.additional_info := null;
         end if;
      elsif p_error.ora_sqlcode between co_app_error_min and co_app_error_max then
         -- raised on purpose by a core package: the text is written for the user
         l_result.message         := apex_error.get_first_ora_error_text(p_error => p_error);
         l_result.additional_info := null;
      elsif p_error.ora_sqlcode is not null then
         make_friendly(p_error => p_error, p_result => l_result);
      end if;
      return l_result;
   exception
      when others then
         -- the error handler must never raise: keep the APEX result and log the handler's own failure
         ptl_log_pkg.log_error(
            p_module    => co_module_name,
            p_message   => sqlerrm,
            p_backtrace => dbms_utility.format_error_backtrace,
            p_context   => 'handle_error'
         );
         return l_result;
   end handle_error;

end ptl_error_pkg;
/
