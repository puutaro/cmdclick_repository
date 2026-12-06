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
scriptFileName=fix_oto_zure_pressss.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
inputMp4=/mnt/bigvol/bigshare/娯楽/move/variety/偉人・敗北からの教訓/偉人・敗北からの教訓_鍋島直茂・化け猫騒動の真相と主家を支えた佐賀藩祖の苦悩_0000_today_005000_20261003185025_20261003_185025_pressss.mp4
offset=0.021333
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


set -ueo pipefail
 
if [ ! -f "${inputMp4}" ];then
	echo "inputMp4 not exist: ${inputMp4}"
	exit 1
fi
readonly destPath="$(\
	yomel \
		/// "convert dest path from input mp4" \
		--log \
		// "pass inputMp4 path" \
		-c echo \
		-aSrcMp4 "${inputMp4}"\
		// "convert dest path by replace" \
		-c sed \
		-oExtendRegex r \
		-aSubstitute --s 's/(\.mp4)$/_fix_zure\1/'\
)"
ffmpeg \
	-i "${inputMp4}" \
	-itsoffset "${offset}" \
	-i ${inputMp4} \
	-map 0:v:0 \
	-map 1:a:0 \
	-c copy "${destPath}"
