# Free test identities for the authentication spikes (STOP-USER task of Phase 03c)

**Rules:** use **TIPL accounts only** and **fake test users** (for example `test.user1@<your test domain>`); **no client data**; **never paste a client secret, password or token into the chat, a file or git**. The secrets are typed by you into **APEX Web Credentials** (steps below); you only send back the non-secret values in the result template.
`<ADB host>` is the host of your Autonomous Database APEX/ORDS address (the part before `/ords/` in the address bar when you open the portal). The redirect (callback) address that identity providers need is expected to be `https://<ADB host>/ords/apex_authentication.callback`; APEX shows the exact value in the authentication scheme during the spike (AU-S4), so if a provider rejects it we correct it then.

## 1. Microsoft Entra ID (Office 365 style sign-in)
1. Go to https://entra.microsoft.com with a TIPL work account that may create tenants, or create a free tenant (Microsoft 365 Developer Program sandbox if you are eligible: https://developer.microsoft.com/microsoft-365/dev-program; otherwise a free Azure account creates a free Entra tenant).
2. **Identity > Applications > App registrations > New registration**: name `TIPL ERP Portal Test`, supported accounts: *this organizational directory only*, redirect URI type *Web*: `https://<ADB host>/ords/apex_authentication.callback`.
3. **Certificates & secrets > New client secret**: copy the **value** now (shown once). Do **not** send it to me; keep it for step 7.
4. **API permissions**: add Microsoft Graph delegated `openid`, `profile`, `email` (grant admin consent).
5. **Token configuration > Add groups claim** (security groups), so that group names/ids appear in the token (needed for group mapping).
6. Create 2 users (`ptl.test1`, `ptl.test2`) and 1 group `PTL-Test-Finance` with `ptl.test1` as member.
7. Note (non-secret): **Directory (tenant) ID**, **Application (client) ID**, the discovery URL `https://login.microsoftonline.com/<tenant id>/v2.0/.well-known/openid-configuration`, the two user e-mail addresses, the group name and id.

## 2. Google
1. Go to https://console.cloud.google.com, create a project `tipl-erp-portal-test`.
2. **APIs & Services > OAuth consent screen**: user type *External*, publishing status *Testing*, add **2 test users** (Google accounts you own).
3. **Credentials > Create credentials > OAuth client ID**: application type *Web application*, authorized redirect URI `https://<ADB host>/ords/apex_authentication.callback`. Copy the **client secret**; keep it for step 7 of section 7 (do not send it).
4. Note (non-secret): the **client ID** and the two test e-mail addresses.

## 3. Generic OpenID Connect provider (Okta, Auth0 or Keycloak)
Pick the easiest: a free **Okta Developer** or **Auth0** tenant (nothing to host). Keycloak needs a public HTTPS host (see section 5).
1. Create an **OIDC Web application** `TIPL ERP Portal Test`, sign-in redirect URI `https://<ADB host>/ords/apex_authentication.callback`, grant type *Authorization Code*.
2. Add a **groups claim** (Okta: Authorization server > Claims > `groups`, filter `PTL.*`; Auth0: an Action or rule adding `groups`/roles to the ID token).
3. Create 2 users and 1 group `PTL-Test-Finance` with one user in it.
4. Note (non-secret): the **issuer / discovery URL** (`.../.well-known/openid-configuration`), the **client ID**, the user e-mails, the group name; keep the **client secret** for the Web Credential.

## 4. SAML test application (same provider as section 3, or samltest.id)
1. At the same Okta/Keycloak tenant create a **SAML 2.0 application** `TIPL ERP Portal SAML Test`. The service-provider values (Single sign-on / ACS URL and Audience / SP entity ID) are shown by APEX when the SAML scheme is created in spike AU-S6; for now create the application with placeholder values and keep it open.
2. Attribute statements: `email`, `displayName`, and a `groups` attribute.
3. Note (non-secret): the **IdP metadata URL**, **IdP issuer**, **IdP single sign-on URL** and download the **signing certificate (public .cer/.pem)**; the 2 test users from section 3 are used.

## 5. LDAP / Active Directory test (optional, often blocked)
An Autonomous Database on a public endpoint usually cannot reach an LDAP server on port 389/636, and an ACL needs the instance administrator (`ADMIN`). Choose one:
- **A. Skip:** write `LDAP = BLOCKED`; we test LDAP only through an identity broker (Keycloak with an LDAP user federation) and the client's own network at go-live.
- **B. Try:** an **OpenLDAP** container on a small public VM (for example an OCI Always Free VM) with LDAPS on port 636, a DNS name and a certificate; 2 test users and a group; and ask the ADB administrator to grant the network ACL for that host and port to `WKSP_TIPLERP`. Note (non-secret): host, port, base DN, user DN pattern, the two user names.

## 6. One throw-away database account (database-accounts method)
Ask the ADB administrator (or use the APEX Administration / SQL as `ADMIN`) to create a user `ZZ_DBACC_TEST` with only `CREATE SESSION` and a password that you choose and keep. Tell me only that it exists. If you cannot create it: write `DBACC = BLOCKED`.

## 7. Put the client secrets into APEX Web Credentials (you, not me)
For each provider: **APEX App Builder > (any application) > Shared Components > Web Credentials > Create** (or Workspace Utilities > Web Credentials): name and **static ID** as below, authentication type *OAuth2 Client Credentials* (for sign-in schemes APEX asks for *Client ID or Username* and *Client Secret or Password*), enter the client id and the secret yourself, save. Static IDs: `PTL_TEST_ENTRA`, `PTL_TEST_GOOGLE`, `PTL_TEST_OIDC`, `PTL_TEST_SAML_SIGNING` (only if the SAML IdP requires signed requests). I will only refer to the static IDs.

## 8. Result template (non-secret values only; paste it back)
```
ENTRA:   tenant id=            client id=            discovery URL=            users=            group=
GOOGLE:  client id=            users=
OIDC:    provider=             issuer/discovery URL=            client id=            users=            group=
SAML:    metadata URL=         issuer=            SSO URL=            cert downloaded (Y/N)=
LDAP:    BLOCKED or host/port/base DN/user DN pattern=
DBACC:   created (Y/N)=  or BLOCKED
Web Credentials created (static IDs)=
ADB host redirect URI registered at each provider (Y/N)=
notes=
```
