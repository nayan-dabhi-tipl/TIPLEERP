-- expect: PASS
-- module_version: 9.9.9
-- adds-rows: ptl_config_param
-- A script that uses only allowed statements: it must pass.
create table ptl_zz_fixture (
   id number,
   note varchar2(100 char)
);
alter table ptl_app add (zz_note varchar2(10 char));
create index ptl_zz_fixture_idx1 on ptl_zz_fixture (note);
create sequence ptl_zz_fixture_seq;
comment on table ptl_zz_fixture is 'fixture; the words drop table ptl_app in a comment or a string are not a statement';
insert into ptl_zz_fixture (id, note) values (1, 'delete from ptl_user; drop table ptl_app');
merge into ptl_config_param t
using (select 'ZZ_FX' as param_code, 'x' as param_value, 'VARCHAR2' as data_type, 'd' as description from dual) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);
update ptl_config_param set description = 'a core-owned column' where param_code = 'ZZ_FX';
create or replace view ptl_zz_fixture_v as select id from ptl_zz_fixture;
-- c06-allow: widen the column only grows from 100 to 200 characters
alter table ptl_zz_fixture modify (note varchar2(200 char));
-- c06-allow: block one-time data migration, reviewed by a person
begin
   null;
end;
/
commit;
