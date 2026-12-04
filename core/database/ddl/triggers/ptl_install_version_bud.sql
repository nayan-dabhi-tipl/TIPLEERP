-- trigger ptl_install_version_bud: the version history is insert only; a row is never changed or removed.
-- create or replace: re-runnable, run by the install scripts after the table.
create or replace trigger ptl_install_version_bud
   before update or delete on ptl_install_version
begin
   raise_application_error(-20310, 'ptl_install_version is insert only: a row is never updated or deleted');
end ptl_install_version_bud;
/
