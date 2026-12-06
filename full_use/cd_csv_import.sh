#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=NO
setVariableTypes="cdDir:MDIR="
beforeCommand=
afterCommand=
scriptFileName=cd_csv_import.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
cdDir=/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/project/cross/media_lead/csv_convert
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script


sleep 1.5
paste_cmd(){
	local before_con=$(echo -n "$(xclip -selection c -o)")
	echo "${1}" | xclip  -selection c 
	wmctrl -a CCerminal && xdotool key Ctrl+Shift+v && xdotool key Return
	echo "${before_con}" | xclip  -selection c 
}


if [ ! -e "${cdDir}" ];then
	cdDir=$(echo "${cdDir}" | sed 's/Desktop/デスクトップ/')
	paste_cmd "cd \"${cdDir}\""
else 
	paste_cmd "cd \"${cdDir}\""
fi
case "${terminalFocus}" in "OFF") wmctrl -a "Command Click";; esac
