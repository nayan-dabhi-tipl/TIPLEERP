create or replace package body ptl_change_pkg is

   co_module_name constant varchar2(30 char) := 'ptl_change_pkg';
   co_max_value   constant pls_integer := 4000;

   procedure log_change(
      p_table_name   in ptl_change_log.table_name%type,
      p_business_key in ptl_change_log.business_key%type,
      p_action_code  in ptl_change_log.action_code%type,
      p_column_name  in ptl_change_log.column_name%type default null,
      p_old_value    in varchar2 default null,
      p_new_value    in varchar2 default null,
      p_source_code  in ptl_change_log.source_code%type default co_source_console
   ) is
   begin
      if p_action_code = co_action_update
         and (p_old_value = p_new_value or (p_old_value is null and p_new_value is null)) then
         return;
      end if;
      insert into ptl_change_log (
         changed_at,
         changed_by,
         source_code,
         table_name,
         business_key,
         action_code,
         column_name,
         old_value,
         new_value
      ) values (
         systimestamp,
         ptl_session_pkg.get_audit_user,
         p_source_code,
         lower(p_table_name),
         p_business_key,
         p_action_code,
         lower(p_column_name),
         substr(p_old_value, 1, co_max_value),
         substr(p_new_value, 1, co_max_value)
      );
   exception
      when others then
         ptl_log_pkg.log_error(
            p_module    => co_module_name || '.log_change',
            p_message   => sqlerrm,
            p_backtrace => dbms_utility.format_error_backtrace,
            p_context   => p_table_name || ' ' || p_business_key
         );
         raise;
   end log_change;

end ptl_change_pkg;
/
