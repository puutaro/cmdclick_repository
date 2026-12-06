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
scriptFileName=replace_svg_fill_black.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
 find /home/haumi/デスクトップ/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/fannel_icons/fannel_icons_recreate \
 | grep -E "2\.svg" \
 | awk '{
 	if(!$0) next
 	printf "sed -i \x27s/fill=\x22none\x22/fill=\x22black\x22/g\x27 \x22%s\x22\n", $0
 }' | bash 

