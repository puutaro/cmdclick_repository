#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=ON
editExecute=ONCE
setVariableTypes="mode:CB=exec!set_svc!del_svc!check_cron"
setVariableTypes="dryRun:CB=ON!OFF"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=up_yomel_x.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=exec
dryRun=OFF
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


set -ueo pipefail

readonly first_arg="${1:-}"
case "${first_arg}" in
	"");;
	*)
		mode="${first_arg}"
		;;
esac

readonly fannel_dir_path=$(
	yomel \
		title "make fannel dir path" \
		stage "pass self dir path" \
		-cmd echo \
		--argSelfPath "${0}" \
		stage "convert fannel dir path" \
		-cmd sed \
		--argSubstitute --s 's/\.sh$/Dir/'
)
readonly LOG_PATH="${fannel_dir_path}/log/log.txt"
readonly EXEC_YOMEL_X_PATH="${fannel_dir_path}/exec_up_yomel_x.sh"
make_sanitize_posts_cmd(){
	local target_command="
		/usr/local/bin/yomel \
			--direct \
			stage 'exec yomel posts shell' \
			-cmd bash \
			--argShellPath '${EXEC_YOMEL_X_PATH}' \
			--lop	 browser-window-name \
			--val google-chrome.Google-chrome \
			--lop proc-name \
			--val chrome \
			--lop browser-cmd \
			--val google-chrome\
			>> '${LOG_PATH}' 2>&1
		"
	yomel \
		title "sanitize target cmd" \
		stage "pass target cmd" \
		-cmd echo \
		--arg "${target_command}" \
	    stage "clean-spaces" \
	    -cmd "tr" \
	    --opt "s" \
	    --arg --s ' ' \
	    stage "remove-newlines" \
	    -cmd "tr" \
	    --opt "d" \
	    --arg \
	    --s '\n' \
	    stage "remove-tabs" \
	    -cmd "tr" \
	    --opt "d" \
	    --arg --s '\t'
}
exec_posts(){
	local retry=3
	for i in $(seq $retry)
	do
		yomel \
			--direct \
			stage "exec yomel posts shell" \
			-cmd bash \
			--argShellPath "${EXEC_YOMEL_X_PATH}" \
			--lop	 browser-window-name \
			--val "google-chrome.Google-chrome" \
			--lop proc-name \
			--val "chrome" \
			--lop browser-cmd \
			--val "google-chrome" \
			${dryRunOpt} \
			2> >(tee -a ${LOG_PATH} >&2)
		local status=$?
		local statusSucess=0
		if [ ${status} -eq ${statusSucess} ];then
			break
		fi
		echo "retry: ${i}"
	done
}
case "${mode}" in
	exec)
		dryRunOpt=""
		case "${dryRun}" in
			"ON" )
				dryRunOpt="--lop dry-run"
				;;
		esac
		yomel \
			stage "sleep for waiting window steady" \
			-cmd sleep \
			--argWaitSec 5
		exec_posts
		;;
	set_svc)
		readonly exec_set_svc_path="${fannel_dir_path}/exec_register_cron.sh"
		yomel \
			--direct \
			stage "exec yomel posts shell" \
			-cmd bash \
			--argShellPath "${exec_set_svc_path}" \
			--argFirst "$(make_sanitize_posts_cmd)"
		;;
	del_svc)
		readonly exec_del_svc_path="${fannel_dir_path}/exec_del_svc.sh"
		yomel \
			--direct \
			stage "exec yomel posts shell" \
			-cmd bash \
			--argShellPath "${exec_del_svc_path}" \
			--argFirst "$(make_sanitize_posts_cmd)"
		;;
	check_cron)
		crontab -l
	;;
esac
