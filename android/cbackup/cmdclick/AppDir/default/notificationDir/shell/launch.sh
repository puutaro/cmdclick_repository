#!/bin/bash

current_dir_path=$(dirname $0)
fannelDirPath=$(cd "${current_dir_path}"; cd .. ; pwd)
launchPath="${fannelDirPath}/notification/launch_config.js"
exitShellPath="${fannelDirPath}/shell/exit.sh"
toastShellPath="${fannelDirPath}/shell/toast.sh"
echo  "INTENT_MONITOR_PATH: ${INTENT_MONITOR_PATH}" 
echo "launchPath: ${launchPath}"
echo  "APP_ROOT_PATH: ${APP_ROOT_PATH}"
echo  "HTTP2_SHELL_PATH: ${HTTP2_SHELL_PATH}"
echo  "INTENT_MONITOR_PATH: ${INTENT_MONITOR_PATH}"
channel_id="$(awk 'BEGIN {srand('"$RANDOM"');print int(rand() * 100000)}')"

noti \
	-t launch \
	-cn ${channel_id} \
	--icon-name copy \
	--importance high \
	--title test \
	--message "test msg" \
	--alert-once \
	--delete "shellPath=${exitShellPath}" \
	--button "label=TOAST,shellPath=${toastShellPath}" \
	--button "label=CANCEL,shellPath=${exitShellPath},args=${channel_id}"
