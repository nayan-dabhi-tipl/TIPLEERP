-- module_version: 1.9.0
-- adds-rows: ptl_config_param
-- ====================================================================================================
-- 0016_app_registration_status.sql - Phase 4 (B1): application registration, status model and planned schema
-- names (D-170, D-171, D-172).
-- 1. ptl_app: lifecycle_code (REGISTERED, PROVISIONING, SETUP, LIVE, DISABLED, ARCHIVED, FAILED) with a status
--    message, the reserved or linked APEX application id, the planned schema name and who registered the
--    application and made it live, and when.
-- 2. ptl_app.status_code (virtual): the status every reader uses. It is lifecycle_code, or for a row from before
--    1.9.0 (lifecycle_code null) LIVE when is_active = Y and DISABLED when N. So no existing row is changed by
--    this script (D-087 rule 5.2): an old active row without an APEX application stays LIVE and keeps opening the
--    Coming soon page, as before. The console writes lifecycle_code at the first status change of a row.
-- 3. Trigger ptl_app_status_biu keeps is_active in step (D-170): is_active = N exactly for DISABLED and ARCHIVED,
--    so every reader of is_active keeps working. A change of is_active alone (application form, loader) moves
--    LIVE to DISABLED and DISABLED back to LIVE.
-- 4. Parameter APP_ID_RANGE (inserted only when missing).
-- Nothing is dropped; no schema and no APEX application is created (that is phase 7, ptl_registry_pkg).
-- ====================================================================================================

-- ---------------------------------------------------------------- 1. and 2. ptl_app columns
alter table ptl_app add (
   lifecycle_code varchar2(20 char),
   status_message varchar2(1000 char),
   apex_app_id    number(10),
   schema_name    varchar2(30 char),
   registered_by  varchar2(255 char),
   registered_on  timestamp with local time zone,
   live_by        varchar2(255 char),
   live_on        timestamp with local time zone
);

alter table ptl_app add (
   status_code varchar2(20 char) generated always as (
      cast(coalesce(lifecycle_code, case when is_active = 'N' then 'DISABLED' else 'LIVE' end) as varchar2(20 char))
   ) virtual
);

alter table ptl_app add constraint ptl_ck_app_lifecycle_code check (
   lifecycle_code in ('REGISTERED', 'PROVISIONING', 'SETUP', 'LIVE', 'DISABLED', 'ARCHIVED', 'FAILED')
);
alter table ptl_app add constraint ptl_uk_app_apex_app_id unique (apex_app_id);
-- not unique: a linked APEX application (D-172) names the schema that owns it, which several applications may share;
-- ptl_registry_pkg plans every ERP_<NAME> schema unique (D-171)
create index ptl_ix_app_schema_name on ptl_app (schema_name);

comment on column ptl_app.lifecycle_code is
   'Stored status (D-170), written by ptl_registry_pkg; null for a row from before 1.9.0 (status from is_active).';
comment on column ptl_app.status_code is
   'Status read by every check (D-170): lifecycle_code, else LIVE or DISABLED from is_active. Only LIVE is open to users.';
comment on column ptl_app.status_message is 'What happens next or what went wrong, shown in the Admin Console.';
comment on column ptl_app.apex_app_id is
   'APEX application id reserved at registration from APP_ID_RANGE or of the linked application (D-171, D-172).';
comment on column ptl_app.schema_name is
   'Planned (in phase 7 created) schema of the application, ERP_<NAME> (D-171). Null for rows from before 1.9.0.';
comment on column ptl_app.registered_by is 'User who registered the application; null for rows from before 1.9.0.';
comment on column ptl_app.registered_on is 'Time the application was registered; null for rows from before 1.9.0.';
comment on column ptl_app.live_by is 'User who made the application live.';
comment on column ptl_app.live_on is 'Time the application went live.';

-- ---------------------------------------------------------------- 3. status and is_active in step
-- trigger ptl_app_status_biu: is_active from the status (D-170); a change of is_active alone moves the status.
create or replace trigger ptl_app_status_biu
   before insert or update on ptl_app
   for each row
declare
   l_old_status varchar2(20 char);
begin
   if updating
      and coalesce(:new.lifecycle_code, '-') = coalesce(:old.lifecycle_code, '-')
      and :new.lifecycle_code is not null
      and :new.is_active <> :old.is_active
   then
      l_old_status := :old.lifecycle_code;
      if :new.is_active = 'N' and l_old_status = 'LIVE' then
         :new.lifecycle_code := 'DISABLED';
      elsif :new.is_active = 'Y' and l_old_status = 'DISABLED' then
         :new.lifecycle_code := 'LIVE';
      end if;
   end if;
   if :new.lifecycle_code is not null then
      :new.is_active := case when :new.lifecycle_code in ('DISABLED', 'ARCHIVED') then 'N' else 'Y' end;
   end if;
end ptl_app_status_biu;
/

-- ---------------------------------------------------------------- 4. parameters (only when missing)
merge into ptl_config_param t
using (
   select 'APP_ID_RANGE' as param_code, '1110-1199' as param_value, 'VARCHAR2' as data_type,
          'APEX application ids reserved for new applications at registration, as first-last (D-171).'
             as description
     from dual
) s
   on (t.param_code = s.param_code)
 when not matched then
   insert (param_code, param_value, data_type, description)
   values (s.param_code, s.param_value, s.data_type, s.description);
