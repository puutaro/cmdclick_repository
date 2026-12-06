#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminalFocus=ON
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=cat_to_clip.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
word=末永みゆのイメージビデオデビュー時
prefix=""
suffix=当時何歳？卒業前？
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
copyFunc(){
	local con="$(xclip -selection c -o)"
	echo -n "${con}"
	echo ""
	case "${con}" in
		"V") return 1
			;;
	esac
}
echo "${prefix} ${word} ${suffix}" \
| aku trm \
| xclip -selection c
