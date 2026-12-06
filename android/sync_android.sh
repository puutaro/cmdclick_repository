#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="addressSuffix:NUM=!2..100!1"
setVariableTypes="syncSrcDirName:CB=clipFormatMaker!cmdGpt35!cmdMusicPlayer!cmdMusicPlayerU!cmdYoutuber!cmdYoutuberU!ctsvViewer!fileManager!gCalendarFormatter!image2AsciiArt!newsSpeecher!ocrViewer!selectMenu!selectTyper!sendClipToGmail!sshTerminal!ttsPlayer!txtPdfViewer!webSearcher"
setVariableTypes="syncDestiDirName:CB=default!test2!sumTest2"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=sync_android.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
syncSrcDirName=fileManager
syncDestiDirName=test2
addressSuffix=2
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
readonly syncSrcDir="/home/xbabu/Desktop/share/android/fannels/${syncSrcDirName}"
readonly syncDestiDir="/storage/emulated/0/Documents/cmdclick/AppDir/${syncDestiDirName}"
readonly address_prefix="192.168.0"
readonly ssh_address="${address_prefix}.${addressSuffix}"
readonly r_user_name="cmdclick"
readonly remove_server_ad="${r_user_name}@${ssh_address}"
readonly ssh_port=10022


echo "## syncSrcDir: ${syncSrcDir}"
echo "## syncDestiDir: ${syncDestiDir}"

sshpass \
	-p "${r_user_name}" \
	rsync -avzP \
	-e "ssh -p 10022" \
	--exclude={'.git','.idea'} \
	"${syncSrcDir}"/ \
	"${r_user_name}@${ssh_address}:${syncDestiDir}"/ 

# echo "copy: ${syncSrcDir}"
# sshpass -p "${r_user_name}" \
# 	scp \
# 		-P "${ssh_port}" \
# 		-r "${syncSrcDir}" \
# 		"${remove_server_ad}:${desti_dir}/"

# echo "copy: ${copyFile}"
# sshpass -p "${r_user_name}" \
# 	scp \
# 		-P "${ssh_port}" \
# 		"${copyFile}" \
# 		"${remove_server_ad}:${desti_dir}/"
# echo copy ok
