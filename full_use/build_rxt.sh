#!/bin/bash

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
scriptFileName=run_rxt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly WORKING_DIR_PATH="${HOME}/Desktop/share/shell/os_goods/rxt"
cd "${WORKING_DIR_PATH}"
pwd
cargo build --release
cp -vf \
	"${WORKING_DIR_PATH}/target/release/rxt" \
	"${WORKING_DIR_PATH}/rxt"
# cargo run  c2s aaBbbCcc -r
# cargo run src/main.rs -- c2s -r
