-- ====================================================================================================
-- table : dcm_activity_log
-- note  : Exempt from business key and audit columns: append-only log (see exemption list in CLAUDE.md).
-- index map:
--    dcm_activity_log_idx1 : app_id (fk to dcm_app)
--    dcm_activity_log_idx2 : menu_id (fk to dcm_menu)
--    dcm_activity_log_idx3 : user_id, visited_at (fk to dcm_user, and recent pages per user)
-- ====================================================================================================
create sequence dcm_activity_log_seq;

create table dcm_activity_log (
   id         number default dcm_activity_log_seq.nextval not null,
   user_id    number                                     not null,
   app_id     number                                     not null,
   menu_id    number,
   page_alias varchar2(255 char)                         not null,
   page_title varchar2(400 char)                         not null,
   visited_at timestamp with local time zone default systimestamp not null,
   constraint dcm_pk_activity_log primary key (id),
   constraint dcm_fk_activity_log_user foreign key (user_id)
      references dcm_user (id),
   constraint dcm_fk_activity_log_app foreign key (app_id)
      references dcm_app (id),
   constraint dcm_fk_activity_log_menu foreign key (menu_id)
      references dcm_menu (id)
);

create index dcm_activity_log_idx1 on dcm_activity_log (app_id);
create index dcm_activity_log_idx2 on dcm_activity_log (menu_id);
create index dcm_activity_log_idx3 on dcm_activity_log (user_id, visited_at);

comment on table dcm_activity_log is
   'Pages opened by users. Feeds Recent pages and Most used applications. Purged by retention days.';
comment on column dcm_activity_log.id is 'Surrogate key. Used only for joins and foreign keys.';
comment on column dcm_activity_log.user_id is 'User who opened the page.';
comment on column dcm_activity_log.app_id is 'Application of the page.';
comment on column dcm_activity_log.menu_id is 'Menu entry opened. Null for pages without a menu entry.';
comment on column dcm_activity_log.page_alias is 'APEX page alias that was opened.';
comment on column dcm_activity_log.page_title is 'Page title shown in Recent pages.';
comment on column dcm_activity_log.visited_at is 'Time the page was opened.';
