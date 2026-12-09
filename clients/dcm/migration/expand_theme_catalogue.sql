-- Expand the DCM theme picker from the previous three choices to the approved 13.
-- Preserve a deliberately customized allow-list; rerunning is safe.
update ptl_config_param
   set param_value =
       'DCM,ORIGINAL_WIREFRAME,STORMY_TEAL,IVORY_EMBER,POP_SPECTRUM,PEACH_INDIGO,DESERT_SLATE,CORAL_CURRENT,'
       || 'PACIFIC_EMBER,INDIGO_AMBER,BUBBLEGUM_AQUA,DUSK_APRICOT,PARCHMENT_CORAL'
 where param_code = 'THEME_ALLOWED_CODES'
   and param_value = 'DCM,ORIGINAL_WIREFRAME,STORMY_TEAL';
