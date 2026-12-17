create or replace package ptl_loader_pkg is
   -- =================================================================================================
   -- Loads the application and user lists of a client (demo-ready T05, D-132), all or nothing. The lists are read and
   -- validated by core/tools/load_client_lists.py, which passes them here as one JSON document and commits or rolls back
   -- (nothing here commits). What a client load owns, by business key:
   --    applications  ptl_app.app_code   = <CLIENT>_<SHORT>      alias <CLIENT>-<SHORT>
   --    menus         ptl_menu.menu_code of those applications
   --    roles         ptl_role.role_code = <CLIENT>_ACCESS_<nn> or <CLIENT>_ACCESS_ALL (one role per user group: users with
   --                  the same set of applications)
   --    users         ptl_user.user_name of the list (only users that hold no role outside the client's access roles)
   -- A second load of the same client merges: names and menus are updated (the icon and colour of an existing application
   -- are kept, D-135), menus and applications that left the list are deactivated, the access roles are rebuilt. Passwords are never part of a load (clients/<code>/database/scripts).
   -- JSON: {"apps":[{"code","name","alias","description","icon","color","seq","menus":[{"code","name","category","alias",
   --        "seq"}]}], "roles":[{"code","name","apps":[app codes]}], "users":[{"name","fullName","designation","unit",
   --        "roles":[role codes]}]}. An application with an empty menu list gets the standard menu set.
   -- =================================================================================================

   e_bad_client exception;
   pragma exception_init(e_bad_client, -20601);
   e_bad_list exception;
   pragma exception_init(e_bad_list, -20602);
   e_user_conflict exception;
   pragma exception_init(e_user_conflict, -20603);
   e_not_test_client exception;
   pragma exception_init(e_not_test_client, -20604);

   -- prefix of the test clients that remove_client accepts (tests and dry runs only)
   co_test_client_prefix constant varchar2(10 char) := 'zz';

   -- the standard menu set of an application without a menu list (demo-ready T04): code|name|category, entries separated by ;
   co_standard_menus constant varchar2(400 char) :=
      'DASHBOARD|Dashboard|REPORT;MASTERS|Masters|MASTER;TRANSACTIONS|Transactions|TRANSACTION;'
      || 'APPROVALS|Approvals|APPROVAL;REPORTS|Reports|REPORT;SETUP|Setup|SETUP';

   -- loads the lists of client p_client_code (lower case, as the folder clients/<code>)
   procedure apply_lists(
      p_client_code in varchar2,
      p_lists       in clob
   );

   -- removes everything a load of a TEST client (code starting with co_test_client_prefix) created: activity, preferences,
   -- user roles, users, role access, roles, menus, applications. Refused for any other client.
   procedure remove_client(p_client_code in varchar2);
end ptl_loader_pkg;
/
