-- ====================================================================================================
-- view : ptl_admin_env_v
-- The environment values of this installation with labels for the Admin Console (Phase 7 step 2a, D-176).
-- Read only; changes go through ptl_env_pkg.set_value (editable keys) and ptl_env_pkg.redetect.
-- ====================================================================================================
create or replace view ptl_admin_env_v as
select e.config_key,
       e.config_value,
       e.value_type,
       e.category,
       -- the keys of the theme suggestion (D-181) have their own group; they are stored as PROVISIONING
       -- so do the keys of the security hardening (D-182)
       case case
               when e.config_key like 'LOGO\_THEME\_%' escape '\' then 'LOGO_THEME'
               when e.config_key = 'ENV_TYPE' or e.config_key like 'SECURITY\_%' escape '\' then 'SECURITY'
               else e.category
            end
          when 'ENVIRONMENT'  then 'Database'
          when 'APEX'         then 'APEX'
          when 'PROVISIONING' then 'New applications and health check'
          when 'LOGO_THEME'   then 'Theme from the logo'
          when 'SECURITY'     then 'Security'
          when 'ROBOT'        then 'Robot (read only)'
       end as category_label,
       case
          when e.config_key like 'LOGO\_THEME\_%' escape '\' then 4
          when e.config_key = 'ENV_TYPE' or e.config_key like 'SECURITY\_%' escape '\' then 5
          when e.category = 'ENVIRONMENT' then 1
          when e.category = 'APEX' then 2
          when e.category = 'PROVISIONING' then 3
          else 6
       end as category_seq,
       e.source_code,
       case e.source_code
          when 'DETECTED'  then 'Detected'
          when 'ADMIN_SET' then 'Set by admin'
          when 'ROBOT'     then 'Robot'
          when 'DEFAULT'   then 'Default'
       end as source_label,
       -- the colour of the source badge reuses the status badge classes of the console (ptl-badge--<code>)
       case e.source_code
          when 'DETECTED'  then 'LIVE'
          when 'ADMIN_SET' then 'APP_ADMIN'
          when 'ROBOT'     then 'PROVISIONING'
          else 'INACTIVE'
       end as source_badge,
       e.is_editable,
       case e.is_editable when 'Y' then 'Yes' else 'No' end as editable_label,
       e.description,
       e.detected_on,
       e.updated_by,
       e.updated_at
  from ptl_env_config e;
