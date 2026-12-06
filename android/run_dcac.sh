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
scriptFileName=run_dcac.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


readonly grep_str="$(\
	echo "cd \${HOME}/Desktop/share/android/CommandClick"\
	| sed -r 's/([^a-zA-Z0-9_{} ])/\\\1/g'
)"
eval "$(\
	cat "${HOME}/.bashrc" \
	| sed -n "/${grep_str}/,\$p"
)" 2>/dev/null
# printenv
set -ue
readonly DOCAC_DIR_PATH="/home/xbabu/Desktop/share/android/cmds/dcac"
cd "${DOCAC_DIR_PATH}"
cargo run -- "/home/xbabu/Desktop/share/android/cmds/dcac/src/resources/test/parseLevel1.js"
# -o "bb"