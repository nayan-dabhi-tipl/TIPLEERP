create or replace package dcm_config_pkg is
   -- =================================================================================================
   -- Reads business and environment parameters from dcm_config_param.
   -- Every caller reads configuration through this package. No ad hoc sql on dcm_config_param.
   -- Values are cached per database session and reloaded when older than CONFIG_CACHE_SECONDS, so a change
   -- made in another session is seen within that time. refresh_cache reloads at once in the own session.
   -- =================================================================================================

   co_err_config_param_missing    constant pls_integer := -20101;
   co_err_config_param_wrong_type constant pls_integer := -20102;

   e_config_param_missing exception;
   pragma exception_init(e_config_param_missing, -20101);

   e_config_param_wrong_type exception;
   pragma exception_init(e_config_param_wrong_type, -20102);

   function get_number(p_param_code in dcm_config_param.param_code%type) return number;

   function get_text(p_param_code in dcm_config_param.param_code%type) return varchar2;

   function get_date(p_param_code in dcm_config_param.param_code%type) return date;

   -- Updates the value of an existing parameter, checked against its data type, then refreshes the cache.
   procedure set_value(
      p_param_code  in dcm_config_param.param_code%type,
      p_param_value in dcm_config_param.param_value%type
   );

   procedure refresh_cache;

end dcm_config_pkg;
/
