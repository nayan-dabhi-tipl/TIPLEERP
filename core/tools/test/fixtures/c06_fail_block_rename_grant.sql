-- expect-rule: anonymous-block 6
-- expect-rule: alter-rename 10
-- expect-rule: grant 11
-- expect-rule: sqlplus-command 12
-- module_version: 9.9.9
begin
   null;
end;
/
alter table ptl_app rename to ptl_app_old;
grant select on ptl_app to public;
host rm -rf x
