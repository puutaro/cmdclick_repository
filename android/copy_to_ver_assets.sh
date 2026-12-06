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
scriptFileName=copy_to_ver_assets.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
echo "
	/home/xbabu/Desktop/share/android/fannels/preference
	/home/xbabu/Desktop/share/android/fannels/cmdclickConfig
" | awk \
	-v asset_ver_dir_path="/home/xbabu/Desktop/share/android/CommandClick/app/src/main/assets/appSystemDir/version" \
 '{
	gsub(/^[ \t]+/, "", $0)
	gsub(/[ \t]+$/, "", $0)
	if(!$0) next
	dirName = gensub(/.*\//, "", "1",  $0)
	fannelDirName = dirName"Dir"
	fannelJsName = dirName".js"
	srcDirPath = $0
	srcFannelJsPath = srcDirPath"/"fannelJsName
	srdFannelDirPath = srcDirPath"/"fannelDirName
	assetsFannelJsPath = asset_ver_dir_path"/"dirName"/"fannelJsName
	assetsFannelDirPath = asset_ver_dir_path"/"dirName"/"fannelDirName
	print "rm -rf \x22"assetsFannelDirPath"\x22"
	print "cp -avf \x22"srcFannelJsPath"\x22 \x22"assetsFannelJsPath"\x22"
	print "cp  -arvf \x22"srdFannelDirPath"\x22/. \x22"assetsFannelDirPath"\x22"
}' | sh

