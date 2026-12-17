# Test identities - result of the batched stop T08 (non-secret values only)

Recorded 2026-12-05 from the answer of the project lead to T08. No secret, password or token is held in this file.

| Section | Identity | Phase | Answer | Consequence |
|---|---|---|---|---|
| 1 | Microsoft Entra ID | 03e | LATER | asked again before AU-S4 in Phase 03e |
| 2 | Google | 03e | LATER | asked again before AU-S4 in Phase 03e |
| 3 | Generic OpenID Connect (Okta, Auth0 or Keycloak) | 03c (T09), 03e | LATER | **BLOCKED for Phase 03c**: the external part of AU-S1 to AU-S3 in T09 is recorded BLOCKED and moved to Phase 03e; the results of T05 to T07 stand |
| 4 | SAML test application | 03e | LATER | asked again before AU-S6 |
| 5 | LDAP / Active Directory | 03e | LATER | asked again before AU-S7 (may be BLOCKED) |
| 6 | Throw-away database account `ZZ_DBACC_TEST` | 03e | LATER | asked again before AU-S9 |
| 7 | Web Credential `PTL_TEST_OIDC` | 03c (T09), 03e | LATER | BLOCKED for Phase 03c, as section 3 |

Phase 03e therefore needs one stop for the identities (sections 1 to 7) before its first external spike.
