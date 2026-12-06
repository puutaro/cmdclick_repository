#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="quality:NUM=!1..100!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=resize_image_in_dir.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcDirPath=/home/xbabu/Desktop/share/android/commandclick-repository/fannel/pulseReceiverDir/settingImages/capture/partPng
destDirPath=
size="400x800"
quality=80
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

case "${destDirPath}" in
	"") destDirPath="${srcDirPath}"
		;;
esac
 
readonly file_name="$(basename ${srcDirPath})"
readonly temp_dir_path="$(dirname $0)/image_resize_temp"
rm -rf "${temp_dir_path}"
mkdir -p "${temp_dir_path}"
readonly tempDirPath="${temp_dir_path}"
find "${srcDirPath}" -maxdepth 1 -mindepth 1 -type f | grep -e "\.jpg$" -e "\.png$"\
 | awk \
 	-v destDirPath="${destDirPath}" \
 	-v tempDirPath="${tempDirPath}" \
 	-v size="${size}" \
 	-v quality="${quality}" \
 '{
	path_array_len = split($0, path_array, "/")
	srcDirPath = ""
	for (i = 1; i<=path_array_len-1; i++){
		srcDirPath = sprintf("%s/%s", dirPath, path_array[i])
	}
	gsub(/[/]+/, "/", srcDirPath)
	fileName = path_array[path_array_len]
	fileExtend = fileName
	gsub(/.*\./, "", fileExtend)
	fileRawName = gensub(/\.[a-zA-Z]+$/, "", "g", fileName)
	srand('"$RANDOM"'); rnd = rand()
	suffix = int(rnd * 10000) 
	tempPath = sprintf("%s/%s_%s.%s", tempDirPath, fileRawName, suffix, fileExtend)
	gsub(/[/]+/, "/", destPath)
	srcPath = $0
	printf "convert \x22%s\x22 -resize \x22%s\x22 -quality \x22%d\x22 \x22%s\x22\n", srcPath, size, quality, tempPath
}END {
	printf "rm -rf \x22%s\x22\n", destDirPath
	printf "mkdir -p \x22%s\x22\n", destDirPath
	printf "cp -arvf \x22%s\x22/* \x22%s\x22/\n", tempDirPath, destDirPath
}' | bash
rm -rf "${temp_dir_path}"
