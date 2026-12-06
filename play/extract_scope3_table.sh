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
scriptFileName=extract_scope3_table.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
cat /home/xbabu/Desktop/share/wbabu/e-dash-app/database/docs/scope3/schema/README.md \
| grep -E "^\|" \
| awk '{
	if ($0 !~ /.*\[([a-zA-Z0-9_-]*)\].*/) next
	$0 = gensub(/.*\[([a-zA-Z0-9_-]*)\].*/, "\\1", "1", $0)
	if(!$0) next
	print $0
}'  | xclip -selection c
con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo "${con}"  | xclip -selection c
