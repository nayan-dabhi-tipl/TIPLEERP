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
       case e.category
          when 'ENVIRONMENT'  then 'Database'
          when 'APEX'         then 'APEX'
          when 'PROVISIONING' then 'New applications and health check'
          when 'ROBOT'        then 'Robot (read only)'
       end as category_label,
       case e.category when 'ENVIRONMENT' then 1 when 'APEX' then 2 when 'PROVISIONING' then 3 else 4 end
          as category_seq,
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
