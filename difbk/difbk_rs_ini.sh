#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=C
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=difbk_rs_ini.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
MergePathOrNum=
TargetDir=
RGA_PATH=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

difbk rs "${MergePathOrNum}" "${TargetDir}" "${RGA_PATH}"
