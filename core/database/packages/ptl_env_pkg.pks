create or replace package ptl_env_pkg is
   -- =================================================================================================
   -- ptl_env_pkg - the environment values of this installation (Phase 7 step 2a, D-176), kept in ptl_env_config.
   -- Every environment value (workspace, schemas, application ids, tablespace, versions, provisioning limits) is read
   -- through get / get_number; no other code reads them any other way and no code holds them as literals.
   --   detect            fills or refreshes the DETECTED keys from the dictionary and the APEX views; never changes a
   --                     key the Module Admin set (ADMIN_SET), a shipped default (DEFAULT) or a robot value (ROBOT).
   --   load_robot_config copies the provisioning robot's own limits (its get_config) into ROBOT rows, read only here;
   --                     the robot's table stays the only place where they can be changed (by the DB administrator).
   --   refresh_all       detect + load_robot_config; never raises (errors are logged); called by install_core.sql,
   --                     the upgrade runner after every upgrade and the Admin Console button Re-detect.
   -- No commit: the caller controls the transaction.
   -- =================================================================================================

   -- keys
   co_db_name             constant varchar2(60 char) := 'DB_NAME';
   co_db_version          constant varchar2(60 char) := 'DB_VERSION';
   co_db_cloud_service    constant varchar2(60 char) := 'DB_CLOUD_SERVICE';
   co_db_region           constant varchar2(60 char) := 'DB_REGION';
   co_db_service          constant varchar2(60 char) := 'DB_SERVICE_NAME';
   co_portal_schema       constant varchar2(60 char) := 'PORTAL_SCHEMA';
   co_default_tablespace  constant varchar2(60 char) := 'DEFAULT_TABLESPACE';
   co_instance_url        constant varchar2(60 char) := 'INSTANCE_URL';
   co_apex_version        constant varchar2(60 char) := 'APEX_VERSION';
   co_workspace_name      constant varchar2(60 char) := 'WORKSPACE_NAME';
   co_workspace_id        constant varchar2(60 char) := 'WORKSPACE_ID';
   co_master_app_id       constant varchar2(60 char) := 'MASTER_APP_ID';
   co_portal_app_id       constant varchar2(60 char) := 'PORTAL_APP_ID';
   co_admin_app_id        constant varchar2(60 char) := 'ADMIN_APP_ID';
   co_starter_app_id      constant varchar2(60 char) := 'STARTER_APP_ID';
   co_app_schema_prefix   constant varchar2(60 char) := 'APP_SCHEMA_PREFIX';
   co_app_schema_quota_mb constant varchar2(60 char) := 'APP_SCHEMA_QUOTA_MB';
   co_app_id_range        constant varchar2(60 char) := 'APP_ID_RANGE';
   -- tuning of registration, provisioning and the health check (0020, D-178); shipped defaults, editable
   co_health_stuck_minutes constant varchar2(60 char) := 'HEALTH_STUCK_MINUTES';
   co_sample_alias_prefix  constant varchar2(60 char) := 'SAMPLE_APP_ALIAS_PREFIX';
   co_provision_poll_s     constant varchar2(60 char) := 'PROVISION_POLL_SECONDS';
   co_provision_grace_s    constant varchar2(60 char) := 'PROVISION_START_GRACE_SECONDS';
   co_remove_wait_s        constant varchar2(60 char) := 'REMOVE_WAIT_SECONDS';
   co_remove_grace_s       constant varchar2(60 char) := 'REMOVE_START_GRACE_SECONDS';
   co_remove_check_s       constant varchar2(60 char) := 'REMOVE_CHECK_SECONDS';
   co_preview_delay_ms     constant varchar2(60 char) := 'REGISTER_PREVIEW_DELAY_MS';
   -- theme suggestion from the logo (0022, D-181); shipped defaults, editable
   co_logo_suggestions       constant varchar2(60 char) := 'LOGO_THEME_SUGGESTIONS';
   co_logo_min_contrast      constant varchar2(60 char) := 'LOGO_THEME_MIN_CONTRAST';
   co_logo_max_image_kb      constant varchar2(60 char) := 'LOGO_THEME_MAX_IMAGE_KB';
   co_logo_sample_px         constant varchar2(60 char) := 'LOGO_THEME_SAMPLE_PX';
   co_logo_min_alpha         constant varchar2(60 char) := 'LOGO_THEME_MIN_ALPHA_PCT';
   co_logo_max_colours       constant varchar2(60 char) := 'LOGO_THEME_MAX_COLOURS';
   co_logo_source_colours    constant varchar2(60 char) := 'LOGO_THEME_SOURCE_COLOURS';
   co_logo_scheme_style      constant varchar2(60 char) := 'LOGO_THEME_SCHEME_STYLE';
   co_logo_contrast_level    constant varchar2(60 char) := 'LOGO_THEME_CONTRAST_LEVEL';
   co_logo_min_chroma        constant varchar2(60 char) := 'LOGO_THEME_MIN_CHROMA_PCT';
   co_logo_difference        constant varchar2(60 char) := 'LOGO_THEME_MIN_DIFFERENCE_DEG';
   -- environment type and security (0026, D-182); shipped defaults, editable
   co_env_type               constant varchar2(60 char) := 'ENV_TYPE';
   co_sec_hash_iterations    constant varchar2(60 char) := 'SECURITY_HASH_ITERATIONS';
   co_sec_max_failed         constant varchar2(60 char) := 'SECURITY_MAX_FAILED_LOGINS';
   co_sec_lock_minutes       constant varchar2(60 char) := 'SECURITY_LOCK_MINUTES';
   co_sec_min_length         constant varchar2(60 char) := 'SECURITY_PASSWORD_MIN_LENGTH';
   co_sec_classes            constant varchar2(60 char) := 'SECURITY_PASSWORD_CLASSES';
   co_sec_history            constant varchar2(60 char) := 'SECURITY_PASSWORD_HISTORY';
   co_sec_expiry_days        constant varchar2(60 char) := 'SECURITY_PASSWORD_EXPIRY_DAYS';
   co_sec_signin_log_days    constant varchar2(60 char) := 'SECURITY_SIGNIN_LOG_DAYS';
   co_sec_signin_purge_rows  constant varchar2(60 char) := 'SECURITY_SIGNIN_PURGE_ROWS';
   co_sec_demo_prefix        constant varchar2(60 char) := 'SECURITY_DEMO_USER_PREFIX';
   -- fix round 1 (TP1-08): time zone in which every page shows times (region name, for example Asia/Kolkata)
   co_display_time_zone      constant varchar2(60 char) := 'DISPLAY_TIME_ZONE';
   co_none                   constant varchar2(10 char) := 'NONE';   -- no class / no prefix
   co_env_prod               constant varchar2(10 char) := 'PROD';
   co_robot_owner         constant varchar2(60 char) := 'ROBOT_OWNER';
   co_robot_status        constant varchar2(60 char) := 'ROBOT_STATUS';
   co_robot_prefix        constant varchar2(60 char) := 'ROBOT_ALLOWED_SCHEMA_PREFIX';
   co_robot_max_quota_mb  constant varchar2(60 char) := 'ROBOT_MAX_QUOTA_MB';
   co_robot_workspace     constant varchar2(60 char) := 'ROBOT_ALLOWED_WORKSPACE';
   co_robot_grantee       constant varchar2(60 char) := 'ROBOT_PROXY_GRANTEE';

   -- sources
   co_source_detected  constant varchar2(10 char) := 'DETECTED';
   co_source_admin_set constant varchar2(10 char) := 'ADMIN_SET';
   co_source_robot     constant varchar2(10 char) := 'ROBOT';
   co_source_default   constant varchar2(10 char) := 'DEFAULT';

   -- ROBOT_STATUS values
   co_robot_ok            constant varchar2(20 char) := 'REACHABLE';
   co_robot_not_installed constant varchar2(20 char) := 'NOT_INSTALLED';
   co_robot_error         constant varchar2(20 char) := 'ERROR';

   co_err_missing     constant pls_integer := -20180;
   co_err_invalid     constant pls_integer := -20181;
   co_err_not_allowed constant pls_integer := -20182;
   co_err_prod        constant pls_integer := -20183;

   e_missing exception;
   pragma exception_init(e_missing, -20180);
   e_invalid exception;
   pragma exception_init(e_invalid, -20181);
   e_not_allowed exception;
   pragma exception_init(e_not_allowed, -20182);
   e_prod exception;
   pragma exception_init(e_prod, -20183);

   -- the value of p_key; raises -20180 with what to do when the key is missing or empty (p_required Y)
   function get(
      p_key      in varchar2,
      p_required in varchar2 default 'Y'
   ) return varchar2;

   -- the value of p_key as a number; raises -20180 when missing, -20181 when it is not a number
   function get_number(p_key in varchar2) return number;

   -- first (p_part 1) or last (p_part 2) number of a RANGE key such as APP_ID_RANGE; -20181 when malformed
   function get_range_part(
      p_key  in varchar2,
      p_part in pls_integer
   ) return number;

   -- Y when ENV_TYPE is PROD, else N
   function is_prod return varchar2;

   -- for demo data scripts and tools: raises -20183 when ENV_TYPE is PROD; p_what names what was refused
   procedure assert_not_prod(p_what in varchar2);

   -- active ERP_ADMIN users that can still sign in when ENV_TYPE is PROD (password set, no demo user), without
   -- p_except_user
   function real_admin_count(p_except_user in varchar2 default null) return pls_integer;

   -- the environment badge of the headers (escaped markup, route R3, D-063); null in PROD
   function get_env_badge_html return varchar2;

   -- Fix round 1 (TP1-08): the APEX session shows times in DISPLAY_TIME_ZONE. Called by the application process
   -- PTL_TIME_ZONE (Before Header, every page of every application); sets the session time zone only when it differs,
   -- so every later request of the session (also Ajax) converts the columns of type timestamp with local time zone.
   -- A missing key changes nothing; a stored value that is no time zone is logged and ignored.
   procedure apply_session_time_zone;

   procedure detect;

   procedure load_robot_config;

   -- detect + load_robot_config; never raises: an error is logged with ptl_log_pkg and returned as text (null = OK)
   function refresh_all return varchar2;

   -- the installer's application id base (install_core.sql): APP_ID_RANGE becomes base + 10 to base + 99 (D-078)
   -- while it still holds a shipped or installer default (source DEFAULT); a value the Module Admin set is kept
   procedure apply_app_id_base(p_base in number);

   -- Admin Console (Module Admin only): a new value for an editable key, validated, written to the change log;
   -- the source becomes ADMIN_SET
   procedure set_value(
      p_key   in varchar2,
      p_value in varchar2
   );

   -- Admin Console button Re-detect (Module Admin only); raises when refresh_all reports an error
   procedure redetect;

   -- Admin Console status line of the robot (escaped markup, route R3, D-063)
   procedure render_robot_status;
end ptl_env_pkg;
/
