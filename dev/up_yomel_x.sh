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
dryRun=ON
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
		/// "make fannel dir path" \
		// "pass self dir path" \
		-c echo \
		-aSelfPath "${0}" \
		// "convert fannel dir path" \
		-c sed \
		-aSubstitute --s 's/\.sh$/Dir/'
)
readonly LOG_PATH="${fannel_dir_path}/log/log.txt"
readonly EXEC_YOMEL_X_PATH="${fannel_dir_path}/exec_up_yomel_x.sh"
make_sanitize_posts_cmd(){
	local target_command="
		/usr/local/bin/yomel \
			--direct \
			// 'exec yomel posts shell' \
			-c bash \
			-aShellPath '${EXEC_YOMEL_X_PATH}' \
			--o	 browser-window-name \
			-v google-chrome.Google-chrome \
			--o proc-name \
			-v chrome \
			--o browser-cmd \
			-v google-chrome\
			>> '${LOG_PATH}' 2>&1
		"
	yomel \
		/// "sanitize target cmd" \
		// "pass target cmd" \
		-c echo \
		-a "${target_command}" \
	    // "clean-spaces" \
	    -c "tr" \
	    -o "s" \
	    -a --s ' ' \
	    // "remove-newlines" \
	    -c "tr" \
	    -o "d" \
	    -a \
	    --s '\n' \
	    // "remove-tabs" \
	    -c "tr" \
	    -o "d" \
	    -a --s '\t'
}
exec_posts(){
	local retry=3
	for i in $(seq $retry)
	do
		yomel \
			--direct \
			// "exec yomel posts shell" \
			-c bash \
			-aShellPath "${EXEC_YOMEL_X_PATH}" \
			--o browser-window-name \
			-v "google-chrome.Google-chrome" \
			--o proc-name \
			-v "chrome" \
			--o browser-cmd \
			-v "google-chrome" \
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
				dryRunOpt="--o dry-run"
				;;
		esac
		yomel \
			// "sleep for waiting window steady" \
			-c sleep \
			-aWaitSec 5
		exec_posts
		;;
	set_svc)
		readonly exec_set_svc_path="${fannel_dir_path}/exec_register_cron.sh"
		yomel \
			--direct \
			// "exec yomel posts shell" \
			-c bash \
			-aShellPath "${exec_set_svc_path}" \
			-aFirst "$(make_sanitize_posts_cmd)"
		;;
	del_svc)
		readonly exec_del_svc_path="${fannel_dir_path}/exec_del_svc.sh"
		yomel \
			--direct \
			// "exec yomel posts shell" \
			-c bash \
			-aShellPath "${exec_del_svc_path}" \
			-aFirst "$(make_sanitize_posts_cmd)"
		;;
	check_cron)
		crontab -l
	;;
esac
