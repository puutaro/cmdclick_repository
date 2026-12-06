#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=ON
editExecute=ONCE
setVariableTypes="genre:CB=END!START!EXIT!ALL_FINISH!RENAME"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=delete_line_from_log_archive.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
genre=START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


case "${1:-}" in
    "");;
    *) genre="${1}"
    ;;
esac

readonly press_log_path="/mnt/bigvol/bigshare/娯楽/move/achive/press_log.txt"
readonly delete_log_con=$(\
	cat "${press_log_path}" \
	| grep -vP "\t${genre}\t"
)
sleep 0.5
echo "${delete_log_con}" \
> "${press_log_path}"
