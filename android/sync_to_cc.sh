#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="addressSuffix:NUM=!2..100!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=sync_to_cc.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
addressSuffix=3
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


set -ue
e=""
readonly dir_or_file_path="${1}"

no_exist_msg(){
	echo "no exist ${1}"
	exit 1
}

find_ccjet_path(){
	local dir_or_file_path_inner="${1}"
	if [ -f "${dir_or_file_path_inner}" ];then
		dir_or_file_path_inner="$(\
			dirname "${dir_or_file_path_inner}"\
		)"
	fi
	local ccjet_dir_or_file_path_inner=""
	while :
	do
		case "${dir_or_file_path_inner}" in
			"/") break
				;;
		esac
		local find_con=$(\
			find \
				"${dir_or_file_path_inner}" \
				-mindepth 1 \
				-maxdepth 1\
				-type d \
		)
		ccjet_dir_or_file_path_inner=$(\
			echo "${find_con}" \
			| grep -E "\.ccjet$" \
			|| e=$?\
		)
		case "${ccjet_dir_or_file_path_inner}" in
			"") dir_or_file_path_inner=$(\
					cd "${dir_or_file_path_inner}"; cd ../; pwd\
				)
				;;
			*) break
				;;
		esac
	done
	echo "${ccjet_dir_or_file_path_inner}"
}
readonly ccjet_dir_path="$(\
	find_ccjet_path "${dir_or_file_path}"\
)"
if [ ! -d "${ccjet_dir_path}" ];then
	no_exist_msg ".ccjet dir"
fi
readonly root_dir_path="$(dirname "${ccjet_dir_path}")"
readonly fannel_path=$(\
	find "${root_dir_path}" \
	-mindepth 1 -maxdepth 1\
	-regextype posix-extended \
	-regex ".*\.(js)")
case "${fannel_path}" in 
	"") 
		no_exist_msg "fannel path"
		;; 
esac
if [ "$(echo "${fannel_path}" | wc -l)" -ge 2 ];then 
	no_exist_msg "fannel path"
fi
readonly fannel_name=$(basename "${fannel_path}")
readonly fannel_dir_path=$(\
	dirname "${fannel_path}"\
	| sed 's/$/\/'${fannel_name%\.js}'Dir/' \
)

readonly address_prefix="192.168.0"
readonly ssh_address="${address_prefix}.${addressSuffix}"
readonly r_user_name="cmdclick"
readonly remove_server_ad="${r_user_name}@${ssh_address}"
readonly ssh_port=10022
readonly IP_ADDRESS="192.168.0.3"
readonly USER_NAME="cmdclick"
readonly REMOTE_HOST_URL="${USER_NAME}@${IP_ADDRESS}"


readonly CUR_APP_DIR_PATH=$(\
	sshpass -p ${USER_NAME} ssh -p ${ssh_port} ${REMOTE_HOST_URL} "cat /etc/profile"  \
	| awk -v CUR_APP_DIR_PATH="CUR_APP_DIR_PATH" '{
		if($0 !~ CUR_APP_DIR_PATH) next
		gsub(/export/, "", $0)
		gsub(/^[ \t]+/, "", $0)
		gsub(/[ \t]+$/, "", $0)
		cur_app_dir_path_regex = CUR_APP_DIR_PATH"="
		gsub(cur_app_dir_path_regex, "", $0)
		gsub("\x22", "", $0)
		print $0
	}' \
)

sshpass \
	-p "${r_user_name}" \
	rsync -avzP \
	-e "ssh -p 10022" \
	"${fannel_dir_path}" \
	"${r_user_name}@${ssh_address}:${CUR_APP_DIR_PATH}"/ 

sshpass \
	-p "${r_user_name}" \
	rsync -avzP \
	-e "ssh -p 10022" \
	"${fannel_path}" \
	"${r_user_name}@${ssh_address}:${CUR_APP_DIR_PATH}"/ 
echo "copy ok"


readonly update_fannel_cmd="
source /etc/profile;
source /home/cmdclick/.bash_profile; 
send-broadcast \
	-a 'com.puutaro.commandclick.ubuntu_service.open_fannel' \
	-e \"fannel_dir_path=${CUR_APP_DIR_PATH}\" \
	-e \"fannel_name=${fannel_name}\" "

sshpass -p ${USER_NAME} \
	ssh -p ${ssh_port} ${REMOTE_HOST_URL} \
		"${update_fannel_cmd}"
