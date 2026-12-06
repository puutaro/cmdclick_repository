#!/bin/bash

current_dir_path=$(dirname $0)
fannelDirPath=$(cd "${current_dir_path}"; cd .. ; pwd)
launchPath="${fannelDirPath}/notification/toast_config.js"

toast -l "test messsage" 
# cat \
# 	"${launchPath}"  \
# 	| curl -X POST -d "$(cat)" "${INTENT_MONITOR_ADDRESS}"
	# > "${INTENT_MONITOR_PATH}" 

