-- _run_if_missing.sql - runs one DDL script only when its object does not exist yet, so that an install
-- script can be run again on an installed schema (Phase 03b T22).
-- Usage: @@_run_if_missing.sql <TABLE|CONSTRAINT> <object name> <script>
-- The script path is relative to this folder. Define is switched on here and off again at the end (the install scripts
-- run with define off); the DDL files contain no ampersand.
set define on
column p_script new_value p_script noprint
select case when count(*) = 0 then '&3' else '_skip.sql' end as p_script
  from (select table_name as object_name
          from user_tables
         where table_name = upper('&2') and upper('&1') = 'TABLE'
        union all
        select constraint_name
          from user_constraints
         where constraint_name = upper('&2') and upper('&1') = 'CONSTRAINT');
@@&p_script
set define off
