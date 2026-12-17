# Admin Guide - the Admin Console (PTL-ADMIN)

This guide is for the ERP administrator of a client company: the person who sets up the portal for the company, its
applications and its users. You do this in the **Admin Console**, a screen-by-screen tool. You do not need SQL or
APEX App Builder for anything in this guide.

## 1. Opening the console

- Sign in to the portal. If you hold the role **ERP_ADMIN**, the application strip shows an **Admin Console** tile
  (gear icon) after your applications. Users without that role do not see the tile, and the console refuses them
  ("You are not allowed to use this application").
- The console uses the theme you chose in the portal (the 7 themes, Light and Dark).
- The menu on the left lists every screen. **All apps** in the header goes back to the portal.

Every change you save is written to the **Change log** (who, when, which record, which field, old and new value).
Passwords are never written there.

If someone else changed the same record after you opened it, saving is refused with "someone else changed it":
open the record again and repeat your change.

## 2. Screens

| Screen | What you do there |
|---|---|
| Dashboard | Counts (active applications, menus, users, applications not built yet, changes in the last 7 days), core version, the latest changes and the latest logged errors. |
| Branding | Company name, short name (1 to 5 letters or digits, shown when there is no logo), logo upload (light mode and an optional dark mode logo), "show the logo on a white plate", header preview in light and dark mode. |
| App settings | The logo, the default theme and mode of one application, a theme suggested from its logo, and whether users may choose their own theme. Also for the App Admin of the application. |
| Sign-in page | The layout of the sign-in page of every application (5 layouts, live preview) and the optional background picture of the Hero and Side panel layouts. |
| Themes | Which themes users may choose; the company default theme and mode (Light, Dark or System); one icon colour for all applications; copy a theme into a client theme. |
| Theme customizer | Change the 26 colours of a client theme (7 groups), start from a preset, check contrast, Save / Cancel / Reset / Copy CSS. |
| Applications | Add, edit, order and deactivate applications: name, group, icon, colour, APEX application, logo (light and optional dark). |
| Menus | Add, edit, order and deactivate the menu entries of one application; link each to a page or to Coming soon. |
| Menu sync | Compare an application's APEX pages with its menus (New / Changed / Removed) and apply the chosen lines. |
| Menu categories | The groups of menu entries (Masters, Transactions, Reports, ...): add, edit, order, delete when unused. |
| Roles and access | Roles and the applications each role opens. |
| Users | Add and edit users, their roles, activate / deactivate, lock / unlock, reset password. |
| Parameters | Configuration values, checked against their rules (number range, list, pattern). |
| Feature switches | Turn optional portal features on or off. |
| Hooks | Client procedures that the core calls at fixed points (for the client's developer). |
| Health check | Run check lists what needs attention: unregistered or missing APEX applications, schemas, stopped set-ups, App IDs. Mark as known with a reason. |
| Sign-in log | Every attempt to sign in with its result, IP address and browser (Module Admin only). |
| Change log | Every change made in the console, newest first, with filters. |

## 3. Branding

- **Logo (light mode):** PNG, JPG, WebP or SVG, at most 500 KB (parameter `LOGO_MAX_SIZE_KB`). Choose the file and
  press **Upload logo**. The file is checked before anything is saved:
  - its real type is read from its content: a file whose extension or type does not match its content (for example a
    web page renamed `.png`) is refused;
  - an SVG may not contain scripts, `foreignObject`, event handlers (`onload=` ...), links to other files or sites,
    `data:` addresses, style sheet imports, `<!DOCTYPE>` or entities. A refused file shows the reason.
- **Logo for dark mode (optional):** the same rules. It is shown instead of the light logo when a user works in dark
  mode. Without it, the light logo is shown on a small white plate in dark mode, so a dark logo stays readable. A dark
  mode logo needs a light logo.
- **Remove logo** removes both logos: the header shows the short name badge again. **Remove dark mode logo** removes only
  the dark one.
- The preview at the top shows the header twice: in light mode and in dark mode, whatever mode you are working in.
- The logo keeps its proportions and is fitted into the header; the space is reserved before the picture loads, so the
  page does not jump. Screen readers read the company name.
- Every upload and removal is written to the change log. Logos are client configuration: an upgrade never changes them.

## 3a. Sign-in page

Every application uses the same sign-in page; its layout is chosen here for the whole company.

1. Open **Sign-in page**.
2. Choose a layout. The preview below changes at once (nothing is saved yet):

   | Layout | Look |
   |---|---|
   | Split (default) | Two panels: brand, headline and application icons on the left, the form on the right. |
   | Centered card | The brand and the headline above one card with the form, in the middle of a soft background. |
   | Hero | A full-screen picture (or the theme gradient) with the headline, and the form on a glass card. |
   | Side panel | The picture (or the theme gradient) fills the page; the form is a full-height panel on the right. |
   | Minimal corporate | A plain page with a thin accent line: the brand, the headline and the form in one narrow column. |

3. Press **Save layout**. The next sign-in page shown uses it (within the configuration cache time, parameter
   `CONFIG_CACHE_SECONDS`).

- Every layout follows the **company default theme and mode** (Themes screen), including the design profiles of the
  premium themes (glass, rounded corners, shadows, motion). With "reduce transparency" or "reduce motion" set in the
  operating system the page uses solid surfaces and no animation.
- On a phone every layout becomes the same simple form: the brand at the top, the form below.
- **Background picture** (Hero and Side panel only): PNG, JPG or WebP (not SVG), at most 1 MB (parameter
  `SIGNIN_BG_MAX_SIZE_KB`). Choose the file and press **Upload picture**. A dark overlay is always laid over the picture
  and the text is white, so any picture stays readable. **Remove picture** goes back to the gradient of the theme
  colours. The other layouts never show the picture.
- The layout and the picture are client configuration (never changed by an upgrade); every change is in the change log.

## 4. Themes and the customizer

- **Shipped themes** (Origin "Shipped") come with the product. You can allow or hide them and use them as the company
  default, but you cannot change their colours; they are updated with the product.
- **Client themes** (Origin "Client") belong to your company. Make one with **Copy a theme into a client theme**
  (any shipped or client theme as the starting point, both Light and Dark are copied), then open it in the customizer.
- **Customizer buttons:**
  - **Save** stores the colours of the chosen theme and mode for all users (shown only for a client theme while the
    feature switch THEME_CUSTOMIZER is on).
  - **Reset** throws away what you changed since the last Save: the stored colours are loaded again.
  - **Cancel** leaves the customizer without saving and goes back to Themes.
  - **Apply preset** loads the colours of another theme (for example the one you copied from) as a starting point;
    press Save to keep them.
  - **Check contrast** lists the 18 text/background and icon pairs with their contrast ratio; text needs at least 4.5,
    icons at least 3.0. Fix every "Too low" line before you save.
  - **Copy CSS** copies the CSS variables of the theme to the clipboard (for a designer or a developer).
- At least one theme must stay allowed, and the company default must be one of the allowed themes.
- The theme switcher in the portal can be hidden with the feature switch **THEME_SWITCHER**.

## 4a. Theme from the logo

The portal can suggest themes from the colours of a logo. Only a logo file is used, never a website.

| Where | What Apply does |
|---|---|
| **Branding**, card Theme from the logo | makes the theme the portal default theme (Module Admin) |
| **App settings**, card Theme from the logo | makes the theme the default theme of this application (App Admin or Module Admin) |
| **Register application**, card Look | no Apply: the chosen suggestion is used when you press Register application |

1. Choose a logo file, or use the current logo (choose nothing).
2. Press **Suggest a theme from the logo**. Each suggestion shows its light and its dark version and the lowest contrast
   of its texts. A theme whose texts are hard to read is never suggested.
3. Choose one and press **Apply theme**, or **Cancel**: nothing is changed. A newly chosen logo is saved together with the
   theme.

- The colours are read with Google's Material Color Utilities, the colour system of Android. Nothing is sent to the internet.
- A logo with several colours gives pairs: one colour for the header and a very different one for buttons and highlights, for
  example "Deep blue & orange". The message above the cards names the file that was read. The same file always gives the same
  suggestions; a logo with few different colours can give fewer than the number in Environment settings.
- A logo with one colour gives a theme of that colour and two neutral versions, with a note.
- A logo that is only black, white or grey has no usable colours; neutral themes are suggested instead.
- The theme of an application is offered to the users of that application only, in the theme picker with the other themes.
  Applying another suggestion replaces it. A user who already chose a theme keeps it.
- The default mode (Light, Dark, System) does not change.
- An application with its own schema gets the theme and the logo in its table `APP_SETTINGS` at the same time.
- Every Apply is in the change log. The limits are in Environment settings, group **Theme from the logo**.

### How the colours are used

For administrators who want to know where a colour comes from. "Base" is the first colour in the name, "accent" the second;
tones are steps from 0 (black) to 100 (white) of the same hue.

| Theme value | Material role | Light | Dark |
|---|---|---|---|
| Header | primary palette of the base (primary container) | the colour of the logo, at most tone 30 (first suggestion) or 45 | the same, at most tone 35 |
| Button, badge, card "Continue" | primary palette of the accent (its primary container) | the colour of the logo | the same, lighter when it is too dark for the page |
| Text on header and button | on-primary-container | white when it reads, otherwise black | the same |
| Link, icon | primary of the accent | the nearest tone that reads; of the base when the accent is orange or yellow | the nearest tone that reads, of the accent |
| Selected row | secondary palette | tone 95 | tone 20 |
| Chart bar | primary of the accent | 3 : 1 on the card | 3 : 1 on the card |
| Page / card | surface / surface container lowest (dark: surface container) | role | role |
| Panel, menu / table header | surface container low / surface container (dark: high) | role | role |
| Text / second text / border | on-surface / on-surface-variant / outline-variant | role | role |
| Success, warning, error | the status colours of the portal theme | nearest tone that reads | nearest tone that reads |

- An orange or yellow header keeps its own tone with black text in both modes, because a darker orange is brown. Its pages take
  their light tint from the accent.
- Of the four colours of a custom theme, header = Header, button = Button, accent = Link and page = Page.
- The database checks the contrast of every text once more, when the suggestions are shown and when one is applied.

## 5. Applications

- **Code** is the permanent business key (upper case, for example `FIN`). It cannot be changed after the first save.
- **APEX application:** choose an application of the workspace. You may also enter an alias of an application that is
  **not built yet**: the tile and all its menus then open the **Coming soon** page. When the developer later creates
  the APEX application with that alias, the links work without any change here.
- A new application is made with **Register application** (D-177); the application page changes existing ones only.
  The application page shows its **Source**: "Portal-created (not in repo)" until a developer copies it into the repository,
  then "In repo - last pulled <date> (<folder>)"; "In repo" for an application that was made in the repository.
  Applications kept in the repository are made by the developer with `new_app.py --register` (see the Developer Guide).
- **Deactivate** hides the application for everyone; nothing is deleted, its history stays.
- **Order** is the position on the portal strip; **Colour** is a `#rrggbb` value; **Icon** is a Font APEX class
  (`fa-...`).
- **Logo (optional):** open the application, choose a logo file (light mode) and, if you have one, a dark mode logo,
  and press **Save**. Same rules as the company logo (PNG, JPG, WebP or SVG, at most 500 KB, real type checked, unsafe
  SVG refused). The logo replaces the icon on the portal tile, in the portal panels and search, in the application
  header, on the application home page, on its Coming soon pages, in the application switcher and in the in-app
  search. Without a dark mode logo the light one stands on a white plate in dark mode. **Remove logo** (both modes) or
  **Remove dark mode logo** go back; without a logo the icon is shown. The logo of an existing application can be added
  at any time; for a new application save it first or choose the files when you create it.

## 6. Menus and menu sync

- Choose the application, then **Add menu** or click a menu to edit it.
- **Page** links the menu to a page alias of the application. If the page does not exist yet, the menu opens the
  application's Coming soon page with the menu name as its title.
- **Menu sync** reads the pages of the APEX application:
  - **New:** a page that has an alias and no menu yet; applying it creates a menu (choose the category).
  - **Changed:** the menu name differs from the page name; applying it takes the page name.
  - **Removed:** an active menu whose page no longer exists; applying it **deactivates** the menu (never deletes).
  - Core pages (sign-in, home, Coming soon and pages 9000 and above) are never listed.

## 7. Categories, roles and users

- A category that any menu uses cannot be deleted; move its menus first.
- **Roles and access:** a role opens the applications chosen in its list. The role **ERP_ADMIN** opens the Admin
  Console; it cannot be deactivated.
- **Users:**
  - The user name is the sign-in name (upper case) and cannot be changed later.
  - **Deactivate** stops sign-in and keeps the history. **Lock** also stops sign-in until an administrator unlocks
    the user (an administrator lock never ends by itself; a lock after too many failed sign-ins ends after the
    configured minutes). See section 7a.
  - **Reset password:** type the new password twice. It is never shown again, never logged, and the user must change
    it at the next sign-in. Tell the user the password in person or through a separate channel.
  - You cannot lock, deactivate or remove ERP_ADMIN from **yourself**, and the **last active administrator** is always
    protected.

## 7a. Security

The values are on System > **Environment settings**, group **Security**. They work at once and each change is in the change
log.

### Passwords

- Stored as PBKDF2-HMAC-SHA512 with a random salt per user. Nobody can read a password. A password set before this version
  is stored in the new format when its user next signs in; the user notices nothing. **Users** and the Dashboard show how many
  users are still on the old format.
- More iterations (`SECURITY_HASH_ITERATIONS`) make a stolen hash harder to guess and every sign-in slower: about 10 ms per
  1000 iterations on the database it was measured on, so half a second with the default 50000. OWASP recommends 210000,
  which takes about 2 seconds here.
- The rules are shown next to every field for a new password: length, characters, not the user name (for an e-mail address
  the part before the @), not one of the last passwords. The history starts with this version.
- With `SECURITY_PASSWORD_EXPIRY_DAYS` above 0, a user whose password is older must change it before going on. A user who
  is working at that moment is asked on the next page.

### Locked users

- After `SECURITY_MAX_FAILED_LOGINS` wrong passwords in a row the user is locked for `SECURITY_LOCK_MINUTES`. The sign-in page
  always says "Invalid username or password.", also for a locked or an unknown user, so tell users to call you.
- APEX itself also slows down many wrong sign-ins in a row (a wait of some seconds). An attempt it refuses gets the same
  message and is in the sign-in log as "Too many attempts"; it does not count toward the lock.
- **Users > (user) > Reset password** sets a new password for that user under the same rules; the user must change it at
  the next sign-in.
- **Users** shows the badge Locked and the failed sign-ins. Open the user and press **Unlock**: the count starts again at 0.
- A wrong current password on the Change password page counts too.

If every administrator is locked out, wait until the lock ends, or let the person with database access run this as the portal
schema (no password is needed or shown):

```sql
begin
   ptl_auth_pkg.unlock_user(p_username => 'ADMIN_USER_NAME');
   commit;
end;
/
```

### Time zone

- Every time on every page is shown in the time zone of the environment key `DISPLAY_TIME_ZONE` (a region name such as
  `Asia/Kolkata`, the default, or an offset such as `+05:30`). A wrong value is ignored and written to the error log.

### Sign-in log

Users & access > **Sign-in log**: time, user name as typed, result, IP address, application and browser. Filter by user,
result and period.

- The time is the time of the database or, when the application knows it, of your browser.
- The IP address is the first one of the header `X-Forwarded-For`. A client can send a false one; the last address under
  "Forwarded for" comes from the nearest proxy.
- A user may type the password into the user name field by mistake; it is then visible here. Ask the user to change it.
- Rows older than `SECURITY_SIGNIN_LOG_DAYS` are deleted during sign-ins, at most `SECURITY_SIGNIN_PURGE_ROWS` each time. There
  is no scheduled job, so while nobody signs in nothing is deleted.

### Environment type

`ENV_TYPE` is DEV, TEST or PROD.

- **DEV and TEST:** a small badge in the header of the portal, the Admin Console and every application, also on the sign-in page.
- **PROD:** no badge. Demo users can not sign in; the attempt is in the log as "Blocked demo user". A demo user has the switch
  **Demo user** on the user page or a name that starts with `SECURITY_DEMO_USER_PREFIX`. A demo user who is already signed in
  stays signed in until the session ends. The demo data scripts and the test tools refuse to run.
- PROD is refused while no other ERP_ADMIN user with a password exists, because nobody could administer the portal.
- APEX debug mode is switched off in every application, in every environment.

### Sessions

The applications have no limit of their own; the limits of the APEX instance apply (Instance Administration > Security >
Session Timeout). Read with `select session_max_idle_sec, session_life_timeout_on from apex_workspace_sessions`. They can not
be changed in the Admin Console yet.

## 8. Parameters, feature switches and hooks

- Each parameter shows its group, its rule and the core default. A value outside the rule is refused with the reason.
  **Restore default** puts the core default back. Parameters marked "not editable here" are set at installation.
- **Feature switches:** QUICK_ACCESS, RECENT_PAGES, MOST_USED, GLOBAL_SEARCH, NOTIFICATIONS, THEME_SWITCHER,
  THEME_CUSTOMIZER, MENU_CUSTOMIZE_DIALOG and HOOKS_ENABLED. Each line says what disappears when it is off.
- **Hooks** are for the client's developer: a hook is a procedure `package.procedure` in the client's own schema
  prefix (parameter CLIENT_PREFIXES) with the fixed signature
  `(p_hook_code in varchar2, p_user_name in varchar2, p_context_json in clob, p_result_json out clob)`.
  - A new hook is saved switched off. **Test** runs it once and undoes everything it did.
  - A hook that fails is logged and the portal continues; after HOOK_MAX_FAILURES failures in a row it is switched
    off. A hook slower than HOOK_SLOW_MS is logged as slow.
  - Only the POST_AUTH point may refuse a sign-in when the hook fails ("Deny on error"); every other point continues.

## 8a. Health check

System > **Health check** (Module Admin only). **Run check** looks at the applications, the APEX applications of the
workspace, the schemas with the application prefix and the App IDs. It only reads; it never creates, changes, grants
or drops anything. The Dashboard tile "Health: N errors, N warnings" shows the result of the last run.

| Finding | Severity | Action |
|---|---|---|
| Unregistered APEX application (in the workspace, no application uses it; core applications left out) | Warning | Register / link (Register application with Link to an existing application pre-selected) |
| Sample application (alias starts with SAMPLE_APP_ALIAS_PREFIX, default DEMO-) not registered | Info | Register / link |
| APEX application missing for an application in set-up | Error | Open application (Retry setup or Remove application) |
| APEX application missing for a live application | Warning | Mark as known |
| Robot schema without application (the portal created it, nothing uses it) | Warning | Mark as known |
| External schema - not managed by the portal (has the prefix, not created by the portal) | Info | Mark as known only; the portal never touches it |
| Schema problem (missing, not in the workspace, no proxy, a grant or synonym of the portal objects missing) | Error | Open application, or Mark as known for a live one |
| Provisioning stopped (no job for HEALTH_STUCK_MINUTES, default 5) | Error | Open application |
| App ID outside APP_ID_RANGE | Warning | Open application, or Mark as known for a live one |
| One APEX application used by two applications | Error | Mark as known |
| LIVE app not in repo (made with Register application, never copied into the repository) | Warning | A developer runs `core/tools/pull_app.py`, or Mark as known |
| Repo copy older than the app (a developer changed it in App Builder after the last copy) | Info | A developer runs `core/tools/pull_app.py` again, or Mark as known |

The findings are grouped by type (the group header shows the count), errors first inside a group. The two limits
are changed on System > **Environment settings**.

**Mark as known** asks for a reason (the stored one is filled in when the finding is already known); the finding is then shown greyed as Known and not counted. **Unmark** counts it
again. Both are in the Change log. Applications that are disabled or archived are not reported. There is no delete
or drop button on this page.

**New applications** are made only with **Register application**. The Applications page changes existing ones only;
the database refuses any other insert (ORA-20706). Applications kept in the repository (made with `new_app.py`,
the client list loader and the demo data) use `ptl_registry_pkg.add_repo_app` from SQLcl, never from a page.

## 9. What the console never does

- It never deletes applications, menus, roles, users or log rows (they are deactivated).
- It never shows, logs or exports a password.
- It never changes the product's own (core) objects: shipped themes, core parameters marked not editable, the core
  applications.
