#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=GPU!CPU!animeCpu"
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=dirRivBulk_framerate_to_30.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=CPU
targetDirPath=/mnt/bigvol/bigshare/娯楽/move/dorama
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue
if [ ! -d "${targetDirPath}"  ];then
	echo "targetDirPath not exist: ${targetDirPath}"
	exit 1
fi

readonly CUR_DIR_PATH="$(dirname "${0}")"
readonly BULK_FRAMERATE_TO_30_SHELL_PATH="${CUR_DIR_PATH}/bulk_framerate_to_30.sh"

# --- 修正後（パターン1） ---
# targetDirPath 内の mp4 ファイルを逆順に並び替えて配列に格納
readonly mp4_dir_con=$(\
	find "${targetDirPath}" \
		-mindepth 1 \
		-maxdepth 1 \
		-type d \
	| sort -r\
	| shuf \
)
readonly mp4_dirs_num=$(echo "${mp4_dir_con}" | wc -l)
mapfile \
	-t mp4_dirs \
	< <(\
		echo "${mp4_dir_con}"
		)

times=1
for mp4Dir in "${mp4_dirs[@]}"; do
	echo "(${times}/${mp4_dirs_num}) bulk framerate to 30 ...: $mp4Dir" \
	| aku iro "color:blue,bold"
	bash \
		"${BULK_FRAMERATE_TO_30_SHELL_PATH}" \
		"${mp4Dir}" \
		"${mode}"
	times=$(( ${times} + 1 ))
done
