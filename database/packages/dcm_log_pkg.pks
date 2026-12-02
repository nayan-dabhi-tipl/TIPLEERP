create or replace package dcm_log_pkg is
   -- =================================================================================================
   -- Logging framework. Unexpected errors are written to dcm_error_log and the caller re-raises.
   -- log_error uses an autonomous transaction (approved case: logging) so the log row survives a rollback.
   -- =================================================================================================

   procedure log_error(
      p_module    in dcm_error_log.module_name%type,
      p_message   in dcm_error_log.error_message%type,
      p_backtrace in dcm_error_log.error_backtrace%type default null,
      p_context   in dcm_error_log.context_info%type default null
   );

end dcm_log_pkg;
/
