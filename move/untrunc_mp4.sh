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
workingMp4Path=/mnt/bigvol/bigshare/娯楽/move/dorama2/VIVANT/VIVANT2023_4_9t4151_0000_today_524000_20261210170654_20261210_170654_pressss.mp4
brokenMp4Path=/mnt/bigvol/bigshare/娯楽/move/dorama2/VIVANT/VIVANT-2026_0000_today_140000_20261211100038_20261211_100038.mp4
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
