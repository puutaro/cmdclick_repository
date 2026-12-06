#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="switch:CB=ON!OFF"
setVariableTypes="rotate:CB=normal!left!right!inverted"
setVariableTypes="resorution:CB=1920x1080!1280x1024!1024x768"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=set_e_link13_display.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
switch=OFF
resorution=1024x768
output="DisplayPort-1"
rotate=normal
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

case "${switch}" in
	OFF)
		xrandr \
		--output HDMI-A-0 \
		--mode 1920x1080 \
		--rotate normal \
		--output DisplayPort-1 --off
		exit 0
		;;
esac
		# --OUTPUT HDMI-A-0 \
		# --MODE 1920X1080 \
		# --ROTATE NORMAL \
		# 		--mode $resorution	 \
		# --rotate ${rotate}\
		# 		--mode 1920x1080 \
		# --rotate normal \


readonly xrandr_cmd=$(\
	echo "xrandr \
		--output HDMI-A-0 \
		--off \
		--output ${output} \
	    --mode ${resorution} \
		--rotate ${rotate}"\
	|  sed 's/[ \t][ \t]*/ /g' \
)
echo "${xrandr_cmd}" \
| aku iro
bash -c "${xrandr_cmd}"
