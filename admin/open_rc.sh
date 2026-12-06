#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=start!rc"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=open_rc.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=rc
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

edit_path=""
case "${mode}" in
	start)
		 edit_path="/home/haumi/startup.sh"
		;;
	rc)
		 edit_path="/home/haumi/.config/openbox/rc.xml"
		;;
esac
echo "--${edit_path}"
case "${edit_path}" in
	"") exit 0;;
esac
sleep 0.5
subl "${edit_path}"
