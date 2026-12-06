#!/bin/bash

current_dir_path=$(dirname $0)
fannelDirPath=$(cd "${current_dir_path}"; cd .. ; pwd)
launchPath="${fannelDirPath}/notification/exit_config.js"
channel_id="${1}"

noti \
	-t exit \
	-cn "${channel_id}" \

	