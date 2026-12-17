-- ====================================================================================================
-- view : ptl_admin_health_v
-- The findings of the latest health check run for the Admin Console page Health check (Phase 6, D-177), with the
-- known state (ptl_health_known) and the action links (escaped markup of ptl_health_pkg.action_html).
-- Read only; the check and Mark as known go through ptl_health_pkg.
-- ====================================================================================================
create or replace view ptl_admin_health_v as
select x.finding_id,
       x.finding_key,
       x.finding_type,
       ptl_health_pkg.type_label(x.finding_type) as type_label,
       -- the group header of the report: the type with the number of its findings (fix 6-1)
       ptl_health_pkg.type_label(x.finding_type) || ' (' || count(*) over (partition by x.finding_type) || ')'
          as type_group,
       ptl_health_pkg.badge_code(x.severity_code, x.is_known) as badge_code,
       ptl_health_pkg.severity_label(ptl_health_pkg.badge_code(x.severity_code, x.is_known)) as severity_label,
       x.object_name,
       x.explanation,
       x.known_reason,
       ptl_health_pkg.action_html(x.finding_id, x.action_code, x.action_value, x.is_known) as action_html,
       ptl_health_pkg.severity_seq(x.severity_code, x.is_known) as severity_seq,
       x.display_seq
  from (select f.id as finding_id, f.finding_key, f.finding_type, f.severity_code, f.object_name, f.explanation,
               f.action_code, f.action_value, f.display_seq, k.reason as known_reason,
               case when k.finding_key is not null then 'Y' else 'N' end as is_known
          from ptl_health_finding f
          left join ptl_health_known k
            on k.finding_key = f.finding_key) x;
