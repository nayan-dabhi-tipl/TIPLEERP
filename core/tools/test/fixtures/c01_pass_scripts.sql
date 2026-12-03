-- expect: PASS
-- A script that only touches ptl_ objects and dictionary views.
create table ptl_zz_ok (id number);
select count(*) from user_tables where table_name like 'PTL%';
select 'drop table ptl_user' from dual;
drop table ptl_zz_ok purge;
