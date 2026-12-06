j#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="LABEL:CB=c2s!rep"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=save_rxt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
COMMENT="add rep subcmd"
LABEL=rep
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
cd "/home/xbabu/Desktop/share/shell/os_goods/rxt"
label="[${LABEL^^}]"
CURRENT_DATE="$(date '+%Y/%m/%d %H:%M:%S')"

difbk bk "${label} ${CURRENT_DATE} save ${COMMENT}" -ln
difbk lrs -e | head -1
