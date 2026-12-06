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
scriptFileName=diff_dir_file.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
dir1=/home/haumi/デスクトップ/share/move/tokusatu1
dir2=/mnt/bigvol/bigshare/娯楽/move/tokusatu
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
diff \
	<(find "${dir1}" -maxdepth 1 -mindepth 1 -type d  -printf "%f\n" | sort ) \
	<(find "${dir2}" -maxdepth 1 -mindepth 1 -type d   -printf "%f\n" | sort )
