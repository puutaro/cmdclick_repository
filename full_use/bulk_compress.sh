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
scriptFileName=670.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcJanreDirPath="/home/haumi/デスクトップ/share/haumi-gp/erma-haumi/Public/娯楽/move/ero_move"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


find "${srcJanreDirPath}"\
	-mindepth 1 \
	-maxdepth 1 \
	-type d \
	-print0 \
| while IFS= read -r -d '' move_dir_path; do
    echo "comprress 処理中: ${move_dir_path}" | aku iro
    bash "${HOME}/デスクトップ/share/shell/cmdclick/full_use/compress_mp4.sh" \
    	"${move_dir_path}"

done
