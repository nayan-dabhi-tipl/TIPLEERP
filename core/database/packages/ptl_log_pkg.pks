create or replace package ptl_log_pkg is
   -- =================================================================================================
   -- Logging framework. Unexpected errors are written to ptl_error_log and the caller re-raises.
   -- log_error uses an autonomous transaction (approved case: logging) so the log row survives a rollback.
   -- =================================================================================================

   procedure log_error(
      p_module    in ptl_error_log.module_name%type,
      p_message   in ptl_error_log.error_message%type,
      p_backtrace in ptl_error_log.error_backtrace%type default null,
      p_context   in ptl_error_log.context_info%type default null
   );

end ptl_log_pkg;
/
