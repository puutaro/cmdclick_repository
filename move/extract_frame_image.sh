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
scriptFileName=extract_frame_image.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcMp4Path=/home/haumi/デスクトップ/share/move2images_svc/images/move/move2images.mp4
outDirPath=/home/haumi/デスクトップ/share/move2images_svc/images/move/cut
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

if [ ! -f "${srcMp4Path}" ];then
	echo "srcMp4Path not found: ${srcMp4Path}"
	exit 1
fi
if [ ! -d "${outDirPath}" ];then
	echo "outDirPath not found: ${outDirPath}"
	exit 1
fi

ffmpeg \
	-i "${srcMp4Path}" \
	-vf fps=1/5 \
	"${outDirPath}/image_%04d.jpg"
