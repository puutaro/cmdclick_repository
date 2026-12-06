#!/bin/bash

current_dir_path=$(dirname $0)
fannelDirPath=$(cd "${current_dir_path}"; cd .. ; pwd)
fannelDirNamePath=$(echo "${fannelDirPath}" | sed 's/Dir$//')
launchPath="${fannelDirPath}/notification/killThis_config.js"


send-broadcast \
	-a "com.puutaro.commandclick.ubuntu_service.background_cmd_kill" \
	-e "ubuntu_croutine_job_type="${fannelDirNamePath}""
# cat \
# 	"${launchPath}"  \
# 	| awk \
# 	'{
# 		gsub("KILL_JOB_TYPE", "'${fannelDirNamePath}'", $0)
# 		print $0
# 	}' \
# 	| curl -X POST -d @- "${INTENT_MONITOR_ADDRESS}"
