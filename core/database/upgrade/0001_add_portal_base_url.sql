-- 0001_add_portal_base_url.sql - parameter PORTAL_BASE_URL: the base address of the portal, set by the installer.
-- module_version: 1.0.1
-- Insert only: a row that exists is never changed (D-010, D-087). The default NOT_SET means "not configured yet";
-- install_core.sql stores the address it is given only while the value is still NOT_SET.
merge into ptl_config_param t
using (
   select
          'PORTAL_BASE_URL' as param_code,
          'NOT_SET' as param_value,
          'VARCHAR2' as data_type,
          'Base address of the portal (scheme, host, ords path), stored by the installer; NOT_SET until it is known.'
             as description
     from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (
      param_code,
      param_value,
      data_type,
      description
   ) values (
      s.param_code,
      s.param_value,
      s.data_type,
      s.description
   );

commit;
