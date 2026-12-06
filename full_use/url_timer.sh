#!/bin/bash

### LABELING_SECTION_START
# 指定時刻にURLを立ち上げる。
# DESCRIPTION: 説明, 
# TERGET_TIME: 指定したい時刻をhh:mmで設定
# TARGET_URL: 立ち上げたいURL
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=OFF
openWhere=CW
terminal_size=MAX
terminalFocus=OFF
editExecute=N
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=url_timer.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
DESCRIPTION=1qqq
TERGET_TIME=00:31
TARGET_URL=https://page.auctions.yahoo.co.jp/jp/auction/j1066741259
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

current_file_path="${0}"


end_least_target_time_than_current_time(){
	local culc_target_time="${TERGET_TIME//:/}"
	local culc_current_time="${1//:/}"
	if [ ${culc_target_time} -lt ${culc_current_time} ]; then
		echo "!! TERGET_TIME less current_time"
		sleep 2
		exit 0
	fi
}

echo_difference_target_and_current_time(){
	IFS=: read cur_hour cur_min <<< "${1}"
	IFS=: read target_hour target_min <<< "${TERGET_TIME}"
	# convert hours to minutes
	# the 10# is there to avoid errors with leading zeros
	# by telling bash that we use base 10
	total_old_minutes=$((10#$cur_hour*60 + 10#$cur_min))
	total_minutes=$((10#$target_hour*60 + 10#$target_min))
	echo "REACH_TIME: $((total_minutes - total_old_minutes)) minutes"
}

echo_timer_info(){
	local current_time="${1}"
	clear
	echo "DESCRIPTION: ${DESCRIPTION}"
	echo "TERGET_TIME: ${TERGET_TIME}"
	echo "CURRENT_TIME: ${current_time}"
	echo_difference_target_and_current_time \
		"${current_time}"
	echo "TARGET_URL: ${TARGET_URL}"
}

exec_lunchar_when_timer_hit(){
	while : 
	do
	local current_time=$(date '+%R')
	echo_timer_info \
		"${current_time}"
	end_least_target_time_than_current_time \
		"${current_time}"
	case "${TERGET_TIME}" in 
		"${current_time}")
			brave-browser \
				"${TARGET_URL}" >/dev/null 2>&1
			aplay "WAV_FILE_PATH"
			exit 0
			break
	;; esac
	sleep 59
	done
}
CURRNET_FILE_SHELL="$(\
	cat \
		<(cat "${0}") \
		<(echo "exec_lunchar_when_timer_hit" ) \
)"
current_dir_path="$(dirname $0)"
cmdclick_import_dir_path="$(dirname "${current_dir_path}")/import"
wav_file_path="${cmdclick_import_dir_path}/mixkit-elevator-announcement-bells-112.wav"
sed_wav_file_path="$(echo "${wav_file_path}" | sed -r 's/([^a-zA-Z0-9_])/\\\1/g')"
CURRNET_FILE_SHELL=$(echo "${CURRNET_FILE_SHELL}" | sed 's/WAV_FILE_PATH/'${sed_wav_file_path}'/g')
timer_title="timer "
case "${DESCRIPTION}" in 
	"") timer_title+="${TARGET_URL}" ;;
	*) timer_title+="${DESCRIPTION}"
;; esac
x-terminal-emulator -T "${timer_title}" -e bash -c "${CURRNET_FILE_SHELL}"
