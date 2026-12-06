#!/bin/bash

### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=cd_create_open_linux.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
cd_dir="${HOME}/Desktop/share/shell/create_open_linux"
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script


cd_dir="$(echo "${cd_dir}" | sed 's/デスクトップ/Desktop/')"
sleep 1.5
paste_cmd(){
	local before_con=$(echo -n "$(xclip -selection c -o)")
	echo "${1}" | xclip  -selection c 
	wmctrl -a CCerminal && xdotool key Ctrl+Shift+v && xdotool key Return
	echo "${before_con}" | xclip  -selection c 
}

cd_dir=$(echo "${cd_dir}" | sed 's/デスクトップ/Desktop/')
if [ ! -e "${cd_dir}" ];then
	cd_dir=$(echo "${cd_dir}" | sed 's/Desktop/デスクトップ/')
	paste_cmd "cd \"${cd_dir}\""
else 
	paste_cmd "cd \"${cd_dir}\""
fi
case "${terminalFocus}" in "OFF") wmctrl -a "Command Click";; esac