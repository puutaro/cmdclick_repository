j#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="LABEL:CB=KIKAITAIKOKI_HONPEN"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=save_sakuhin.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
COMMENT=ろっさをどうやって送り出そうか2
LABEL=KIKAITAIKOKI_HONPEN
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
cd "/home/haumi/デスクトップ/share/shousetu/作品"
label="[${LABEL^^}]"
CURRENT_DATE="$(date '+%Y/%m/%d %H:%M:%S')"

difbk bk "${label} ${CURRENT_DATE} save ${COMMENT}" -ln
difbk lrs -e | head -1
