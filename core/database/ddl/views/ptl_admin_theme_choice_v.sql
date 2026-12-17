-- ptl_admin_theme_choice_v - Phase D (D-167, D-169): the themes an application can have as its default, for the
-- list of the Admin Console page App settings: the available TIPL themes (PTL:<code>) and the public Universal Theme
-- styles of the running APEX application (APEX:<static id>), read from the APEX dictionary of this instance.
create or replace view ptl_admin_theme_choice_v as
select 'PTL:' || t.theme_code as choice_value,
       t.theme_name as choice_label,
       'TIPL themes' as group_name,
       t.display_seq as display_seq,
       cast(null as varchar2(30 char)) as app_code
  from ptl_theme t
 where t.is_active = 'Y'
   and ptl_theme_pkg.is_available(t.theme_code) = 'Y'
union all
-- the theme of one application, made from its logo (D-181): only for that application (app_code)
select 'PTL:' || t.theme_code as choice_value,
       t.theme_name || ' (this application)' as choice_label,
       'TIPL themes' as group_name,
       0 as display_seq,
       a.app_code
  from ptl_theme t
  join ptl_app a
    on a.id = t.app_id
 where t.is_active = 'Y'
union all
select 'APEX:' || s.static_id as choice_value,
       s.name || ' (APEX style)' as choice_label,
       'APEX styles' as group_name,
       100000 as display_seq,
       cast(null as varchar2(30 char)) as app_code
  from apex_application_theme_styles s
  join apex_applications a
    on a.application_id = s.application_id
   and a.theme_number = s.theme_number
 where s.application_id = to_number(sys_context('APEX$SESSION', 'APP_ID'))
   and s.is_public = 'Yes'
   and s.static_id is not null;

comment on table ptl_admin_theme_choice_v is
   'Default theme choices of an application: TIPL themes and the APEX styles of the running application (Phase D).';
