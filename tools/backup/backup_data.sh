#!/usr/bin/env bash
# backup_data.sh - INSERT scripts of every table of one prefix (ids kept), row_counts.csv and 99_load_all.sql.
# Usage: bash tools/backup/backup_data.sh <prefix> <backup folder>      (called by backup_all.sh)
# The folder holds password hashes: mode 700, never share it.
set -euo pipefail
prefix="${1:?prefix}"; dest="${2:?backup folder}"
sqlcl="$HOME/oracle/dbhome/bin/sql"
out="$dest/data"
mkdir -p "$out" && chmod 700 "$out"
pfx="$(printf '%s' "$prefix" | tr a-z A-Z)"

# 1. table list in foreign-key order (parents first)
cat > "$out/_order.sql" <<SQL
set heading off feedback off pagesize 0 linesize 200 trimspool on
with edges as (
   select p.table_name as parent_t, c.table_name as child_t
     from user_constraints c
     join user_constraints p on p.constraint_name = c.r_constraint_name
    where c.constraint_type = 'R' and c.table_name <> p.table_name
),
tabs as (
   select table_name from user_tables
    where table_name like '${pfx}\_%' escape '\' and table_name not like '%ZZ%' and temporary = 'N'
),
depth as (
   select child_t as table_name, max(level) as lvl
     from edges
    start with parent_t not in (select child_t from edges)
  connect by nocycle parent_t = prior child_t
    group by child_t
)
select t.table_name from tabs t left join depth d on d.table_name = t.table_name
 order by coalesce(d.lvl, 0), t.table_name;
exit
SQL
"$sqlcl" -S -name TIPLERP @"$out/_order.sql" | sed 's/[[:space:]]*$//' | grep -E '^[A-Z0-9_$]+$' > "$out/_tables.txt"

# 2. one insert file per table, then the counts
: > "$out/_export.sql"
{
   echo "set feedback off termout on heading off pagesize 0 linesize 32767 trimspool on long 2000000 numwidth 20"
   echo "set sqlformat insert"
} >> "$out/_export.sql"
while read -r t; do
   lt="$(printf '%s' "$t" | tr A-Z a-z)"
   {
      echo "spool $out/$lt.sql"
      echo "select * from $t order by 1;"
      echo "spool off"
   } >> "$out/_export.sql"
done < "$out/_tables.txt"
echo "exit" >> "$out/_export.sql"
"$sqlcl" -S -name TIPLERP @"$out/_export.sql" > "$dest/data.log" 2>&1

# 3. counts (taken in the same step) and the load script
{
   echo "set heading off feedback off pagesize 0 linesize 200 trimspool on"
   echo "select 'table,rows' from dual;"
   while read -r t; do
      echo "select lower('$t') || ',' || count(*) from $t;"
   done < "$out/_tables.txt"
   echo "exit"
} > "$out/_counts.sql"
"$sqlcl" -S -name TIPLERP @"$out/_counts.sql" | sed 's/[[:space:]]*$//' | grep -E '^[a-z_0-9$]+,[0-9]+$|^table,rows$' > "$out/row_counts.csv"
{
   echo "-- loads the data files in foreign-key order; ends with commit"
   echo "set define off"
   while read -r t; do echo "@$(printf '%s' "$t" | tr A-Z a-z).sql"; done < "$out/_tables.txt"
   echo "commit;"
} > "$out/99_load_all.sql"
rm -f "$out/_order.sql" "$out/_export.sql" "$out/_counts.sql"
chmod 600 "$out"/*
