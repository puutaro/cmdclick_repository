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
scriptFileName=chmod777.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
dirPath="/home/haumi/デスクトップ/share/shousetu/作品/ryokuhaku"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


echo 1621 \
| sudo -S chmod -R 777 /home/haumi/デスクトップ/share/shousetu/作品/ryokuhaku \
&& echo "chmod777 ok ${dirPath}"
