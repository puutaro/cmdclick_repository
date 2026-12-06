#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes="addressSuffix:NUM=!2..100!1"
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=httpshd_build_and_scp.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
addressSuffix=3
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
set -ue
readonly working_dir="${HOME}/Desktop/share/android/cmds/httpshd"
readonly bin_name="httpshd_arm64"
cd "${working_dir}"
GOOS=linux GOARCH=arm64 CGO_ENABLED=1 CC=aarch64-linux-gnu-gcc \
	go build -o "${bin_name}" main.go

sleep 0.5
readonly syncSrcDir="${working_dir}"
readonly syncDestiDir="/home/cmdclick"
readonly address_prefix="192.168.0"
readonly ssh_address="${address_prefix}.${addressSuffix}"
readonly r_user_name="cmdclick"
readonly remove_server_ad="${r_user_name}@${ssh_address}"
readonly ssh_port=10022


echo "## syncSrcDir: ${syncSrcDir}"
echo "## syncDestiDir: ${syncDestiDir}"

# sshpass \
# 	-p "${r_user_name}" \
# 	rsync -avzP \
# 	-e "ssh -p ${ssh_port}" \
# 	--exclude={'.git', 'LICENSE','README.md','go.mod','go.sum','main.go','scripts'} \
# 	"${syncSrcDir}"/ \
# 	"${remove_server_ad}:${syncDestiDir}"/ 
sshpass \
	-p "${r_user_name}" \
	rsync -avzP \
	-e "ssh -p ${ssh_port}" \
	"${syncSrcDir}/${bin_name}" \
	"${remove_server_ad}:${syncDestiDir}/${bin_name}" 

sshpass \
	-p "${r_user_name}" \
 ssh -p ${ssh_port} \
 	"${remove_server_ad}" \
 	sudo cp -arvf \
 		"${syncDestiDir}/${bin_name}" \
 		"/usr/local/bin/httpshd"

sshpass \
	-p "${r_user_name}" \
 ssh -p ${ssh_port} \
 	"${remove_server_ad}" \
 		sudo chmod +x "/usr/local/bin/httpshd"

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
