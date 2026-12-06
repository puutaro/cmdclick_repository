#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="LABEL:CB=COMMANDCLICK!difbk!cmdclick"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=save_cmdclick.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
COMMENT="save ryokuhaku system"
LABEL=cmdclick
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

desktopPath="$HOME/Desktop"
if [ ! -d "${desktopPath}" ]; then
	desktopPath="${HOME}/デスクトップ"
fi
cd "$desktopPath/share/shell/cmdclick"
label="[${LABEL^^}]"
CURRENT_DATE="$(date '+%Y/%m/%d %H:%M:%S')"

difbk bk "${label} ${CURRENT_DATE} save ${COMMENT}" -ln
difbk lrs -e | head -1
