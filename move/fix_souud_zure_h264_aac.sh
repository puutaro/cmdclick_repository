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
scriptFileName=fix_souud_zure_h264_aac.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
inputMp4=/mnt/bigvol/bigshare/娯楽/move/movie/愛の若草物語/愛の若草物語_1_28_0000_today_220000_20260420220621_20260420_220621.mp4
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ueo pipefail
 
if [ ! -f "${inputMp4}" ];then
	echo "inputMp4 not exist: ${inputMp4}"
	exit 1
fi
destPath="$(\
	yomel \
		title "convert dest path from input mp4" \
		--log \
		stage "pass inputMp4 path" \
		-cmd echo \
		--argSrcMp4 "${inputMp4}"\
		stage "convert dest path by replace" \
		-cmd sed \
		--optExtendRegex r \
		--argSubstitute --s 's/(\.mp4)$/_fix_zure\1/'\
)"
readonly  destPath

yomel \
	stage "fix sound zure h264 aac" \
	-cmd ffmpeg \
	--optIpnutForEizou i \
	--valMp4 "${inputMp4}" \
	--optLateStartBySec itsoffset \
	--valLateSec 0.3 \
	--optInputForSound i \
	--valMp4 "${inputMp4}" \
	--optMappingForEizou map \
	--valTakelnput0ForEizou 0:v \
	--optMappingForSound map \
	--valTakeInput1ForSound 1:a \
	--optCopyBothEizouAndAudio c \
	--val copy \
	--argDestMp4 "${destPath}"
