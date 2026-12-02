create or replace package body dcm_config_pkg is

   co_module_name   constant varchar2(30 char) := 'dcm_config_pkg';
   co_type_number   constant dcm_config_param.data_type%type := 'NUMBER';
   co_type_varchar2 constant dcm_config_param.data_type%type := 'VARCHAR2';
   co_type_date     constant dcm_config_param.data_type%type := 'DATE';
   co_date_format   constant varchar2(10 char) := 'YYYY-MM-DD';

   -- the cache lifetime itself is a parameter; this fallback is used only until the first load has found it
   co_param_cache_seconds   constant dcm_config_param.param_code%type := 'CONFIG_CACHE_SECONDS';
   co_default_cache_seconds constant pls_integer := 60;
   co_interval_second       constant varchar2(6 char) := 'SECOND';

   type r_param_type is record (
      param_value dcm_config_param.param_value%type,
      data_type   dcm_config_param.data_type%type
   );
   type t_param_cache_type is table of r_param_type index by dcm_config_param.param_code%type;

   g_cache        t_param_cache_type;
   g_cache_loaded boolean := false;
   g_loaded_at    timestamp with time zone;

   procedure load_cache is
      type t_code_list  is table of dcm_config_param.param_code%type;
      type t_value_list is table of dcm_config_param.param_value%type;
      type t_type_list  is table of dcm_config_param.data_type%type;
      t_codes  t_code_list;
      t_values t_value_list;
      t_types  t_type_list;
   begin
      select cp.param_code,
             cp.param_value,
             cp.data_type
        bulk collect into t_codes, t_values, t_types
        from dcm_config_param cp;

      g_cache.delete;
      for i in 1 .. t_codes.count loop
         g_cache(t_codes(i)).param_value := t_values(i);
         g_cache(t_codes(i)).data_type   := t_types(i);
      end loop;
      g_cache_loaded := true;
      g_loaded_at    := systimestamp;
   end load_cache;

   -- true when the cache was never loaded or is older than CONFIG_CACHE_SECONDS (D-025)
   function cache_expired return boolean is
      l_seconds pls_integer := co_default_cache_seconds;
   begin
      if not g_cache_loaded then
         return true;
      end if;
      if g_cache.exists(co_param_cache_seconds) then
         l_seconds := to_number(g_cache(co_param_cache_seconds).param_value);
      end if;
      return systimestamp > g_loaded_at + numtodsinterval(l_seconds, co_interval_second);
   end cache_expired;

   function get_param(
      p_param_code in dcm_config_param.param_code%type,
      p_data_type  in dcm_config_param.data_type%type
   ) return dcm_config_param.param_value%type is
   begin
      if cache_expired then
         load_cache;
      end if;

      if not g_cache.exists(p_param_code) then
         raise_application_error(
            co_err_config_param_missing,
            'Configuration parameter ' || p_param_code || ' is missing.'
         );
      end if;

      if g_cache(p_param_code).data_type <> p_data_type then
         raise_application_error(
            co_err_config_param_wrong_type,
            'Configuration parameter ' || p_param_code || ' is ' || g_cache(p_param_code).data_type
            || ', not ' || p_data_type || '.'
         );
      end if;

      return g_cache(p_param_code).param_value;
   end get_param;

   function get_number(p_param_code in dcm_config_param.param_code%type) return number is
   begin
      return to_number(get_param(p_param_code => p_param_code, p_data_type => co_type_number));
   end get_number;

   function get_text(p_param_code in dcm_config_param.param_code%type) return varchar2 is
   begin
      return get_param(p_param_code => p_param_code, p_data_type => co_type_varchar2);
   end get_text;

   function get_date(p_param_code in dcm_config_param.param_code%type) return date is
   begin
      return to_date(get_param(p_param_code => p_param_code, p_data_type => co_type_date), co_date_format);
   end get_date;

   procedure set_value(
      p_param_code  in dcm_config_param.param_code%type,
      p_param_value in dcm_config_param.param_value%type
   ) is
      l_data_type dcm_config_param.data_type%type;
      l_number    number;
      l_date      date;
   begin
      select cp.data_type
        into l_data_type
        from dcm_config_param cp
       where cp.param_code = p_param_code;

      -- conversion raises an error when the value does not match the declared data type
      case l_data_type
         when co_type_number then
            l_number := to_number(p_param_value);
         when co_type_date then
            l_date := to_date(p_param_value, co_date_format);
         else
            null;
      end case;

      update dcm_config_param cp
         set cp.param_value = p_param_value
       where cp.param_code = p_param_code;

      refresh_cache;
   exception
      when no_data_found then
         raise_application_error(
            co_err_config_param_missing,
            'Configuration parameter ' || p_param_code || ' is missing.'
         );
      when others then
         dcm_log_pkg.log_error(
            p_module    => co_module_name || '.set_value',
            p_message   => sqlerrm,
            p_backtrace => dbms_utility.format_error_backtrace,
            p_context   => p_param_code
         );
         raise;
   end set_value;

   procedure refresh_cache is
   begin
      g_cache_loaded := false;
      load_cache;
   exception
      when others then
         dcm_log_pkg.log_error(
            p_module    => co_module_name || '.refresh_cache',
            p_message   => sqlerrm,
            p_backtrace => dbms_utility.format_error_backtrace
         );
         raise;
   end refresh_cache;

end dcm_config_pkg;
/
