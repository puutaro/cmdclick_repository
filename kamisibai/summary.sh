#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=summary.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
SRC_PATH=/home/xbabu/デスクトップ/share/shell/cmdclick/kamisibai/expDir/summary/summary2.txt
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


ACTIVATE_SCRIPT="${HOME}/venv/bin/activate"
source "${ACTIVATE_SCRIPT}"

readonly CUR_DIR_PATH="$(dirname "${0}")"
readonly FANNEL_PATH="${CUR_DIR_PATH}/expDir"
readonly py_path="${FANNEL_PATH}/summary.py"
time "${HOME}/venv/bin/python" \
	"${py_path}" \
	"${SRC_PATH}"
