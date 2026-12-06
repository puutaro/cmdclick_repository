#!/bin/bash


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminal_size=MAX
terminalFocus=ON
beforeCommand=
afterCommand=
scriptFileName=twitter_ref_url_bustar.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL1="https://akiblog.tech/?p=1458BACKSLASHttwitter api"
URL2=
URL3=
URL4=
URL5=
URL6=
URL7=
URL8=
URL9=
URL10=
URL11=
URL12=
URL13=
URL14=
URL15=
URL16=
URL17=
URL18=
URL19=
URL20=
URL21=
### CMD_VARIABLE_SECTION_END


VAL_CMD_VARIABLE_START="### CMD_VARIABLE_SECTION_START"
VAL_CMD_VARIABLE_END="### CMD_VARIABLE_SECTION_END"
VAL_BACKSLASH="BACKSLASH"
CURRENT_SHELL_PATH="${0}"

current_dir_path="$(dirname "${CURRENT_SHELL_PATH}")"
IMPORT_FOR_URL_BASTER_PATH="$(dirname "${current_dir_path}")/import/import_for_url_buster.sh"
. "${IMPORT_FOR_URL_BASTER_PATH}"
unset -v current_dir_path


main
