create or replace package ptl_error_pkg is
   -- =================================================================================================
   -- Error handling function of the core and business applications (demo-ready T07): an unexpected error shows a short
   -- friendly text with a reference instead of the database message, and is written to ptl_error_log with the same
   -- reference (ptl_log_pkg). Errors raised on purpose by the core packages (ORA-20000 to ORA-20999) keep their text, the
   -- common runtime errors of APEX (session expired, checksum) and validation messages are unchanged; a failed authorization
   -- shows only the message of its scheme (fix round 1, TP1-17). Never raises.
   -- Set in application.apx: errorHandling { errorHandlingFunctionName: ptl_error_pkg.handle_error }
   -- =================================================================================================

   co_friendly_text constant varchar2(200 char) :=
      'Something went wrong. Please try again; if it happens again, tell the administrator the reference';

   function handle_error(p_error in apex_error.t_error) return apex_error.t_error_result;
end ptl_error_pkg;
/
