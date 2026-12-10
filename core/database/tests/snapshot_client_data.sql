-- ====================================================================================================
-- snapshot_client_data.sql - check C-07 (snapshot part): rows and one hash per client table (Phase 03b T39, D-087
-- rule 5).
-- For every table of class K and L of the registry (core/database/ptl_table_owner.csv): the row count and one hash, the
-- sum of ora_hash over the explicit column list below (so a column added later does not change the hash until it
-- is added
-- here; columns of the dictionary that are not listed are reported as UNCOVERED). Audit columns (row_version,
-- updated_by,
-- updated_at) are included. A BLOB is hashed as its length plus ora_hash of fixed 2000-byte chunks (standard_hash
-- does not
-- accept a BLOB, ORA-00902). Timestamps are written in UTC with fixed formats, so the hash does not depend on the
-- session.
-- core/tools/check_c07.sh stores the output as a snapshot and compares two snapshots; check_registry.py checks
-- that the table
-- list below equals the K and L tables of the registry. Read only; no exit at the end, so a test can roll back
-- afterwards.
-- Run as the portal schema in SQLcl, stdin closed:  sql -S -name <connection> @snapshot_client_data.sql
-- [BUSINESS] < /dev/null
-- With the argument BUSINESS the audit columns (created_*, updated_*, row_version) are left out of the hash (task T42).
-- Output: "CLIENT|<table>|<rows>|<hash>" per table, "ROW|<table>|<id>|<row hash>" per row of a class K table,
-- "UNCOVERED|<table>|<column>",
-- "END|client tables listed".
-- ====================================================================================================
set serveroutput on size unlimited
set feedback off
set verify off
set define on
column 1 new_value 1 noprint
select '' as "1" from dual where 1 = 0;
define p_mode = '&1'
declare
   co_chunk    constant pls_integer := 2000;
   -- BUSINESS: the audit columns are left out (a re-created row gets new audit values; the business data must be equal)
   co_business constant boolean := coalesce(upper('&p_mode'), '-') = 'BUSINESS';

   type t_cols is table of varchar2(4000 char) index by varchar2(128 char);
   l_manifest t_cols;
   l_class    t_cols;
   -- module-v1 (D-147): a table that holds core reference rows AND client rows is snapshot only for its client rows
   l_filter   t_cols;
   l_tables   sys.odcivarchar2list := sys.odcivarchar2list();

   procedure add_table(
      p_table   in varchar2,
      p_columns in varchar2,
      p_class   in varchar2,
      p_filter  in varchar2 default null
   ) is
   begin
      l_manifest(p_table) := p_columns;
      l_class(p_table) := p_class;
      l_filter(p_table) := coalesce(p_filter, '1 = 1');
      l_tables.extend;
      l_tables(l_tables.count) := p_table;
   end add_table;

   -- ora_hash is a SQL function: PL/SQL reaches it through a query
   function hash_of(p_text in varchar2) return number is
      l_hash number;
   begin
      select ora_hash(p_text) into l_hash from dual;
      return l_hash;
   end hash_of;

   -- sql expression of one column as text, independent of the session settings
   function column_expr(
      p_data_type in varchar2,
      p_column    in varchar2
   ) return varchar2 is
   begin
      return case
                when p_data_type like 'TIMESTAMP%' then
                   'to_char(sys_extract_utc("' || p_column || '"), ''YYYY-MM-DD"T"HH24:MI:SS.FF6'')'
                when p_data_type = 'DATE' then
                   'to_char("' || p_column || '", ''YYYY-MM-DD"T"HH24:MI:SS'')'
                else 'to_char("' || p_column || '")'
             end;
   end column_expr;

   procedure snapshot_table(p_table in varchar2) is
      l_expr      varchar2(32000 char);
      l_blob_col  varchar2(128 char);
      l_listed    varchar2(4000 char) := ',' || replace(l_manifest(p_table), ' ', '') || ',';
      l_count     number := 0;
      l_hash      number := 0;
      l_cur       sys_refcursor;
      l_key       varchar2(32000 char);
      l_key_id    number;
      l_id        number;
      l_row_hash  number;
      l_blob      blob;
      l_len       number;
      l_chunks    number;
      l_blob_hash number;
   begin
      for c in (select regexp_substr(l_manifest(p_table), '[^,]+', 1, level) as column_name
                  from dual
               connect by regexp_substr(l_manifest(p_table), '[^,]+', 1, level) is not null)
      loop
         declare
            l_type user_tab_cols.data_type%type;
         begin
            select utc.data_type into l_type from user_tab_cols utc
             where utc.table_name = p_table and utc.column_name = trim(c.column_name);
            if co_business
               and trim(c.column_name) in ('CREATED_BY', 'CREATED_AT', 'UPDATED_BY', 'UPDATED_AT', 'ROW_VERSION')
            then
               null;
            elsif l_type = 'BLOB' then
               if l_blob_col is not null then
                  raise_application_error(-20980, 'snapshot: more than one BLOB column in ' || p_table);
               end if;
               l_blob_col := trim(c.column_name);
            else
               l_expr := l_expr || case when l_expr is not null then q'[ || '|' || ]' end
                         || column_expr(l_type, trim(c.column_name));
            end if;
         exception
            when no_data_found then
               raise_application_error(-20981, 'snapshot: column ' || p_table || '.' || c.column_name
                                               || ' does not exist');
         end;
      end loop;
      if l_blob_col is null and l_class(p_table) = 'L' then
         execute immediate 'select count(*), coalesce(sum(ora_hash(' || l_expr || ')), 0) from '
            || dbms_assert.sql_object_name(p_table) into l_count, l_hash;
      elsif l_blob_col is null then
         -- class K: one ROW line per row (surrogate id and row hash), so that a later compare can tell which row changed
         open l_cur for 'select "ID", ora_hash(' || l_expr || ') from ' || dbms_assert.sql_object_name(p_table)
                        || ' where ' || l_filter(p_table) || ' order by "ID"';
         loop
            fetch l_cur into l_id, l_row_hash;
            exit when l_cur%notfound;
            l_count := l_count + 1;
            l_hash := l_hash + l_row_hash;
            dbms_output.put_line('ROW|' || p_table || '|' || l_id || '|' || l_row_hash);
         end loop;
         close l_cur;
      else
         open l_cur for 'select "ID", ' || l_expr || ', "' || l_blob_col || '" from '
                        || dbms_assert.sql_object_name(p_table);
         loop
            fetch l_cur into l_key_id, l_key, l_blob;
            exit when l_cur%notfound;
            l_len := coalesce(dbms_lob.getlength(l_blob), 0);
            l_chunks := ceil(l_len / co_chunk);
            l_blob_hash := 0;
            for i in 0 .. l_chunks - 1 loop
               l_blob_hash := l_blob_hash + hash_of(rawtohex(dbms_lob.substr(l_blob, co_chunk, i * co_chunk + 1)));
            end loop;
            l_count := l_count + 1;
            l_row_hash := hash_of(l_key || '|' || l_len || '|' || l_blob_hash);
            l_hash := l_hash + l_row_hash;
            dbms_output.put_line('ROW|' || p_table || '|' || l_key_id || '|' || l_row_hash);
         end loop;
         close l_cur;
      end if;
      dbms_output.put_line('CLIENT|' || p_table || '|' || l_count || '|' || l_hash);
      for u in (select utc.column_name
                  from user_tab_cols utc
                 where utc.table_name = p_table
                   and utc.hidden_column = 'NO'
                   and utc.virtual_column = 'NO'
                   and instr(l_listed, ',' || utc.column_name || ',') = 0
                 order by utc.column_id)
      loop
         dbms_output.put_line('UNCOVERED|' || p_table || '|' || u.column_name);
      end loop;
   end snapshot_table;

   function table_exists(p_table in varchar2) return boolean is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from user_tables
       where table_name = p_table;
      return l_count = 1;
   end table_exists;
