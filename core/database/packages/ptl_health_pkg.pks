create or replace package ptl_health_pkg is
   -- =================================================================================================
   -- ptl_health_pkg - the health check of the applications, their schemas and App IDs (Phase 6, D-177).
   -- Read only on everything it checks: it never creates, changes, grants or drops an application, a schema or an
   -- APEX application. It runs on demand in the Admin Console page request (no job). Every value of the environment
   -- comes from ptl_env_pkg (workspace, portal schema, core application ids, APP_ID_RANGE, APP_SCHEMA_PREFIX).
   -- A run (run_check) writes one ptl_health_run row and replaces the findings of the previous run
   -- (ptl_health_finding). Findings, each with a type, the object, a severity, an explanation and an action:
   --    UNREGISTERED_APP    WARNING  an APEX application of the workspace that no application row uses (the core
   --                                 applications are left out) -> Register / link
   --    SAMPLE_APP          INFO     the same for a sample application of the repository (SAMPLE_APP_ALIAS_PREFIX)
   --    MISSING_APEX_APP    ERROR    an application in set-up (SETUP) whose APEX application does not exist
   --                        WARNING  a LIVE application without its APEX application (its users see Coming soon)
   --    ORPHAN_SCHEMA       WARNING  a schema with APP_SCHEMA_PREFIX that the portal made, used by no application
   --    EXTERNAL_SCHEMA     INFO     a schema with the prefix that the portal did not make: "External - not managed
   --                                 by the portal"; only Mark as known, it is never touched
   --    SCHEMA_PROBLEM      ERROR    an application whose schema the portal made: the schema is missing, not in the
   --                                 workspace, without the proxy, or a grant or synonym of ptl_app_schema_object is
   --                                 missing (schema_info of the robot and the portal's own dictionary views)
   --    STUCK_PROVISIONING  ERROR    an application in PROVISIONING without a job for HEALTH_STUCK_MINUTES
   --    APP_ID_RANGE        WARNING  a registered application whose App ID is outside APP_ID_RANGE
   --    APP_USED_TWICE      ERROR    one APEX application (alias or App ID) used by two applications
   --    APP_NOT_IN_REPO     WARNING  a LIVE application made by Register application that was never pulled into the
   --                                 repository (D-180): its source exists only in this database
   --    REPO_COPY_OLDER     INFO     a pulled application that a developer changed in App Builder after the last pull
   -- Actions: REGISTER (Register application with the APEX application pre-selected as a linked one), OPEN_APP (the
   -- application page: Retry setup / Remove application for an application that never went live), MARK (Mark as
   -- known with a reason). A finding marked as known (ptl_health_known) is shown greyed and not counted as a problem.
   -- No commit: the page request commits.
   -- =================================================================================================

   co_sev_error   constant varchar2(10 char) := 'ERROR';
   co_sev_warning constant varchar2(10 char) := 'WARNING';
   co_sev_info    constant varchar2(10 char) := 'INFO';
   co_sev_known   constant varchar2(10 char) := 'KNOWN';   -- display only

   co_action_register constant varchar2(20 char) := 'REGISTER';
   co_action_open     constant varchar2(20 char) := 'OPEN_APP';
   co_action_mark     constant varchar2(20 char) := 'MARK';

   co_err_not_allowed   constant pls_integer := -20721;
   co_err_invalid_value constant pls_integer := -20722;
   e_not_allowed   exception;
   e_invalid_value exception;
   pragma exception_init(e_not_allowed, -20721);
   pragma exception_init(e_invalid_value, -20722);

   -- runs every check and stores the findings (Module Admin only)
   procedure run_check;

   -- Mark as known (reason required, at most 1000 characters) and unmark one finding of the latest run, by its id
   -- (pages pass the id: a finding key holds characters that a URL item value may not); the known record is kept by
   -- the finding key, so a later run shows the same finding as known. Each writes the change log. Module Admin only.
   procedure mark_known(
      p_finding_id in ptl_health_finding.id%type,
      p_reason     in ptl_health_known.reason%type
   );
   procedure unmark_known(p_finding_id in ptl_health_finding.id%type);

   -- labels for the report
   function type_label(p_finding_type in varchar2) return varchar2 deterministic;
   function severity_label(p_severity_code in varchar2) return varchar2 deterministic;
   -- for the report (SQL cannot read package constants on 19c): the badge code (KNOWN for a known finding) and the
   -- order (errors, warnings, info, then known)
   function badge_code(p_severity_code in varchar2, p_known in varchar2) return varchar2 deterministic;
   function severity_seq(p_severity_code in varchar2, p_known in varchar2) return pls_integer deterministic;
   -- Y when the finding (of the latest run) is marked as known
   function finding_known(p_finding_id in ptl_health_finding.id%type) return varchar2;
   -- the stored reason of a known finding (pre-filled on the Mark as known page), null when it is not known
   function known_reason(p_finding_id in ptl_health_finding.id%type) return ptl_health_known.reason%type;

   -- Admin Console markup (escaped, D-063 route R3): the summary badges of the Health check page, the Dashboard tile
   -- (counts of the stored findings of the last run; nothing is checked on a page view), the action links of one
   -- finding (Register / link, Open application, Mark as known / Unmark), and the finding on the Mark as known page
   procedure render_summary;
   procedure render_overview_tile;
   function action_html(
      p_finding_id   in ptl_health_finding.id%type,
      p_action_code  in varchar2,
      p_action_value in varchar2,
      p_known        in varchar2
   ) return varchar2;
   procedure render_finding(p_finding_id in ptl_health_finding.id%type);
end ptl_health_pkg;
/
