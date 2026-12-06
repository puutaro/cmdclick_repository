#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=exec!edit"
setVariableTypes="rsRawFile:CB=hello!04_expr!nom!alt!pair"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=testRust.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=exec
rsRawFile=pair
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
set -ue 

readonly rsFile="${rsRawFile}.rs"
cd "/home/xbabu/Desktop/share/shell/cmdclick/android/rust"
case "${mode}" in 
	"edit")
		echo "${rsFile}"
		touch "${rsFile}"
		subl "${rsFile}"

		sleep 1 && wmctrl -i -a "$(\
			wmctrl -lx \
			| awk '(\
				$0 ~ / sublime_text.Sublime_text / \
				|| $0 ~ / [sS]ubl.[sS]ubl /\
			){print $1}')" &
		exit 0
		;;
esac
rust-script "${rsFile}"
# ./${rsRawFile}
