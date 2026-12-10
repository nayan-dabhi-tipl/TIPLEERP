-- module_version: 1.4.0
-- ====================================================================================================
-- 0011_menu_shell.sql - Phase 04 full (module-v2 PART D): the texts of the menu dialog are data (Q45).
-- 1. ptl_menu_position.description and ptl_menu_display.description (nullable): the line under each card of the
--    first-visit and Customize menu dialog ("Menu bar under the header", ...).
-- 2. The texts of the core codes TOP, LEFT, RIGHT and ICON_LABEL, LABEL, ICON are written only while the column is
--    still empty (core reference tables, class R; description is a core-owned column in ptl_table_owner.csv).
-- No client table is changed; nothing is dropped or deleted (D-087 rule 5.2).
-- ====================================================================================================

alter table ptl_menu_position add (description varchar2(200 char));

comment on column ptl_menu_position.description is 'Line under the position card of the menu dialog (Phase 04).';

alter table ptl_menu_display add (description varchar2(200 char));

comment on column ptl_menu_display.description is 'Line under the style card of the menu dialog (Phase 04).';

update ptl_menu_position mp
   set mp.description = case mp.position_code
                           when 'TOP' then 'Menu bar under the header, categories open as lists'
                           when 'LEFT' then 'Sidebar on the left, every menu always in view'
                           when 'RIGHT' then 'Sidebar on the right, every menu always in view'
                        end
 where mp.description is null
   and mp.position_code in ('TOP', 'LEFT', 'RIGHT');

update ptl_menu_display md
   set md.description = case md.display_code
                           when 'ICON_LABEL' then 'Icon and name: easiest to scan'
                           when 'LABEL' then 'Name only: compact and plain'
                           when 'ICON' then 'Icon only: a narrow rail, the name shows on hover and focus'
                        end
 where md.description is null
   and md.display_code in ('ICON_LABEL', 'LABEL', 'ICON');
