#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=Q!A"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=my_go_coding_test.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=A
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


readonly APP_DIR_PATH="$(dirname "$0")"
readonly FANNEL_NAME="$(basename "$0" | sed 's/\.sh$//')"
readonly FANNEL_DIR_PATH="${APP_DIR_PATH}/${FANNEL_NAME}Dir"
readonly QA_DIR_PATH="${FANNEL_DIR_PATH}/QA"

cd "${QA_DIR_PATH}"

readonly lankDirName=$(ls -F \
	| grep / \
	| sed 's/\/$//' \
	| fzf \
)
case "${mode}" in
	A)
		grepExtend=".go$"
		;;
	*)
		grepExtend=".md$"
		;;
esac

readonly qOrAPath=$(\
	find "${QA_DIR_PATH}/${lankDirName}" -mindepth 1 -maxdepth 1 -type d -printf "%f\n" \
	| fzf \
	| find "${QA_DIR_PATH}/${lankDirName}/$(cat)" -mindepth 1 -maxdepth 1 -type f \
	| grep -E "${grepExtend}" \
	| head -1 \
)
echo "${qOrAPath}"
case "${mode}" in
	A)
		batcat --theme=ansi "${qOrAPath}"
		;;
	*)
		glow -p "${qOrAPath}"
		;;
esac
