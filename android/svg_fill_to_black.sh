#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=svg_fill_to_black.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
readonly SRC_DIR_PATH="$HOME/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/fannel_icons/frame_correct"
find "${SRC_DIR_PATH}" | grep -E "\.svg$" \
| awk '{
	printf "sed -i \x27s/fill=\x22none\x22/fill=\x22black\x22/\x27 \x22%s\x22\n", $0
}' \
| bash