-- remove_apps_module_v1.sql - removes 17 DCM applications from the portal data (module-v1 STEP 3, decision D-146).
-- The project lead keeps 13 DCM applications; these 17 leave the client's list for good:
--    PTW INCIDENT SIA PPE ENVMON PMS WOM STORES PRP CLM TRAIN SHIFTLOG PROD QCLAB ENERGY DCS CANTEEN
-- Removed per application, children first, in ONE transaction (commit at the end, rollback on any error):
--    ptl_activity_log rows (page visits of the application or of its menus; append-only log, D-146 explains why they go),
--    ptl_user_pref (menu layout choices for the application), ptl_role_app (role grants), ptl_menu, ptl_app.
-- Not touched: users, roles (the loader rebuilds the access roles from users.csv afterwards), every other application.
-- The APEX applications (ids 1123 to 1139) are removed separately, after this script (README of module-v1, STEP 3).
-- Re-runnable: an application that is already gone is reported and skipped. Client data script: it lives under
-- clients/dcm/ and is never part of a core install or upgrade (CLAUDE.md 5.1).
-- Run as WKSP_TIPLERP from this folder with stdin closed:  sql -S -name TIPLERP @remove_apps_module_v1.sql < /dev/null
set serveroutput on size unlimited
whenever sqlerror exit failure rollback
declare
   type t_codes is table of ptl_app.app_code%type;
   co_codes constant t_codes := t_codes(
      'DCM_PTW', 'DCM_INCIDENT', 'DCM_SIA', 'DCM_PPE', 'DCM_ENVMON', 'DCM_PMS', 'DCM_WOM', 'DCM_STORES', 'DCM_PRP',
      'DCM_CLM', 'DCM_TRAIN', 'DCM_SHIFTLOG', 'DCM_PROD', 'DCM_QCLAB', 'DCM_ENERGY', 'DCM_DCS', 'DCM_CANTEEN'
   );
   co_expected constant pls_integer := 17;
   l_app_id    ptl_app.id%type;
   l_log       pls_integer := 0;
   l_pref      pls_integer := 0;
   l_grant     pls_integer := 0;
   l_menu      pls_integer := 0;
   l_app       pls_integer := 0;
begin
   if co_codes.count <> co_expected then
      raise_application_error(-20900, 'the list must hold exactly ' || co_expected || ' application codes');
   end if;
   for i in 1 .. co_codes.count loop
      select max(a.id)
        into l_app_id
        from ptl_app a
       where a.app_code = co_codes(i);
      if l_app_id is null then
         dbms_output.put_line('already removed: ' || co_codes(i));
      else
         delete from ptl_activity_log x
          where x.app_id = l_app_id
             or x.menu_id in (select m.id from ptl_menu m where m.app_id = l_app_id);
         l_log := l_log + sql%rowcount;
         delete from ptl_user_pref x where x.app_id = l_app_id;
         l_pref := l_pref + sql%rowcount;
         delete from ptl_role_app x where x.app_id = l_app_id;
         l_grant := l_grant + sql%rowcount;
         delete from ptl_menu x where x.app_id = l_app_id;
         l_menu := l_menu + sql%rowcount;
         delete from ptl_app x where x.id = l_app_id;
         l_app := l_app + sql%rowcount;
      end if;
   end loop;
   commit;
   dbms_output.put_line('REMOVED applications ' || l_app || ', menus ' || l_menu || ', role grants ' || l_grant
                        || ', user preferences ' || l_pref || ', activity rows ' || l_log);
end;
/
