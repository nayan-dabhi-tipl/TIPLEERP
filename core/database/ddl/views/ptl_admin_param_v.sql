-- ====================================================================================================
-- view : ptl_admin_param_v
-- Configuration parameters with their group and validation rule.
-- Admin Console (module-v1 STEP 5, D-148). Read only; changes go through ptl_admin_pkg.
-- ====================================================================================================
create or replace view ptl_admin_param_v as
select p.param_code,
       p.param_value,
       p.data_type,
       p.description,
       coalesce(r.param_group, 'Other') as param_group,
       r.min_value,
       r.max_value,
       r.allowed_values,
       r.value_pattern,
       r.default_value,
       coalesce(r.is_editable, 'Y') as is_editable,
       coalesce(r.display_seq, 999) as display_seq,
       p.row_version,
       p.updated_by,
       p.updated_at
  from ptl_config_param p
  left join ptl_config_param_rule r
    on r.param_code = p.param_code;
