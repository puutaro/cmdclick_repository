#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=convert_mp4_to_gif.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mp4Path="/home/xbabu/ダウンロード/Screen_Recording_20240806_033127_CommandClick.mp4"
outDirPath="/home/xbabu/Desktop/share/temp/cc_default_image"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly tempOutDirPath="${outDirPath}/temp"
rm -rf "${tempOutDirPath}"
mkdir -p "${tempOutDirPath}"
cd "${tempOutDirPath}"
ffmpeg -i "${mp4Path}" -an -r 3 %04d.png

convert  "${outDirPath}/"*.png __mov.gif