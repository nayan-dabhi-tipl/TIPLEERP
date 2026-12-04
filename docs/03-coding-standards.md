# 03 - Coding standards (summary)

The binding document is [standards/oracle-plsql-apex-coding-standards.pdf](standards/oracle-plsql-apex-coding-standards.pdf)
(builds on the Trivadis PL/SQL & SQL Coding Guidelines v4.4). This page summarises it for daily use.
Where this page and the PDF differ, the PDF wins. Module key of the core: `ptl` (a client's own objects use the client's prefix, D-072, D-087).

> **Mapping note (Phase 03b, D-072):** the module key was `dcm` and is now `ptl` (objects `dcm_*` became `ptl_*`, applications `DCM-MASTER` and `DCM-PORTAL` became `PTL-MASTER` and `PTL-PORTAL`, the demo applications became `DEMO-<CODE>`). The client's own objects keep the client prefix (`dcm_`). Older documents and the decision log keep the old names as history.

## Four core rules (review fails immediately)

1. Every table: named primary key on a sequence-backed `id`, named unique key on the business identifier,
   an index on every foreign key.
2. Surrogate `id` values never appear in business logic. Decisions use codes (`status_code = co_status_paid`).
3. No hardcoded values. Changeable values live in `ptl_config_param`, read through `ptl_config_pkg`.
4. Names follow the conventions below.

## Names

| Object | Pattern | Example in this project |
|---|---|---|
| Table | `ptl_<entity>` (singular) | `ptl_app`, `ptl_menu` |
| View | `ptl_<name>_v` | `ptl_user_app_v` |
| Package | `ptl_<domain>_pkg` | `ptl_portal_pkg` |
| Sequence | `<table>_seq` | `ptl_app_seq` |
| Audit trigger | `<table>_biu` | `ptl_app_biu` |
| Index | `<table>_idx<n>` | `ptl_menu_idx1` |
| Primary key | `ptl_pk_<entity>` | `ptl_pk_app` |
| Foreign key | `ptl_fk_<entity>_<ref_entity>` | `ptl_fk_menu_app` |
| Unique key | `ptl_uk_<entity>_<column>` | `ptl_uk_app_app_code` |
| Check | `ptl_ck_<entity>_<column>` | `ptl_ck_app_is_active` |

PL/SQL prefixes: `p_` parameter, `l_` local, `g_` package global (body only), `co_` constant, `c_` cursor,
`r_` record, `t_` collection, `e_` exception. Subprograms are `verb_noun`. Functions have no side effects.

## Tables

- `id number default <table>_seq.nextval not null`; no identity columns.
- Audit columns on business tables: `created_by`, `created_at`, `updated_by`, `updated_at`, `row_version`,
  filled by the `<table>_biu` compound trigger.
- A comment on every table and column. An index map comment at the top of each table script.
- Foreign key columns are `<parent>_id`; lookups referenced by code use the code column.
- One table bundle per file in `core/database/ddl/tables/`; later additions in `ddl/indexes/`, `sequences/`, `triggers/`.

## SQL and PL/SQL

- No `select *`; explicit insert column lists; ANSI joins; every table aliased and every column qualified.
- No positional `order by 1`; `exists` for existence checks; `coalesce` instead of `nvl`.
- Set-based statements; `bulk collect ... limit` and `forall` for volume; no commit inside a loop or a package.
- Named exceptions; expected errors handled where they can be acted on; unexpected errors logged with
  `ptl_log_pkg.log_error(p_module, p_message => sqlerrm, p_backtrace => dbms_utility.format_error_backtrace)` and
  re-raised. Never `when others then null`. No `dbms_output` in production code.
- Dynamic SQL: bind variables, `dbms_assert` for object names, statement built in a variable first.
- Formatting: lowercase, 3-space indent, no tabs, at most 120 characters per line, one column per line,
  named notation for calls with more than one parameter, types anchored with `%type`.

## APEX

- Page processes and validations call a package; no business rules in pages, dynamic actions or JavaScript.
- `row_version` used for optimistic locking on edited tables.
- Select lists return the id for storage, but conditions test codes.
- Collections only for temporary session data.

## AI-generated code

Held to the same standard. Give the tool this document. Check especially for: hardcoded ids, rates and emails;
`select *`, missing insert column lists, `nvl`; missing FK indexes and unnamed constraints;
`when others then null`; loops with commits; invented columns or APIs. Never paste production data or credentials.

## Review checklist

Use section 8 of the PDF before raising a review. Phase test plans include the automatic checks
(FK indexes, named constraints, comments, invalid objects) as tests DB-02 to DB-05.
