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
scriptFileName=bulk_split_mp4.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetDirPath=/mnt/bigvol/bigshare/娯楽/move/variety2
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue
readonly mode=CPU

if [ ! -d "${targetDirPath}"  ];then
	echo "targetDirPath not exist: ${targetDirPath}"
	exit 1
fi

if echo "${targetDirPath}" | grep -qE "anime";then
	echo "forbiden anime: ${targetDirPath}"
	exit 1
fi
readonly CUR_DIR_PATH="$(dirname "${0}")"
readonly SPLIT_MP4_PATH="${CUR_DIR_PATH}/split_mp4.sh"

# --- 修正後（パターン1） ---
# targetDirPath 内の mp4 ファイルを逆順に並び替えて配列に格納
readonly mp4_files=$(\
	find "${targetDirPath}" \
		-mindepth 2 \
		-maxdepth 2 \
		-type f \
		-name '*.mp4' \
	| sort\
)
readonly mp4_dirs_num=$(echo "${mp4_files}" | wc -l)
mapfile \
	-t mp4_file_list \
	< <(\
		echo "${mp4_files}"
		)

times=1
for mp4File in "${mp4_file_list[@]}"; do
	echo "(${times}/${mp4_dirs_num}) bulk split ...: $mp4File" \
	| aku iro "color:blue,bold"
	bash \
		"${SPLIT_MP4_PATH}" \
		"${mp4File}" \
		"${mode}"
	times=$(( ${times} + 1 ))
done
