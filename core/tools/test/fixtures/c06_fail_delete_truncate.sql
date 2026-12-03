-- expect-rule: c01-client-destructive 6
-- expect-rule: delete 6
-- expect-rule: c01-client-destructive 7
-- expect-rule: truncate 7
-- module_version: 9.9.9
delete from ptl_user where user_name = 'X';
truncate table ptl_menu;
