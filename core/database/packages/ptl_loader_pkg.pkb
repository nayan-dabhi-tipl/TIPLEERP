create or replace package body ptl_loader_pkg is

   co_module_name  constant varchar2(30 char) := 'ptl_loader_pkg';
   co_yes          constant varchar2(1 char)  := 'Y';
   co_no           constant varchar2(1 char)  := 'N';
   co_access_infix constant varchar2(10 char) := '_ACCESS_';
   co_entry_sep    constant varchar2(1 char)  := ';';
   co_field_sep    constant varchar2(1 char)  := '|';
   -- the one core role a list may grant besides the client's access roles (module-v1: users.csv column admin)
   co_role_admin   constant ptl_role.role_code%type := 'ERP_ADMIN';

   procedure log_unexpected(
      p_routine in varchar2,
      p_context in varchar2
   ) is
   begin
      ptl_log_pkg.log_error(
         p_module    => co_module_name,
         p_message   => sqlerrm,
         p_backtrace => dbms_utility.format_error_backtrace,
         p_context   => p_routine || ' ' || p_context
      );
   end log_unexpected;

   -- the upper-case prefix of the client's codes; refuses a malformed client code
   function client_prefix(p_client_code in varchar2) return varchar2 is
   begin
      if p_client_code is null or not regexp_like(p_client_code, '^[a-z][a-z0-9]{1,9}$') then
         raise_application_error(-20601, 'client code must be 2 to 10 lower-case letters or digits: ' || p_client_code);
      end if;
      return upper(p_client_code);
   end client_prefix;

   procedure refuse(p_message in varchar2) is
   begin
      raise_application_error(-20602, substr(p_message, 1, 2000));
   end refuse;

   function access_like(p_prefix in varchar2) return varchar2 is
   begin
      return p_prefix || replace(co_access_infix, '_', '\_') || '%';
   end access_like;

   procedure merge_menu(
      p_app_id   in ptl_app.id%type,
      p_code     in varchar2,
      p_name     in varchar2,
      p_category in varchar2,
      p_alias    in varchar2,
      p_seq      in number
   ) is
      l_icon ptl_menu_category.icon_class%type;
   begin
      select max(c.icon_class)
        into l_icon
        from ptl_menu_category c
       where c.category_code = p_category;
      if l_icon is null then
         refuse('unknown menu category ' || p_category || ' of menu ' || p_code);
      end if;
      merge into ptl_menu t
      using (
         select p_app_id   as app_id,
                p_code     as menu_code,
                p_name     as menu_name,
                p_category as category_code,
                upper(p_alias) as apex_page_alias,
                l_icon     as icon_class,
                p_seq      as display_seq
           from dual
      ) s
      on (t.app_id = s.app_id and t.menu_code = s.menu_code)
      when matched then
         update set t.menu_name       = s.menu_name,
                    t.category_code   = s.category_code,
                    t.apex_page_alias = s.apex_page_alias,
                    t.icon_class      = s.icon_class,
                    t.display_seq     = s.display_seq,
                    t.is_active       = co_yes
      when not matched then
         insert (app_id, menu_code, menu_name, category_code, apex_page_alias, icon_class, display_seq, is_active)
         values (s.app_id, s.menu_code, s.menu_name, s.category_code, s.apex_page_alias, s.icon_class, s.display_seq, co_yes);
   end merge_menu;

   procedure add_standard_menus(p_app_id in ptl_app.id%type) is
      l_entry varchar2(200 char);
      l_code  varchar2(60 char);
      l_seq   pls_integer := 0;
   begin
      for i in 1 .. regexp_count(co_standard_menus, co_entry_sep) + 1 loop
         l_entry := regexp_substr(co_standard_menus, '[^' || co_entry_sep || ']+', 1, i);
         l_code  := regexp_substr(l_entry, '[^|]+', 1, 1);
         l_seq   := l_seq + 10;
         merge_menu(
            p_app_id   => p_app_id,
            p_code     => l_code,
            p_name     => regexp_substr(l_entry, '[^|]+', 1, 2),
            p_category => regexp_substr(l_entry, '[^|]+', 1, 3),
            p_alias    => replace(l_code, '_', '-'),
            p_seq      => l_seq
         );
      end loop;
   end add_standard_menus;

   procedure load_apps(
      p_prefix in varchar2,
      p_lists  in clob
   ) is
      l_app_id ptl_app.id%type;
      l_menus  pls_integer;
      l_other  pls_integer;
   begin
      -- applications and menus of the client that are not in the list stay deactivated
      update ptl_app a
         set a.is_active = co_no
       where a.app_code like p_prefix || '\_%' escape '\';
      for a in (
         select j.code, j.name, j.alias, j.description, j.icon, j.color, j.seq, j.menus
           from json_table(p_lists, '$.apps[*]' columns (
                   code        varchar2(30 char)   path '$.code',
                   name        varchar2(200 char)  path '$.name',
                   alias       varchar2(255 char)  path '$.alias',
                   description varchar2(1000 char) path '$.description',
                   icon        varchar2(100 char)  path '$.icon',
                   color       varchar2(7 char)    path '$.color',
                   seq         number              path '$.seq',
                   menus       varchar2(32767)     format json path '$.menus'
                )) j
      ) loop
         if a.code is null or a.code not like p_prefix || '\_%' escape '\'
            or a.alias is null or a.alias not like p_prefix || '-%'
            or a.name is null or a.icon is null or a.color is null or a.seq is null then
            refuse('application ' || a.code || ': code ' || p_prefix || '_..., alias ' || p_prefix
                   || '-..., name, icon, colour and sequence are required');
         end if;
         select count(*)
           into l_other
           from ptl_app x
          where upper(x.apex_app_alias) = upper(a.alias)
            and x.app_code <> a.code;
         if l_other > 0 then
            refuse('alias ' || a.alias || ' is already used by another application');
         end if;
         merge into ptl_app t
         using (
            select a.code as app_code, a.name as app_name, a.description as description, upper(a.alias) as apex_app_alias,
                   a.icon as icon_class, a.color as color_hex, a.seq as display_seq
              from dual
         ) s
         on (t.app_code = s.app_code)
         when matched then
            -- icon and colour are set only when the application is new: a later choice (client data script, admin)
            -- is never overwritten by a second load (D-135)
            update set t.app_name       = s.app_name,
                       t.description    = s.description,
                       t.apex_app_alias = s.apex_app_alias,
                       t.display_seq    = s.display_seq,
                       t.is_active      = co_yes
         when not matched then
            insert (app_code, app_name, description, apex_app_alias, home_page_alias, icon_class, color_hex, display_seq,
                    is_active)
            values (s.app_code, s.app_name, s.description, s.apex_app_alias, ptl_shell_pkg.co_home_page_alias, s.icon_class,
                    s.color_hex, s.display_seq, co_yes);
         select x.id
           into l_app_id
           from ptl_app x
          where x.app_code = a.code;
         update ptl_menu m
            set m.is_active = co_no
          where m.app_id = l_app_id;
         l_menus := 0;
         for m in (
            select j.code, j.name, j.category, j.alias, j.seq
              from json_table(a.menus, '$[*]' columns (
                      code     varchar2(60 char)  path '$.code',
                      name     varchar2(200 char) path '$.name',
                      category varchar2(30 char)  path '$.category',
                      alias    varchar2(255 char) path '$.alias',
                      seq      number             path '$.seq'
                   )) j
         ) loop
            if m.code is null or m.name is null or m.alias is null or m.seq is null then
               refuse('menu of ' || a.code || ': code, name, alias and sequence are required');
            end if;
            merge_menu(
               p_app_id   => l_app_id,
               p_code     => m.code,
               p_name     => m.name,
               p_category => m.category,
               p_alias    => m.alias,
               p_seq      => m.seq
            );
            l_menus := l_menus + 1;
         end loop;
         if l_menus = 0 then
            add_standard_menus(p_app_id => l_app_id);
         end if;
      end loop;
   end load_apps;

   function has_role(
      p_user_id   in ptl_user.id%type,
      p_role_code in ptl_role.role_code%type
   ) return boolean is
      l_count pls_integer;
   begin
      select count(*)
        into l_count
        from ptl_user_role ur
        join ptl_role ro on ro.id = ur.role_id
       where ur.user_id = p_user_id
         and ro.role_code = p_role_code;
      return l_count > 0;
   end has_role;

   procedure load_access(
      p_prefix in varchar2,
      p_lists  in clob
   ) is
      l_like      varchar2(30 char) := access_like(p_prefix);
      l_old_users sys.odcinumberlist;
      l_role_id   ptl_role.id%type;
      l_user_id   ptl_user.id%type;
      l_app_id    ptl_app.id%type;
      l_other     pls_integer;
   begin
      -- the access roles of the client are rebuilt from the list
      select distinct ur.user_id
        bulk collect into l_old_users
        from ptl_user_role ur
        join ptl_role r on r.id = ur.role_id
       where r.role_code like l_like escape '\';
      delete from ptl_user_role ur
       where ur.role_id in (select r.id from ptl_role r where r.role_code like l_like escape '\');
      delete from ptl_role_app ra
       where ra.role_id in (select r.id from ptl_role r where r.role_code like l_like escape '\');
      for r in (
         select j.code, j.name, j.apps
           from json_table(p_lists, '$.roles[*]' columns (
                   code varchar2(60 char)  path '$.code',
                   name varchar2(200 char) path '$.name',
                   apps varchar2(32767)    format json path '$.apps'
                )) j
      ) loop
         if r.code is null or r.code not like l_like escape '\' or r.name is null then
            refuse('role ' || r.code || ': code ' || l_like || ' and name are required');
         end if;
         merge into ptl_role t
         using (select r.code as role_code, r.name as role_name from dual) s
         on (t.role_code = s.role_code)
         when matched then
            update set t.role_name = s.role_name,
                       t.is_active = co_yes
         when not matched then
            insert (role_code, role_name, is_active)
            values (s.role_code, s.role_name, co_yes);
         select x.id
           into l_role_id
           from ptl_role x
          where x.role_code = r.code;
         for p in (select j.app_code from json_table(r.apps, '$[*]' columns (app_code varchar2(30 char) path '$')) j) loop
            select max(x.id)
              into l_app_id
              from ptl_app x
             where x.app_code = p.app_code
               and x.app_code like p_prefix || '\_%' escape '\';
            if l_app_id is null then
               refuse('role ' || r.code || ': application ' || p.app_code || ' is not an application of this list');
            end if;
            insert into ptl_role_app (role_id, app_id) values (l_role_id, l_app_id);
         end loop;
      end loop;
      -- access roles that left the list
      delete from ptl_role x
       where x.role_code like l_like escape '\'
         and not exists (select null from ptl_role_app ra where ra.role_id = x.id);

      for u in (
         select j.name, j.full_name, j.designation, j.unit, j.roles, coalesce(j.admin, co_no) as admin
           from json_table(p_lists, '$.users[*]' columns (
                   name        varchar2(255 char) path '$.name',
                   full_name   varchar2(200 char) path '$.fullName',
                   designation varchar2(200 char) path '$.designation',
                   unit        varchar2(200 char) path '$.unit',
                   roles       varchar2(32767)    format json path '$.roles',
                   admin       varchar2(1 char)   path '$.admin'
                )) j
      ) loop
         if u.name is null or u.name <> upper(u.name) or u.full_name is null then
            refuse('user ' || u.name || ': upper-case user name and full name are required');
         end if;
         -- a user who holds a role outside the client's access roles is not the client's: refused
         -- (ERP_ADMIN of a list user is allowed: the list may grant it, column admin)
         select count(*)
           into l_other
           from ptl_user x
           join ptl_user_role ur on ur.user_id = x.id
           join ptl_role ro on ro.id = ur.role_id
          where x.user_name = u.name
            and ro.role_code <> co_role_admin;
         if l_other > 0 then
            raise_application_error(-20603, 'user ' || u.name || ' already exists with roles outside this client list');
         end if;
         merge into ptl_user t
         using (
            select u.name as user_name, u.full_name as full_name, u.designation as designation, u.unit as unit_name
              from dual
         ) s
         on (t.user_name = s.user_name)
         when matched then
            update set t.full_name   = s.full_name,
                       t.designation = s.designation,
                       t.unit_name   = s.unit_name,
                       t.is_active   = co_yes
         when not matched then
            insert (user_name, full_name, designation, unit_name, is_active)
            values (s.user_name, s.full_name, s.designation, s.unit_name, co_yes);
         select x.id
           into l_user_id
           from ptl_user x
          where x.user_name = u.name;
         for g in (select j.role_code from json_table(u.roles, '$[*]' columns (role_code varchar2(60 char) path '$')) j) loop
            select max(x.id)
              into l_role_id
              from ptl_role x
             where x.role_code = g.role_code
               and x.role_code like l_like escape '\';
            if l_role_id is null then
               refuse('user ' || u.name || ': role ' || g.role_code || ' is not a role of this list');
            end if;
            insert into ptl_user_role (user_id, role_id) values (l_user_id, l_role_id);
         end loop;
         -- ERP_ADMIN is granted when the list asks for it and never taken away here (the Admin Console does that)
         if u.admin = co_yes then
            insert into ptl_user_role (user_id, role_id)
            select l_user_id, ro.id
              from ptl_role ro
             where ro.role_code = co_role_admin
               and not exists (select null
                                 from ptl_user_role ur
                                where ur.user_id = l_user_id
                                  and ur.role_id = ro.id);
            if sql%rowcount = 0 and not has_role(p_user_id => l_user_id, p_role_code => co_role_admin) then
               refuse('user ' || u.name || ': role ' || co_role_admin || ' does not exist');
            end if;
         end if;
      end loop;
      -- users of an earlier load that are no longer in the list: deactivated (never deleted)
      update ptl_user x
         set x.is_active = co_no
       where x.id in (select column_value from table(l_old_users))
         and not exists (select null from ptl_user_role ur where ur.user_id = x.id);
   end load_access;

   procedure apply_lists(
      p_client_code in varchar2,
      p_lists       in clob
   ) is
      l_prefix varchar2(10 char);
   begin
      l_prefix := client_prefix(p_client_code => p_client_code);
      if p_lists is null or not (p_lists is json) then
         refuse('the lists are not a JSON document');
      end if;
      load_apps(p_prefix => l_prefix, p_lists => p_lists);
      load_access(p_prefix => l_prefix, p_lists => p_lists);
   exception
      when e_bad_client or e_bad_list or e_user_conflict then
         raise;
      when others then
         log_unexpected(p_routine => 'apply_lists', p_context => p_client_code);
         raise;
   end apply_lists;

   procedure remove_client(p_client_code in varchar2) is
      l_prefix varchar2(10 char);
      l_apps   sys.odcinumberlist;
      l_users  sys.odcinumberlist;
      l_roles  sys.odcinumberlist;
      l_like   varchar2(30 char);
   begin
      l_prefix := client_prefix(p_client_code => p_client_code);
      if p_client_code not like co_test_client_prefix || '%' then
         raise_application_error(-20604, 'remove_client is only allowed for test clients (' || co_test_client_prefix
                                 || '...): ' || p_client_code);
      end if;
      select x.id bulk collect into l_apps from ptl_app x where x.app_code like l_prefix || '\_%' escape '\';
      l_like := access_like(l_prefix);
      select x.id bulk collect into l_roles from ptl_role x where x.role_code like l_like escape '\';
      -- users of the test client: they hold a client access role and no other role, or (deactivated by a later load)
      -- they hold no role at all and their name starts with the client prefix
      select x.id
        bulk collect into l_users
        from ptl_user x
       where (exists (select null
                        from ptl_user_role ur
                       where ur.user_id = x.id
                         and ur.role_id in (select column_value from table(l_roles)))
              or (x.user_name like l_prefix || '\_%' escape '\'
                  and not exists (select null from ptl_user_role ur where ur.user_id = x.id)))
         and not exists (select null
                           from ptl_user_role o
                          where o.user_id = x.id
                            and o.role_id not in (select column_value from table(l_roles)));
      delete from ptl_activity_log x where x.app_id in (select column_value from table(l_apps)) or x.user_id in (select column_value from table(l_users));
      delete from ptl_user_pref x where x.app_id in (select column_value from table(l_apps)) or x.user_id in (select column_value from table(l_users));
      delete from ptl_user_role x where x.role_id in (select column_value from table(l_roles)) or x.user_id in (select column_value from table(l_users));
      delete from ptl_user x where x.id in (select column_value from table(l_users));
      delete from ptl_role_app x where x.role_id in (select column_value from table(l_roles)) or x.app_id in (select column_value from table(l_apps));
      delete from ptl_role x where x.id in (select column_value from table(l_roles));
      delete from ptl_menu x where x.app_id in (select column_value from table(l_apps));
      delete from ptl_app x where x.id in (select column_value from table(l_apps));
   exception
      when e_bad_client or e_not_test_client then
         raise;
      when others then
         log_unexpected(p_routine => 'remove_client', p_context => p_client_code);
         raise;
   end remove_client;

end ptl_loader_pkg;
/
