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
scriptFileName=untrunc_mp4.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
workingMp4Path=/mnt/bigvol/bigshare/娯楽/move/variety/プラネット・ダイナソー/プラネット・ダイナソー_0000_today_031500_20260711172326_20260711_172326.mp4
brokenMp4Path=/mnt/bigvol/bigshare/娯楽/move/variety/仰天ふしぎプラネットシリーズ1/仰天ふしぎプラネットシリーズ1_0000_today_505400_20260712000134_20260712_000134.mp4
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
untrunc \
	"${workingMp4Path}" \
	"${brokenMp4Path}"
