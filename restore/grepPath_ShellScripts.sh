#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="grepWord:STXT="
setVariableTypes="targetDir:STXT="
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=grepPath_ShellScripts.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
grepWord=wbabu
targetDir=/home/haumi/デスクトップ/share/haumi-gp/erma-haumi/Public/program/lxd
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

find "${targetDir}" -type f \
| rga -p "${grepWord}" \
| less -XR
