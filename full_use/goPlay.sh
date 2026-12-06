#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="func:CB=Yuusha!num_sec"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=goPlay.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
func=Yuusha
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


readonly APP_DIR_PATH="$(dirname "${0}")"
readonly FANNEL_NAME="$(basename "${0}" | sed 's/\.sh$//')"
readonly FANNEL_DIR_PATH="${APP_DIR_PATH}/${FANNEL_NAME}Dir"
readonly MAIN_GO_PATH="${FANNEL_DIR_PATH}/main.go"

cd "${FANNEL_DIR_PATH}"

ls "${FANNEL_DIR_PATH}"

cat <<EOF > "${MAIN_GO_PATH}"
package main

import (
   "play/pkg"
)

func main() {
	pkg.${func}()
}
EOF

go run "${MAIN_GO_PATH}"
