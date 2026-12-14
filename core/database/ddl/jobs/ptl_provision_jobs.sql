-- ptl_provision_jobs.sql - the three scheduler jobs of the provisioning run (Phase 7 fix 2b-3, D-175).
-- PTL_PROV_PART_1 (steps 2-3: schema, grants, synonyms), PTL_PROV_PART_2 (steps 4-6: install, users, settings) and
-- PTL_PROV_REMOVE (removes the APEX application of Remove application). Each runs ptl_registry_pkg.run_provision with
-- three arguments (application code, part, Module Admin) that ptl_registry_pkg sets before it starts the job with
-- dbms_scheduler.run_job.
-- Why permanent jobs made here: the jobs that fix 2b-1 created from an APEX page ran with the web gateway user
-- (ORDS_PLSQL_GATEWAY, the database user of the page request that created them) as session user, which APEX did not
-- accept for apex_application_install.set_workspace. This file runs in the installer or the upgrade runner,
-- connected as the portal schema (the same way tools/apex_import.sh installs applications), so these jobs run as the
-- portal schema. A job made by another user is dropped and made again. Class code: runs again when this file
-- changes; idempotent.
declare
   type t_names is table of varchar2(128 char);
   l_jobs    t_names := t_names('PTL_PROV_PART_1', 'PTL_PROV_PART_2', 'PTL_PROV_REMOVE');
   l_creator varchar2(128 char);
begin
   for i in 1 .. l_jobs.count loop
      begin
         select j.job_creator into l_creator from user_scheduler_jobs j where j.job_name = l_jobs(i);
      exception
         when no_data_found then
            l_creator := null;
      end;
      if l_creator is not null and l_creator <> sys_context('USERENV', 'SESSION_USER') then
         dbms_scheduler.drop_job(job_name => l_jobs(i), force => true);
         l_creator := null;
      end if;
      if l_creator is null then
         dbms_scheduler.create_job(
            job_name            => l_jobs(i),
            job_type            => 'STORED_PROCEDURE',
            job_action          => 'ptl_registry_pkg.run_provision',
            number_of_arguments => 3,
            enabled             => false,
            auto_drop           => false,
            comments            => 'Provisioning run of the ERP portal (ptl_registry_pkg, D-175); started by the portal'
         );
      end if;
   end loop;
end;
/
