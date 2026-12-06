#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=save_fannels.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
COMMENT="[prefrence] save src"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
cd "${HOME}/Desktop/share/android/fannels"

CURRENT_DATE="$(date '+%Y/%m/%d %H:%M:%S')"

difbk bk "[CMDCLICK] ${CURRENT_DATE} save ${COMMENT}" -ln
