#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=extract_schema_from_create_table.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
echo 'id,
  base_year,
  scope3_flg` tinyint(1) NOT NULL DEFAULT '0',
  `billone_client_id` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `billone_client_secret` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `billone_refresh_token` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `extension_field` tinyint DEFAULT NULL,
  `only_digitized` tinyint(1) NOT NULL DEFAULT '0',
  `signed_index` json DEFAULT NULL,
  `is_send_completion_mail` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
 '
