#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="muriyari:CB=on!off"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=untrunc_mp4.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
workingMp4Path=/mnt/bigvol/bigshare/娯楽/move/dorama2/坂の上の雲/08lawLoadSample.mp4
brokenMp4Path=/mnt/bigvol/bigshare/娯楽/move/dorama2/坂の上の雲/坂の上の雲_0000_today_503000_20260817162211_20260817_162211.mp4
muriyari=off
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

if [  ! -f  "${workingMp4Path}" ];then
	echo "workingMp4Path not found :${workingMp4Path}"
	exit 1
fi
if [  ! -f  "${brokenMp4Path}" ];then
	echo "brokenMp4Path not found :${brokenMp4Path}"
	exit 1
fi
s_option=""
case "${muriyari}" in
	on) s_option="-s";;
esac
untrunc \
	${s_option} \
	"${workingMp4Path}" \
	"${brokenMp4Path}"
