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
scriptFileName=update_fannel_list_for_repo.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 exit 0
readonly cmdclick_repo_dir_path="${HOME}/Desktop/share/shell/os_goods/commandclick-repository"
cd "${cmdclick_repo_dir_path}"

exec bash "${cmdclick_repo_dir_path}/manage/fannels/create_fannel_list.sh" 