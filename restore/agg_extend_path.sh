#!/usr/bin/env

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
scriptFileName=agg_extend_path.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetDir=/media/xbabu/video/ups_bk/cur_disk_bk
extends="odt|odt.difbk.gz"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly logPath="/home/xbabu/デスクトップ/rshare/temp/agg.txt"

find "${targetDir}" \
	| grep -E "\\.(${extends})$"	\
	| grep -v "マイドライブ" \
	| tee "${logPath}"

	# | grep -P '[\p{Hiragana}\p{Katakana}\p{Han}]' \
