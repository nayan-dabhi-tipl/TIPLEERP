-- trigger ptl_app_schema_object_biu: audit columns (created_by, created_at, updated_by, updated_at, row_version).
-- The user comes from the identity seam ptl_session_pkg (database user when there is no APEX session).
-- create or replace: re-runnable; the table comes from upgrade 0018 (Phase 7 step 2b, D-175), so this runs after it.
create or replace trigger ptl_app_schema_object_biu
   for insert or update on ptl_app_schema_object
   compound trigger

   before each row is
      l_user varchar2(255 char);
   begin
      l_user := ptl_session_pkg.get_audit_user;
      if inserting then
         :new.created_by  := l_user;
         :new.created_at  := systimestamp;
         :new.row_version := 1;
      else
         :new.created_by  := :old.created_by;
         :new.created_at  := :old.created_at;
         :new.row_version := :old.row_version + 1;
      end if;
      :new.updated_by := l_user;
      :new.updated_at := systimestamp;
   end before each row;

end ptl_app_schema_object_biu;
/
