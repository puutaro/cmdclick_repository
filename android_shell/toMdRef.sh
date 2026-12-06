#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=toMdRef.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
word="toolbar button config"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
echo "${word}" | awk '{print gensub(/[ ]/, "-", "g", tolower($0) )}'\
| xclip -selection c
readonly con="$(xclip -selection c -o)"
echo "${con}"
sleep 0.2
echo -n "${con}"  | xclip -selection c
