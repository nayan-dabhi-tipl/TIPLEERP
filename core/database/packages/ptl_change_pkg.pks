create or replace package ptl_change_pkg is
   -- =================================================================================================
   -- ptl_change_pkg - writes the change log ptl_change_log (module-v1 STEP 5, D-149). Every change made through the
   -- Admin Console API is recorded here: one row per changed column (UPDATE) or one row per created / deleted record.
   -- Passwords and file contents are never written (the caller passes a placeholder such as '(changed)').
   -- No commit: the caller controls the transaction, so a rolled back change leaves no log row.
   -- =================================================================================================
   co_source_console constant ptl_change_log.source_code%type := 'ADMIN_CONSOLE';
   co_action_create  constant ptl_change_log.action_code%type := 'CREATE';
   co_action_update  constant ptl_change_log.action_code%type := 'UPDATE';
   co_action_delete  constant ptl_change_log.action_code%type := 'DELETE';

   -- one row; for UPDATE nothing is written when old and new value are equal (null equals null)
   procedure log_change(
      p_table_name   in ptl_change_log.table_name%type,
      p_business_key in ptl_change_log.business_key%type,
      p_action_code  in ptl_change_log.action_code%type,
      p_column_name  in ptl_change_log.column_name%type default null,
      p_old_value    in varchar2 default null,
      p_new_value    in varchar2 default null,
      p_source_code  in ptl_change_log.source_code%type default co_source_console
   );
end ptl_change_pkg;
/
