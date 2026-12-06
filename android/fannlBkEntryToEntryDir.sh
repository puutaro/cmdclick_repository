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
scriptFileName=fannlBkEntryToEntryDir.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue
readonly srcDir="/home/xbabu/Desktop/share/haumi-gp/erma-haumi/Public/gazou/cmdclick_image/fannel_bk/src_images"
readonly entryDir="${srcDir}/entry"
mkdir -p "${entryDir}"
find "${srcDir}" -mindepth 1 -maxdepth 1 -type d \
| awk  '{
	if(!$0) next
	printf "find \x22%s\x22 -mindepth 1 -maxdepth 1 -type d \n", $0
}' | bash | grep -E "/entry$" \
| awk  '{
	if(!$0) next
	printf "find \x22%s\x22 -mindepth 1 -maxdepth 1 -type f \n", $0
}' | bash \
| awk -v entryDir="${entryDir}"  '{
	if(!$0) next
	printf "cp -avf \x22%s\x22 \x22%s/\x22 \n", $0, entryDir
}'  | bash