#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=GPU!CPU!animeCpu"
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=bulk_framerate_to_30.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=CPU
targetDirPath=/home/xbabu/デスクトップ/share/move/ero_move/鈴原りこ
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue
readonly first_arg="${1:-}"
case "${first_arg}" in
	"");;
	*)
		targetDirPath="${first_arg}"
		;;
esac
if [ ! -d "${targetDirPath}"  ];then
	echo "targetDirPath not exist: ${targetDirPath}"
	exit 1
fi
readonly second_arg="${2:-}"
case "${second_arg}" in
	"");;
	*)
		mode="${second_arg}"
		;;
esac

readonly CUR_DIR_PATH="$(dirname "${0}")"
readonly FRAMERATE_TO_30_SHELL_PATH="${CUR_DIR_PATH}/framerate_to_30.sh"
readonly FANNEL_DIR_PATH="${CUR_DIR_PATH}/bulk_framerate_to_30Dir"
readonly ALARM_MP3_PATH="${FANNEL_DIR_PATH}/ringtone.wav"

readonly SERVER_IP="192.168.0.6"
readonly EXPORT_DIR="/mnt/bigvol/bigshare"
readonly MOUNT_POINT="/home/xbabu/デスクトップ/share/haumi"
readonly PASSWORD="1621"
is_haumi_mount(){
	# 相手のサーバーが公開しているリストの中に、指定のディレクトリがあるか判定
	if showmount -e "$SERVER_IP" 2>/dev/null | grep -q "$EXPORT_DIR"; then
		return 0
	    # ここに後続の mount コマンドなどを書けます
	    # sudo mount $SERVER_IP:$EXPORT_DIR /home/xbabu/デスクトップ/share/haumi
	fi
	return 1
}
err_handling(){
	if is_haumi_mount; then
		echo "${PASSWORD}"|  sudo -S mount "$SERVER_IP":"$EXPORT_DIR" "${MOUNT_POINT}" || true
		return 0
	fi
	while ! is_haumi_mount
	do
		sleep 10
		echo "mount check: ${SERVER_IP}:${EXPORT_DIR}" \
		| aku iro "color:red"
	done
	echo "${PASSWORD}"|  sudo -S mount "$SERVER_IP":"$EXPORT_DIR" "${MOUNT_POINT}"
}
# --- 修正後（パターン1） ---
# targetDirPath 内の mp4 ファイルを逆順に並び替えて配列に格納
readonly mp4_file_con=$(\
	find "${targetDirPath}" \
		-mindepth 1 \
		-maxdepth 1 \
		-type f \
		-name "*.mp4" \
	| sort\
	| shuf \
)
readonly mp4_files_num=$(echo "${mp4_file_con}" | wc -l)
mapfile \
	-t mp4_files \
	< <(\
		echo "${mp4_file_con}"
		)

times=1
for mp4 in "${mp4_files[@]}"; do
	echo "(${times}/${mp4_files_num}) [$(date "+%Y-%m-%d-%H%M%s")] framerate to 30 ...: $mp4" \
	| aku iro
	bash \
		"${FRAMERATE_TO_30_SHELL_PATH}" \
		"${mp4}" \
		"${mode}" || true
	err_handling
	times=$(( ${times} + 1 ))
done
# play "${ALARM_MP3_PATH}" trim 0 03:00
