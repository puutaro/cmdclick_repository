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
scriptFileName=detect_sound_eizou_diff.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mp4Path=/mnt/bigvol/bigshare/娯楽/move/variety/偉人・敗北からの教訓/偉人・敗北からの教訓_鍋島直茂・化け猫騒動の真相と主家を支えた佐賀藩祖の苦悩_0000_today_005000_20261003185025_20261003_185025_pressss.mp4
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# 映像の先頭PTSを取得
yomel \
	--log \
	/// "get eizou pts" \
	// "get eizou pts detail" \
	-c ffprobe \
	-o v \
	-v error \
	-o select_streams \
	-v v:0 \
	-o show_entries \
	-v frame=pts_time \
	-o of \
	-v default=noprint_wrappers=1:nokey=1 \
	-o read_intervals \
	-v "%1"  \
	-a "${mp4Path}" \
	// "get first" \
	-c head \
	-o 1

# 音声の先頭PTSを取得
yomel \
	--log \
	/// "get sound pts" \
	// "get soudn pts detail" \
	-c ffprobe \
	--log-filter "echo ''" \
	-o v \
	-v error \
	-o select_streams \
	-v a:0 \
	-o show_entries \
	-v packet=pts_time \
	-o of \
	-v default=noprint_wrappers=1:nokey=1 \
	-o read_intervals \
	-v "%1"  \
	-a "${mp4Path}" \
	// "get first" \
	-c head \
	-o 1
