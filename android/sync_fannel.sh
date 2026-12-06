#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes="addressSuffix:NUM=!2..255!1"
setVariableTypes="fannelName:CB=move2Images!imageAcTtest!settingAcTtest!textToSpeech2!urlScraper!ytScraper!webSearcher"
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=sync_fannel.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
addressSuffix=241
fannelName=move2Images
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
set -ue
readonly working_dir="${HOME}/Desktop/share/android/fannels/${fannelName}"
cd "${working_dir}"
readonly syncSrcDir="${working_dir}"
readonly syncDestiDir="/storage/emulated/0/Documents/cmdclick/AppDir/default"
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
	-e "ssh -p ${ssh_port}" \
	--exclude={'.idea/','.git/'} \
	"${syncSrcDir}/" \
	"${remove_server_ad}:${syncDestiDir}/"
# --exclude={'.idea/','repbash','repbash.go','go.sum','libs/','repbash_test.go','testdata/'}
# sshpass \
# 	-p "${r_user_name}" \
#  ssh -p ${ssh_port} \
#  	"${remove_server_ad}" \
#  	sudo cp -arvf \
#  		"${syncDestiDir}/${bin_name}" \
#  		"/usr/local/bin/repbash"

# sshpass \
# 	-p "${r_user_name}" \
#  ssh -p ${ssh_port} \
#  	"${remove_server_ad}" \
#  		sudo chmod +x "/usr/local/bin/repbash"

# sshpass \
# 	-p "${r_user_name}" \
#   ssh -p ${ssh_port} \
#  	"${remove_server_ad}" \
# "
# export PATH=$PATH;
# echo '### normal';
# repbash aa bb;
# echo '### no second'; 
# repbash aa; 
# echo '### err'; 
# repbash && echo ari || echo nasi;
# "
