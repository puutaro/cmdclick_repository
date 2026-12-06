#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableType=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
shellFileName=kill_for_adb.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
grep_process="ubuntu-gen"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
ps -ef | grep "${grep_process}" | sed 's/  */ /g' | sed -r 's/^[a-zA-Z0-9_-]* //g' | sed 's/ [0-9]* .*//g' | tr '\n' '\t' | kill -9 $(cat)