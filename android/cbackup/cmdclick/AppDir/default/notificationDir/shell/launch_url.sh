#!/bin/bash

current_dir_path=$(dirname $0)
fannelDirPath=$(cd "${current_dir_path}"; cd .. ; pwd)
launchPath="${fannelDirPath}/notification/launch_url_config.js"

send-broadcast \
    -a "com.puutaro.commandclick.url.launch" \
    -e "url=https://github.com/puutaro/CommandClick"
