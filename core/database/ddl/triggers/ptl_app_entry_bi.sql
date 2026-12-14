-- trigger ptl_app_entry_bi: the single entry point for applications (Phase 6, D-177). A new ptl_app row is accepted
-- only while ptl_registry_pkg inserts it: register_app (the Admin Console's Register application) or add_repo_app
-- (an application kept in the repository: core/tools/new_app.py --register, the client list loader, the demo data,
-- the tests). Any other insert - a page, a script, SQL typed by hand - is refused with ORA-20706. Updates of
-- existing rows are not affected. The restore tool (core/tools/restore_client_data.py) disables this trigger for its
-- merge of a backup and enables it again.
-- create or replace: re-runnable; runs after ptl_registry_pkg (manifest, after_upgrades).
create or replace trigger ptl_app_entry_bi
   before insert on ptl_app
   for each row
begin
   if ptl_registry_pkg.insert_allowed <> 'Y' then
      raise_application_error(ptl_registry_pkg.co_err_entry,
         'A new application is created only through Register application in the Admin Console, or for an '
         || 'application kept in the repository through ptl_registry_pkg.add_repo_app (D-177).');
   end if;
end ptl_app_entry_bi;
/
