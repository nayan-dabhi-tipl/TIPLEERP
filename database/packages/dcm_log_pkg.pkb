create or replace package body dcm_log_pkg is

   co_max_text constant pls_integer := 4000;

   procedure log_error(
      p_module    in dcm_error_log.module_name%type,
      p_message   in dcm_error_log.error_message%type,
      p_backtrace in dcm_error_log.error_backtrace%type default null,
      p_context   in dcm_error_log.context_info%type default null
   ) is
      pragma autonomous_transaction;
   begin
      insert into dcm_error_log (
         module_name,
         error_message,
         error_backtrace,
         context_info,
         logged_by,
         logged_at
      ) values (
         substr(p_module, 1, co_max_text),
         substr(p_message, 1, co_max_text),
         substr(p_backtrace, 1, co_max_text),
         substr(p_context, 1, co_max_text),
         coalesce(sys_context('APEX$SESSION', 'APP_USER'), sys_context('USERENV', 'SESSION_USER')),
         systimestamp
      );
      commit;
   end log_error;

end dcm_log_pkg;
/
