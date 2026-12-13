#!/usr/bin/env bash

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
scriptFileName=write_ip_address.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly CUR_PARRENT_DIR_PATH="$(dirname $(dirname "${0}"))"
readonly ADMIN_DIR_PATH="${CUR_PARRENT_DIR_PATH}/admin"
readonly SLEEP_MONITOR_DIR_PATH="${ADMIN_DIR_PATH}/sleep_monitorDir"
readonly PIAR_IP_TXT_PATH="${SLEEP_MONITOR_DIR_PATH}/piar_ping.txt"

hostname -I | awk '{print $1}' \
 > "${PIAR_IP_TXT_PATH}"