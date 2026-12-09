-- ====================================================================================================
-- view : ptl_admin_hook_v
-- Registered hooks with their hook point.
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_hook_v as
select h.hook_point_code,
       hp.hook_point_name,
       h.procedure_name,
       h.run_seq,
       h.is_enabled,
       h.on_error_code,
       h.failure_count,
       h.last_error,
       h.last_elapsed_ms,
       h.last_run_at,
       h.row_version
  from ptl_hook h
  join ptl_hook_point hp
    on hp.hook_point_code = h.hook_point_code;
