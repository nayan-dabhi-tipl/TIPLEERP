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
| Branding | Company name, short name (1 to 5 letters or digits, shown when there is no logo), logo upload, "show the logo on a white plate", live header preview. |
| Themes | Which themes users may choose; the company default theme and mode (Light, Dark or System); one icon colour for all applications; copy a theme into a client theme. |
| Theme customizer | Change the 26 colours of a client theme (7 groups), start from a preset, check contrast, Save / Cancel / Reset / Copy CSS. |
| Applications | Add, edit, order and deactivate applications: name, group, icon, colour, APEX application. |
| Menus | Add, edit, order and deactivate the menu entries of one application; link each to a page or to Coming soon. |
| Menu sync | Compare an application's APEX pages with its menus (New / Changed / Removed) and apply the chosen lines. |
| Menu categories | The groups of menu entries (Masters, Transactions, Reports, ...): add, edit, order, delete when unused. |
| Roles and access | Roles and the applications each role opens. |
| Users | Add and edit users, their roles, activate / deactivate, lock / unlock, reset password. |
| Parameters | Configuration values, checked against their rules (number range, list, pattern). |
| Feature switches | Turn optional portal features on or off. |
| Hooks | Client procedures that the core calls at fixed points (for the client's developer). |
| Change log | Every change made in the console, newest first, with filters. |

## 3. Branding

- **Logo:** PNG, JPG, WebP or SVG, at most 500 KB. The file is checked: its type must match its content, and an SVG
  may not contain scripts, event handlers or links to other sites. A refused file shows the reason; nothing is saved.
- **Remove logo** goes back to the short name in the header.
- The preview at the top shows the header as users will see it.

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

## 5. Applications

- **Code** is the permanent business key (upper case, for example `FIN`). It cannot be changed after the first save.
- **APEX application:** choose an application of the workspace. You may also enter an alias of an application that is
  **not built yet**: the tile and all its menus then open the **Coming soon** page. When the developer later creates
  the APEX application with that alias, the links work without any change here.
- New APEX applications are created by the developer with `new_app.py` (see the Developer Guide), never in the console.
- **Deactivate** hides the application for everyone; nothing is deleted, its history stays.
- **Order** is the position on the portal strip; **Colour** is a `#rrggbb` value; **Icon** is a Font APEX class
  (`fa-...`).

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
    configured minutes).
  - **Reset password:** type the new password twice. It is never shown again, never logged, and the user must change
    it at the next sign-in. Tell the user the password in person or through a separate channel.
  - You cannot lock, deactivate or remove ERP_ADMIN from **yourself**, and the **last active administrator** is always
    protected.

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

## 9. What the console never does

- It never deletes applications, menus, roles, users or log rows (they are deactivated).
- It never shows, logs or exports a password.
- It never changes the product's own (core) objects: shipped themes, core parameters marked not editable, the core
  applications.
