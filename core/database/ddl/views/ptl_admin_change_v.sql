-- ====================================================================================================
-- view : ptl_admin_change_v
-- The change log for the viewer.
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_change_v as
select cl.id as change_id,
       cl.changed_at,
       cl.changed_by,
       cl.source_code,
       cl.table_name,
       cl.business_key,
       cl.action_code,
       cl.column_name,
       cl.old_value,
       cl.new_value
  from ptl_change_log cl;
