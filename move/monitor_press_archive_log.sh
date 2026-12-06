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
scriptFileName=monitor_press_archive_log.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


readonly CUR_DIR_PATH="$(dirname "${0}")"
readonly FANNEL_DIR_PATH="${CUR_DIR_PATH}/monitor_capture_logDir"
readonly ALARM_MP3_PATH="${FANNEL_DIR_PATH}/ringtone.wav"
readonly CAPTURE_LOG_PATH="/mnt/bigvol/bigshare/娯楽/move/achive/press_log.txt"

echo -n "capture log... "
# ループに入る前に開始時間を記録（エポック秒）
START_TIME=$(date +%s)

while :
do
	con="$(cat "${CAPTURE_LOG_PATH}")"

	# 現在の経過時間を計算
	CURRENT_TIME=$(date +%s)
	ELAPSED=$((CURRENT_TIME - START_TIME))

	# \r で先頭に戻り、現在の経過秒数を出力（-n で改行を抑制）
	echo -ne "\rpress achive log monitoring... ${ELAPSED}秒"

	sleep 300
	sec_con="$(cat "${CAPTURE_LOG_PATH}")"

	diff_con="$(\
		awk 'NR==FNR{a[$0];next} !($0 in a)' \
			<(echo "${con}") \
			<(echo "${sec_con}")\
	)"

	if grep -qP "\tEND\t" <<< "${diff_con}";then
		# ヒットした時は、経過時間表示の後ろに被らないよう改行を入れてからメッセージを出す
		echo -e "\ndetect END"
		echo "${diff_con}" | aku iro
		play "${ALARM_MP3_PATH}" trim 0 00:30
	fi
done
