#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes="mode:CB=ls!delete"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=ls_archive_mp4.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=delete
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

readonly ARCHIVE_DIR_PATH="/mnt/bigvol/bigshare/娯楽/move/achive"

exec_ls(){
	# 読みやすい単位（M, Gなど）に自動変換して表示
	local cmd="
		mp4_path='%s'
		mp4_name=\$(basename \"\${mp4_path}\")
		stat -c%%s \"\${mp4_path}\"  | numfmt --to=iec  --suffix=B | sed -r \"s/^(.*)/\\\\1\t\${mp4_name}/\"
	"
	find "${ARCHIVE_DIR_PATH}"  \
		-type f \
		-name "*.mp4" \
	| awk -v cmd="${cmd}" '{
		# print cmd
		printf (cmd, $0)
		pinnt ""
	}' | bash | column -s -t
}


exec_ls
