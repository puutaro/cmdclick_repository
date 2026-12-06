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
scriptFileName=show_mp4_detail.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mp4Path=/mnt/bigvol/bigshare/娯楽/move/variety/偉人・敗北からの教訓/偉人・敗北からの教訓_鍋島直茂・化け猫騒動の真相と主家を支えた佐賀藩祖の苦悩_0000_today_005000_20261003185025_20261003_185025_pressss.mp4
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

ffprobe -hide_banner \
	"${mp4Path}"
