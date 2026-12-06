#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=C
setVariableTypes=
beforeCommand=
afterCommand=
scriptFileName=grep_dir_file.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
searchPathWord=DIFBK_DIR_PATH
schdir="$HOME/デスクトップ/share/shell/os_goods/difbk/linux"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

if [ ! -d "${schdir}" ]; then
	schdir=$(echo "${schdir}" | sed 's/デスクトップ/Desktop/')
fi
rga "${searchPathWord}" "${schdir}"
