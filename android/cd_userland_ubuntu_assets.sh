#!/bin/bash

### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=cd_userland_ubuntu_assets.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
cd_dir="${HOME}/Desktop/share/UserLandSupp/UserLAnd-Assets-Ubuntu"
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script

sleep 1.5
paste_cmd(){
	local before_con=$(echo -n "$(xclip -selection c -o)")
	echo "${1}" | xclip  -selection c 
	wmctrl -a CCerminal || wmctrl -a terminal
	xdotool key Ctrl+Shift+v && xdotool key Return
	echo "${before_con}" | xclip  -selection c 
}

paste_cmd "cd \"${cd_dir}\""
case "${terminalFocus}" in "OFF") wmctrl -a "Command Click";; esac
