#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminalFocus=ON
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=auto_apk_gen.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


xdotool mousemove  0 0
readonly win_id=$(\
	wmctrl -lx \
	| grep "jetbrains-studio.jetbrains-studio" \
	| grep "CommandClick" \
	| awk '{print $1}'\
)
wmctrl -i -a "${win_id}"
sleep 0.3
xdotool key alt+b
sleep 0.3
for i in $(seq 6)
do
xdotool key Up
# xdotool key Up
# xdotool key Up
# xdotool key Up
# xdotool key Up
# xdotool key Up
done
xdotool key Return
xdotool key Return
readonly pass="0805417a"

readonly key_type=$(echo "${pass}" | awk '{
	array_len = split($0, array, "")
	print_str = ""
	for (i=1; i<=array_len; i++){
		cur_char = array[i]
		print "xdotool key "cur_char
		# if(!print_str && print_str != 0) {
		# 	print_str = cur_char
		# 	continue
		# }
		# print_str = print_str""sprintf("+%s", cur_char)
	}
	print print_str
}')
# echo "${key_type}"
# exit 0
sleep 0.2
bash -c "${key_type}"
xdotool key Tab
xdotool key Tab
sleep 0.2
bash -c "${key_type}"
xdotool key Return
xdotool key Return


