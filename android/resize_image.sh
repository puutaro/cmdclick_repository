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
scriptFileName=resize_image.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcPath=""
destPath=""
size="400x800"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

case "${destPath}" in
	"") destPath="${srcPath}"
		;;
esac
 
readonly file_name="$(basename ${srcPath})"
readonly temp_dir_path="$(dirname $0)/image_resize_temp"
rm -rf "${temp_dir_path}"
mkdir -p "${temp_dir_path}"
readonly tempPath="${temp_dir_path}/${file_name}"
convert \
	${srcPath} \
	-resize ${size} \
	"${tempPath}"
cp -avf \
	"${tempPath}" \
	"${destPath}"
rm -rf "${temp_dir_path}"