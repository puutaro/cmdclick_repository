#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes="endNum:NUM=!1..1000!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=rndRyokuhaku.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
endNum=60
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

echo $(($RANDOM % ${endNum}))|\
xclip -selection c
readonly con="$(xclip -selection c -o)"
echo "${con}"
# sleep 0.2
# echo -n "${con}"  | xclip -selection c
