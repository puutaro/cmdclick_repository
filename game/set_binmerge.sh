#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=install!make"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=set_binmerge.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=make
binDirPath=/mnt/bigvol/bigshare/娯楽/game/game/ROMs/ss/yuno
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

 
set -ue

readonly D_PKG_DIR_PATH="${HOME}/d_pkg"
readonly BINMERGE_DIR_PATH="${D_PKG_DIR_PATH}/binmerge"
readonly BINMERGE_NAME="$(basename "${BINMERGE_DIR_PATH}")"

exec_install(){
	# インストール（Goが必要）
	# sudo apt-get update
	# sudo apt-get install golang-go -y
	mkdir -p "${D_PKG_DIR_PATH}"
	cd "${D_PKG_DIR_PATH}"
	rm -rf "${BINMERGE_DIR_PATH}"
	# binmergeをダウンロード＆ビルド
	git clone https://github.com/putnam/${BINMERGE_NAME}.git
	# cd "${BINMERGE_DIR_PATH}"
	# go build -o binmerge .
	# sudo cp ${BINMERGE_NAME} /usr/local/bin
}

exec_make(){
	if [ ! -d "${binDirPath}" ];then
		echo "binDirPath not found: ${binDirPath}"
		exit 1
	fi
	cd "${binDirPath}"

	local merged_mark="_Merged"
	ls "${binDirPath}" \
		| grep -E -e  "\.cue$" -e "\.bin$" -e "\.m3u" \
		| grep "${merged_mark}" \
		| sed -r 's/^(.*)/rm -f "\1"/'\
		| bash 

	local genBinName=$(ls "${binDirPath}" | grep -E "\.bin$" | head -1 | sed 's/^/gen_/')
	local genRawName="${genBinName%.bin}"
	local cues=$(ls "${binDirPath}" | grep -E "\.cue$")

	local bk_ifs="${IFS}"
	IFS=$'\n'
	local cue_list=(${cues})
	echo cue_list ${cue_list[@]}
	IFS="${bk_ifs}"
	local binmerge_cmd_path="${BINMERGE_DIR_PATH}/${BINMERGE_NAME}"
	local times=1
	for cue in "${cue_list[@]}"
	do
		echo "## ${times} ${cue}"
		${binmerge_cmd_path} "${cue}" "${genRawName}${merged_mark}${times}"
		times=$(( ${times} + 1  ))
	done
	local genm3uName="${genRawName}${merged_mark}.m3u"
	ls "${binDirPath}" | grep -E "\.cue$" | grep "${merged_mark}" > "${genm3uName}"
}

case "${mode}" in
	"install")
		exec_install
		;;
	"make")
		exec_make
		;;
esac
