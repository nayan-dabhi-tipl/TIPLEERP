create or replace package body ptl_feature_pkg is

   co_module_name         constant varchar2(30 char) := 'ptl_feature_pkg';
   co_param_cache_seconds constant ptl_config_param.param_code%type := 'CONFIG_CACHE_SECONDS';
   co_yes                 constant varchar2(1 char) := 'Y';
   co_no                  constant varchar2(1 char) := 'N';
   co_interval_second     constant varchar2(6 char) := 'SECOND';

   type t_cache_type is table of ptl_feature.is_enabled%type index by ptl_feature.feature_code%type;
   g_cache     t_cache_type;
   g_loaded_at timestamp with time zone;

   procedure log_unexpected(p_routine in varchar2, p_context in varchar2 default null) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name || '.' || p_routine,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_context
      );
   end log_unexpected;

   procedure refresh_cache is
   begin
      g_cache.delete;
      for f in (select f.feature_code, f.is_enabled from ptl_feature f) loop
         g_cache(f.feature_code) := f.is_enabled;
      end loop;
      g_loaded_at := systimestamp;
   end refresh_cache;

   function is_enabled(p_feature_code in ptl_feature.feature_code%type) return varchar2 is
   begin
      if g_loaded_at is null
         or systimestamp > g_loaded_at + numtodsinterval(
                              ptl_config_pkg.get_number(p_param_code => co_param_cache_seconds),
                              co_interval_second) then
         refresh_cache;
      end if;
      if g_cache.exists(upper(p_feature_code)) then
         return g_cache(upper(p_feature_code));
      end if;
      ptl_log_pkg.log_error(
         p_module  => co_module_name || '.is_enabled',
         p_message => 'Unknown feature code; treated as off.',
         p_context => p_feature_code
      );
      return co_no;
   exception
      when others then
         log_unexpected(p_routine => 'is_enabled', p_context => p_feature_code);
         raise;
   end is_enabled;

   procedure set_enabled(
      p_feature_code in ptl_feature.feature_code%type,
      p_is_enabled   in ptl_feature.is_enabled%type
   ) is
   begin
      update ptl_feature f
         set f.is_enabled = case when p_is_enabled = co_yes then co_yes else co_no end
       where f.feature_code = upper(p_feature_code);
      if sql%rowcount = 0 then
         raise_application_error(co_err_feature_not_found, 'Feature ' || p_feature_code || ' does not exist.');
      end if;
      g_loaded_at := null;
   exception
      when e_feature_not_found then
         raise;
      when others then
         log_unexpected(p_routine => 'set_enabled', p_context => p_feature_code);
         raise;
   end set_enabled;

end ptl_feature_pkg;
/
