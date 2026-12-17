-- module_version: 1.13.0
-- ====================================================================================================
-- 0021_app_source.sql - Phase 7B (D-180): where the source of an application is kept.
-- ptl_app.source_code: REPO (its APEX source is in the repository: every application from before this script and
-- every one added with add_repo_app) or PORTAL (made or linked by Register application, not in the repository).
-- core/tools/pull_app.py copies a PORTAL application into the repository and makes it REPO, with the time and the
-- folder. The default gives every existing row REPO; no row is updated (D-087 rule 5.2).
-- ====================================================================================================
alter table ptl_app add (
   source_code    varchar2(10 char) default 'REPO' not null,
   last_pulled_on timestamp with local time zone,
   repo_path      varchar2(255 char)
);

alter table ptl_app add constraint ptl_ck_app_source_code check (source_code in ('REPO', 'PORTAL'));

comment on column ptl_app.source_code is
   'Where the APEX source is kept (D-180): REPO = in the repository, PORTAL = only in the database until pull_app.py.';
comment on column ptl_app.last_pulled_on is
   'Time of the last export into the repository with core/tools/pull_app.py; null when it was never pulled.';
comment on column ptl_app.repo_path is 'Folder of the pulled application, relative to the repository.';
