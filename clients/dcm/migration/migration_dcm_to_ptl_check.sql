-- ====================================================================================================
-- migration_dcm_to_ptl_check.sql - checks of the one-time migration (Phase 03b T17). Read-only.
-- Run:  sql -S -name TIPLERP @database/tests/migration_dcm_to_ptl_check.sql < /dev/null
-- For every table: row count and hash of all columns of ptl_<t> equal the dcm_<t> table, with the three mapped
-- columns mapped on the source side (ptl_app.apex_app_alias, ptl_config_param.param_value of PORTAL_APP_ALIAS,
-- ptl_theme_token.css_variable). Also: password hashes equal, sequences above the maximum id, no invalid object,
-- the audit triggers enabled. Output: one line per check, "MG-nn  PASS|FAIL  text", and a summary line.
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set verify off
declare
   l_pass pls_integer := 0;
   l_fail pls_integer := 0;
   l_n    number;
   l_src  number;
   l_dst  number;
   l_hs   number;
   l_hd   number;
   l_i    pls_integer := 0;

   procedure report(
      p_ok   in boolean,
      p_text in varchar2
   ) is
   begin
      l_i := l_i + 1;
      if p_ok then
         l_pass := l_pass + 1;
      else
         l_fail := l_fail + 1;
      end if;
      dbms_output.put_line('MG-' || to_char(l_i, 'fm00') || '  ' || case when p_ok then 'PASS' else 'FAIL' end
         || '  ' || p_text);
   end report;

   -- expression of one column; the source side applies the mapping
   function col_expr(
      p_table  in varchar2,
      p_column in varchar2,
      p_type   in varchar2,
      p_source in boolean
   ) return varchar2 is
   begin
      if p_type = 'BLOB' then
         return 'to_char(coalesce(dbms_lob.getlength("' || p_column || '"), 0))';
      elsif p_source and p_table = 'APP' and p_column = 'APEX_APP_ALIAS' then
         return q'[to_char(case when "APEX_APP_ALIAS" = 'DCM-PORTAL' then 'PTL-PORTAL' ]'
             || q'[when "APEX_APP_ALIAS" = 'DCM-MASTER' then 'PTL-MASTER' ]'
             || q'[else 'DEMO-' || substr("APEX_APP_ALIAS", 5) end)]';
      elsif p_source and p_table = 'CONFIG_PARAM' and p_column = 'PARAM_VALUE' then
         return q'[to_char(case when "PARAM_CODE" = 'PORTAL_APP_ALIAS' then 'PTL-PORTAL' else "PARAM_VALUE" end)]';
      elsif p_source and p_table = 'THEME_TOKEN' and p_column = 'CSS_VARIABLE' then
         return q'[to_char(replace("CSS_VARIABLE", '--dcm-', '--ptl-'))]';
      end if;
      return 'to_char("' || p_column || '")';
   end col_expr;

   procedure measure(
      p_table  in varchar2,
      p_prefix in varchar2,
      p_source in boolean,
      p_count  out number,
      p_hash   out number
   ) is
      l_expr varchar2(32000 char);
   begin
      for c in (select column_name, data_type
                  from user_tab_cols
                 where table_name = 'PTL_' || p_table
                   and hidden_column = 'NO'
                   and virtual_column = 'NO'
                 order by column_id)
      loop
         l_expr := l_expr || case when l_expr is not null then q'[ || '|' || ]' end
                   || col_expr(p_table, c.column_name, c.data_type, p_source);
      end loop;
      execute immediate 'select count(*), coalesce(sum(ora_hash(' || l_expr || ')), 0) from '
         || dbms_assert.sql_object_name(upper(p_prefix) || '_' || p_table)
         into p_count, p_hash;
   end measure;
begin
   for t in (select substr(table_name, 5) as short_name
               from user_tables
              where table_name like 'PTL\_%' escape '\'
                and table_name not like 'PTL\_INSTALL%' escape '\'
                and exists (select 1 from user_tables d where d.table_name = 'DCM_' || substr(table_name, 5))
              order by table_name)
   loop
      measure(t.short_name, 'dcm', true, l_src, l_hs);
      measure(t.short_name, 'ptl', false, l_dst, l_hd);
      report(l_src = l_dst and l_hs = l_hd,
         'ptl_' || lower(t.short_name) || ': rows ' || l_dst || ' (source ' || l_src || '), hash '
         || case when l_hs = l_hd then 'equal' else 'DIFFERENT' end);
   end loop;

   select count(*) into l_n
     from ptl_user p
     join dcm_user d on d.user_name = p.user_name
    where coalesce(p.password_hash, '-') = coalesce(d.password_hash, '-')
      and coalesce(p.password_salt, '-') = coalesce(d.password_salt, '-')
      and coalesce(p.password_rounds, -1) = coalesce(d.password_rounds, -1);
   select count(*) into l_src from dcm_user;
   report(l_n = l_src, 'password hash, salt and rounds equal for all ' || l_src || ' users (' || l_n || ' equal)');

   select count(*) into l_n
     from user_sequences s
     join user_tables t on s.sequence_name = t.table_name || '_SEQ'
    where t.table_name like 'PTL\_%' escape '\';
   l_src := 0;
   for r in (select t.table_name, s.sequence_name, s.last_number
               from user_tables t
               join user_sequences s on s.sequence_name = t.table_name || '_SEQ'
              where t.table_name like 'PTL\_%' escape '\')
   loop
      execute immediate 'select coalesce(max(id), 0) from ' || dbms_assert.sql_object_name(r.table_name) into l_dst;
      if r.last_number > l_dst then
         l_src := l_src + 1;
      end if;
   end loop;
   report(l_src = l_n, 'every ptl_ sequence is above the maximum id (' || l_src || ' of ' || l_n || ')');

   select count(*) into l_n from user_objects where status <> 'VALID';
   report(l_n = 0, 'invalid objects in the schema: ' || l_n);

   select count(*) into l_n from user_triggers where trigger_name like 'PTL\_%\_BIU' escape '\' and status = 'ENABLED';
   select count(*) into l_src from user_triggers where trigger_name like 'PTL\_%\_BIU' escape '\';
   report(l_n = l_src and l_n > 0, 'audit triggers enabled: ' || l_n || ' of ' || l_src);

   select count(*) into l_n from ptl_app where apex_app_alias like 'DCM-%';
   report(l_n = 0, 'no ptl_app alias starts with DCM-: ' || l_n);

   select count(*) into l_n from ptl_config_param where param_code = 'PORTAL_APP_ALIAS' and param_value = 'PTL-PORTAL';
   report(l_n = 1, 'PORTAL_APP_ALIAS = PTL-PORTAL');

   dbms_output.put_line('MIGRATION CHECK: ' || l_pass || ' PASS, ' || l_fail || ' FAIL');
end;
/
exit
