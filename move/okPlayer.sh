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
scriptFileName=okPlayer.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
PLAY_LIST_PATH=/home/haumi/デスクトップ/share/shell/cmdclick/move/okPlayer/playList/creyonSinchan.txt
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

BASE_DIR="/home/haumi/デスクトップ/share/shell/cmdclick/move/okPlayer"
LOG_DIR="${BASE_DIR}/log"
LUA_DIR="${BASE_DIR}/lua"
LUA_SCRIPT_PATH="${LUA_DIR}/playback_log.lua"

readonly CLEAN_NAME="${scriptFileName//[^a-zA-Z_]/}"
PLAY_LIST_ID="$(basename "${CLEAN_NAME}_${PLAY_LIST_PATH%.*}")"
LOG_FILE_PATH="${LOG_DIR}/${PLAY_LIST_ID}.tsv"
LAST_ENV_PATH="${LOG_DIR}/${PLAY_LIST_ID}.last.env"

mkdir -p "${LOG_DIR}"

OK_PLAYER_LOG_PATH="${LOG_FILE_PATH}" \
OK_PLAYER_LAST_PATH="${LAST_ENV_PATH}" \
mpv \
	--no-config \
	--load-scripts=no \
	--script="${LUA_SCRIPT_PATH}" \
	--playlist="${PLAY_LIST_PATH}" \
	--save-position-on-quit \
	--shuffle=no
	# --no-resume-playback
