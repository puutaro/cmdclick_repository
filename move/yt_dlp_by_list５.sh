#!/bin/bash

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
scriptFileName=yt_dlp_by_list５.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
PLAY_LIST_PATH=/mnt/bigvol/bigshare/娯楽/move/variety2/三国志_高希希dorama/play_list/sanngokusi_p5.txt
SAVE_DIR=/mnt/bigvol/bigshare/娯楽/move/variety2/三国志_高希希dorama
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

CUR_DIR_PATH="$(dirname "${0}")"
FANNEL_DIR_PATH="${CUR_DIR_PATH}/okPlayer"
EXEC_YT_DLP_DIR_PATH="${FANNEL_DIR_PATH}/exec_list_yt_dlp.sh"


bash "${EXEC_YT_DLP_DIR_PATH}" \
	"${PLAY_LIST_PATH}" \
	"${SAVE_DIR}"