begin
   -- the manifest: table and explicit column list (generated from the dictionary on 2026-12-04, then kept by hand)
   add_table('PTL_ACTIVITY_LOG',
      'ID,USER_ID,APP_ID,MENU_ID,PAGE_ALIAS,PAGE_TITLE,VISITED_AT',
      'L');
   add_table('PTL_APP',
      'ID,APP_CODE,APP_NAME,DESCRIPTION,APEX_APP_ALIAS,HOME_PAGE_ALIAS,ICON_CLASS,COLOR_HEX,'
      || 'DISPLAY_SEQ,IS_ACTIVE,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION',
      -- APP_GROUP_NAME (0009) is not listed: the pre-upgrade snapshot of an older schema has no such column; it is
      -- reported as a C-07 NOTE (UNCOVERED) and protected by the ROW hash of the other columns of each row
      'K');
   add_table('PTL_APP_LOGO',
      'ID,APP_CODE,VARIANT_CODE,FILE_NAME,MIME_TYPE,CONTENT,IMAGE_WIDTH,IMAGE_HEIGHT,CREATED_BY,CREATED_AT,'
      || 'UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K');
   add_table('PTL_BRAND_ASSET',
      'ID,ASSET_CODE,ASSET_NAME,FILE_NAME,MIME_TYPE,CONTENT,SHOW_ON_PLATE,CREATED_BY,CREATED_AT,'
      || 'UPDATED_BY,UPDATED_AT,ROW_VERSION',
      -- IMAGE_WIDTH and IMAGE_HEIGHT (0012) are not listed for the same reason as APP_GROUP_NAME of PTL_APP
      'K');
   add_table('PTL_CONFIG_PARAM',
      'ID,PARAM_CODE,PARAM_VALUE,DATA_TYPE,DESCRIPTION,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,'
      || 'ROW_VERSION',
      'K');
   add_table('PTL_CHANGE_LOG',
      'ID,CHANGED_AT,CHANGED_BY,SOURCE_CODE,TABLE_NAME,BUSINESS_KEY,ACTION_CODE,COLUMN_NAME,OLD_VALUE,NEW_VALUE',
      'L');
   add_table('PTL_ERROR_LOG',
      'ID,MODULE_NAME,ERROR_MESSAGE,ERROR_BACKTRACE,CONTEXT_INFO,LOGGED_BY,LOGGED_AT',
      'L');
   add_table('PTL_FEATURE',
      'ID,FEATURE_CODE,FEATURE_NAME,IS_ENABLED,DESCRIPTION,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,'
      || 'ROW_VERSION',
      'K');
   add_table('PTL_HOOK',
      'ID,HOOK_POINT_CODE,PROCEDURE_NAME,RUN_SEQ,IS_ENABLED,ON_ERROR_CODE,FAILURE_COUNT,LAST_ERROR,LAST_ELAPSED_MS,'
      || 'LAST_RUN_AT,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K');
   add_table('PTL_MENU',
      'ID,APP_ID,MENU_CODE,MENU_NAME,CATEGORY_CODE,APEX_PAGE_ALIAS,ICON_CLASS,DISPLAY_SEQ,IS_ACTIVE,'
      || 'CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K');
   add_table('PTL_MENU_CATEGORY',
      'ID,CATEGORY_CODE,CATEGORY_NAME,ICON_CLASS,DISPLAY_SEQ,CREATED_BY,CREATED_AT,UPDATED_BY,'
      || 'UPDATED_AT,ROW_VERSION',
      'K');
   add_table('PTL_ROLE',
      'ID,ROLE_CODE,ROLE_NAME,DESCRIPTION,IS_ACTIVE,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,'
      || 'ROW_VERSION',
      'K');
   add_table('PTL_ROLE_APP',
      'ID,ROLE_ID,APP_ID,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K');
   -- theme tables: rows of a CORE theme are core reference data (an upgrade may add, correct or retire them, D-147);
   -- only the rows of CLIENT themes are client configuration and compared strictly
   add_table('PTL_THEME',
      'ID,THEME_CODE,THEME_NAME,THEME_ORIGIN_CODE,IS_ACTIVE,DISPLAY_SEQ,DESIGN_PROFILE_CODE,CREATED_BY,CREATED_AT,'
      || 'UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K',
      q'[theme_origin_code = 'CLIENT']');
   add_table('PTL_THEME_VARIANT',
      'ID,THEME_CODE,MODE_CODE,LOGO_PLATE_CODE,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K',
      q'[theme_code in (select t.theme_code from ptl_theme t where t.theme_origin_code = 'CLIENT')]');
   add_table('PTL_THEME_VARIANT_TOKEN',
      'ID,THEME_CODE,MODE_CODE,TOKEN_CODE,TOKEN_VALUE,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,'
      || 'ROW_VERSION',
      'K',
      q'[theme_code in (select t.theme_code from ptl_theme t where t.theme_origin_code = 'CLIENT')]');
   add_table('PTL_THEME_DESIGN_TOKEN',
      'ID,THEME_CODE,MODE_CODE,TOKEN_CODE,TOKEN_VALUE,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K',
      q'[theme_code in (select t.theme_code from ptl_theme t where t.theme_origin_code = 'CLIENT')]');
   add_table('PTL_THEME_TOKEN',
      'ID,TOKEN_CODE,TOKEN_NAME,TOKEN_GROUP,CSS_VARIABLE,TOKEN_VALUE,DEFAULT_VALUE,DISPLAY_SEQ,'
      || 'CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K');
   add_table('PTL_USER',
      'ID,USER_NAME,FULL_NAME,EMAIL,DESIGNATION,UNIT_NAME,IS_ACTIVE,CREATED_BY,CREATED_AT,UPDATED_BY,'
      || 'UPDATED_AT,ROW_VERSION,PASSWORD_HASH,PASSWORD_SALT,PASSWORD_SCHEME,PASSWORD_ROUNDS,'
      || 'PASSWORD_CHANGED_AT,FAILED_LOGIN_COUNT,IS_LOCKED,LOCKED_AT,MUST_CHANGE_PASSWORD',
      'K');
   add_table('PTL_USER_PREF',
      'ID,USER_ID,APP_ID,POSITION_CODE,DISPLAY_CODE,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,'
      || 'ROW_VERSION',
      'K');
   add_table('PTL_USER_THEME_PREF',
      'ID,USER_NAME,THEME_CODE,MODE_CODE,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K');
   add_table('PTL_USER_ROLE',
      'ID,USER_ID,ROLE_ID,CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION',
      'K');
   for i in 1 .. l_tables.count loop
      if table_exists(l_tables(i)) then
         snapshot_table(l_tables(i));
      end if;
   end loop;
   dbms_output.put_line('END|client tables listed');
end;
/
