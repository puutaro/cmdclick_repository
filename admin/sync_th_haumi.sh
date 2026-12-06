#!/bin/bash

get_usr(){
	echo "${1}" \
		| awk '{
			split($0, path_array, "/")
			print path_array[3]
		}'
}
get_desktop_path(){
	local en_desktop_path="${1}/Desktop"
	if [ -d "${en_desktop_path}" ];then
		echo "${en_desktop_path}"
		return
	fi
	local kana_desktop_path="${1}/デスクトップ"
	if [ -d "${kana_desktop_path}" ];then
		echo "${kana_desktop_path}"
		return
	fi
	echo "deskotp path not found"
	exit 0
}
insert_str_to_file(){
	local insert_str="${1}"
	local file_path="${2}"
	echo "### $FUNCNAME"
	echo "${!insert_str@}: ${insert_str}"
	echo "${!file_path@}: ${file_path}"
	
	if [ -z "${insert_str}" ] \
		|| [ -z "${file_path}" ]; then
			return
	fi
	local is_insert_str=$(\
		cat "${file_path}" \
		| grep "${insert_str}"\
	)
	test -n "${is_insert_str}" \
	&& return
	echo "${insert_str}" >> ${file_path}
}

# echo "type server share path ex) 192.168.0.6:/home/haumi/デスクトップ/share"
# read -e -p ": " SERVER_SHARE_PATH
readonly SERVER_SHARE_PATH="192.168.0.6:/home/haumi/デスクトップ/share"
readonly nfs_common="nfs-common"
case "$(apt list --installed "${nfs_common}"| grep "${nfs_common}")" in
	"")
		sudo apt-get install -y "${nfs_common}"
		;;
esac
readonly USER_NAME=$(get_usr "${0}")
readonly HOME_PATH="/home/${USER_NAME}"
readonly DESKTOP_PATH=$(get_desktop_path ${HOME_PATH})
readonly SHARE_PATH="${DESKTOP_PATH}/haumi"
case "$(mount | grep "${SHARE_PATH}")" in
	"")
		echo ari:write
		sudo mount ${SERVER_SHARE_PATH} "${SHARE_PATH}"
		;;
esac
readonly SHARE_DIR_PATH="${DESKTOP_PATH}/share"
readonly DST_SHARE_DIR_PATH="${SHARE_PATH}"

exec_sync(){
	local dir_name="${1}"
	local src_dir_path="${SHARE_DIR_PATH}/${dir_name}"
	local dst_dir_path="${DST_SHARE_DIR_PATH}/${dir_name}"
	echo "## ${dir_name}"
	# rsync -arvzP \
	unison \
		"${dst_dir_path}"/ \
		"${src_dir_path}"/ \
		-batch -prefer newer
	# rsync -arvzP \
	# 	"${src_dir_path}"/ \
	# 	"${dst_dir_path}"/
}

# shell
exec_sync "shell/cmdclick"
exec_sync "shell/os_goods/open_linux"
exec_sync "shell/os_goods/aku"
exec_sync "shell/os_goods/rxt"
exec_sync "shousetu"
# exec_sync "upsider"
