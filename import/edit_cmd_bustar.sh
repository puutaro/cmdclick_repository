#!/bin/bash


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=ON
beforeCommand=
afterCommand=
scriptFileName=edit_cmd_bustar.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


readonly PWD_DIR_PATH="$(dirname "$0")"
readonly CMDCLICK_DIR_PATH="$(\
	dirname "${PWD_DIR_PATH}"\
)"
readonly IMPORT_DIR_PATH="${CMDCLICK_DIR_PATH}/import"
readonly IMPORT_PATH="${IMPORT_DIR_PATH}/import_for_cmd_bustar.sh"

. "${IMPORT_PATH}"

sleep 1
subl "${CMD_STOCK_TSV_PATH}"