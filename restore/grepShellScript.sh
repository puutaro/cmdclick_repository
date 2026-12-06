#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="grepWord:STXT="
setVariableTypes="beforeAfter:NUM=!1..100!1"
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=grepShellScript.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
grepWord=install_package
beforeAfter=2
targetDir="/home/haumi/デスクトップ/share/haumi-gp/erma-haumi/Public/program/outsh_fmt_by_ups"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

rga "${grepWord}" \
	-p \
	-A "${beforeAfter}" \
	-B "${beforeAfter}" \
	"${targetDir}" \
| less -XR
