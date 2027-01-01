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
scriptFileName=text2manga.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
STORY_PATH=/home/xbabu/デスクトップ/share/shell/cmdclick/kamisibai/text2mangaDir/story/story.txt
OUT_DIR_PATH="/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/manga/exp"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


ACTIVATE_SCRIPT="${HOME}/venv/bin/activate"
source "${ACTIVATE_SCRIPT}"

readonly CUR_DIR_PATH="$(dirname "${0}")"
readonly FANNEL_PATH="${CUR_DIR_PATH}/expDir"
readonly py_path="${FANNEL_PATH}/text2manga.py"
time "${HOME}/venv/bin/python" \
	"${py_path}" \
	--output-dir "${OUT_DIR_PATH}" \
	--prefix story \
	-f "${STORY_PATH}"
