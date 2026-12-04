-- expect-rule: client-destructive 5
-- expect-rule: client-destructive 6
-- expect-rule: foreign-object 7
-- expect-rule: foreign-object 8
drop table ptl_user purge;
delete from ptl_activity_log;
create table acme_other (id number);
select count(*) from acme_user;
