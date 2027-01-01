#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="YT_URL:STXT="
setVariableTypes="DOWNLOAD_DIR_PATH:STXT="
setVariableTypes="rootOutDirPath:STXT="
setVariableTypes="mode:CB=SRC!HTML!ALL"
setVariableTypes="width:CB=1080!768!384!200"
setVariableTypes="lang:CB=ja!en!ko"
setVariableTypes="model:CB=tiny!base!large-v3-turbo!large-v3!ko"
setVariableTypes="onGpu:CB=true!false"
setVariableTypes="vadFilter:CB=ON!OFF"
setVariableTypes="pageSize:NUM=!1..100!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=bulk_donwload_and_kamisibai_whisper.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL_LIST_PATH=/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/kami_whisper/20270101/play_list.py
DOWNLOAD_DIR_PATH=/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/kami_whisper/download
mode=ALL
rootOutDirPath=/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/kami_whisper/20270101
prompt=ハッキングの練習動画
lang=ja
model=large-v3
onGpu=false
vadFilter=ON
pageSize=50
sceneTitle="first"
sceneDirName="scene_01"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail
if [ ! -f "${URL_LIST_PATH}" ];then
	echo "URL_LIST_PATH not found: ${URL_LIST_PATH}"
	exit 1
fi
if [ ! -d "${DOWNLOAD_DIR_PATH}" ];then
	echo "DOWNLOAD_DIR_PATH not found: ${DOWNLOAD_DIR_PATH}"
	exit 1
fi
if [ ! -d "${rootOutDirPath}" ];then
	echo "rootOutDirPath not found: ${rootOutDirPath}"
	exit 1
fi
if [ "${rootOutDirPath}" = "${DOWNLOAD_DIR_PATH}" ];then
	echo "rootOutDirPath must not equal DOWNLOAD_DIR_PATH:rootOutDirPath ${rootOutDirPath}, DOWNLOAD_DIR_PATH: ${DOWNLOAD_DIR_PATH}"
	exit 1
fi
readonly CUR_DIR_PATH="$(dirname "$0")"
readonly YT_DOWNLOAD_SHELL_PATH="${CUR_DIR_PATH}/download_yt.sh"
readonly KAMISIBAI_SHELL_PATH="${CUR_DIR_PATH}/kamisibai_whisper.sh"

source "${HOME}/venv/bin/activate"
rm_and_mkdir() {
	local dir_path_arg="${1}"
	case "${dir_path_arg}" in
		"" | "/" | "/home" | "/home/xbabu")
			echo "エラー: 危険なパスです: ${dir_path_arg}" >&2
			exit 1
			;;
	esac
	rm -rf "${dir_path_arg}"
	mkdir -p "${dir_path_arg}"
}

DOWNLOAD_URLS=()
if [[ -f "$URL_LIST_PATH" ]]; then
    mapfile -t DOWNLOAD_URLS < <(tr -d '\r' < "$URL_LIST_PATH" | sed '/^[[:space:]]*$/d; /^[[:space:]]*#/d')
fi

TIMES=1
readonly TOTAL_TIMES="${#DOWNLOAD_URLS[@]}"
# 確認用
for yt_url in "${DOWNLOAD_URLS[@]}"; do
		printf '%s ' "[${TIMES}/${TOTAL_TIMES}]"
    printf '%s ' "$yt_url"
		rm_and_mkdir \
			"${DOWNLOAD_DIR_PATH}"
		safe_title=$(
			{
				max_retries=3
				retry_count=0
				sleep_sec=3
				title=""
				while true; do
					if title=$(yt-dlp --no-warnings --no-playlist --print "%(title)s" "$yt_url" 2>/dev/null) && [[ -n "$title" ]]; then
						printf '%s\n' "$title"
						break
					fi
					retry_count=$((retry_count + 1))
					if [ "$retry_count" -ge "$max_retries" ]; then
						echo "エラー: ${max_retries} 回試行しましたがタイトル取得に失敗しました。" >&2
						exit 1
					fi
					echo "タイトル取得に失敗しました。${sleep_sec}秒後に再試行します（${retry_count}/${max_retries}）..." >&2
					sleep "$sleep_sec"
				done
			} \
				| tr ' /' '__' \
				| sed -E 's/[[:space:]　/]+/_/g'
		)
		if [[ -z "${safe_title}" ]]; then
			echo "警告: タイトル取得失敗のためスキップ: ${yt_url}" >&2
			TIMES=$((TIMES + 1))
			continue
		fi
		printf '%s\n' "$safe_title"
		bash "${YT_DOWNLOAD_SHELL_PATH}" \
			"${yt_url}" \
			"${DOWNLOAD_DIR_PATH}"
    latest_mp4_path=$(
		find "${DOWNLOAD_DIR_PATH}" \
			-maxdepth 1 \
			-type f \
			-name '*.mp4' \
			-printf '%T@ %p\n' \
			| sort -nr \
			| head -n 1 \
			| cut -d' ' -f2-
	)
	if [ -z "${latest_mp4_path}" ]; then
	  echo "エラー: mp4 ファイルが見つかりません: ${DOWNLOAD_DIR_PATH}" >&2
	  exit 1
	fi
	outDirPath="${rootOutDirPath}/$safe_title"
	rm_and_mkdir \
		"${outDirPath}"
	bash "${KAMISIBAI_SHELL_PATH}" \
	  --mode "${mode}" \
	  --srcMp4Path "${latest_mp4_path}" \
	  --outDirPath "${outDirPath}" \
	  --prompt "${prompt}" \
	  --lang "${lang}" \
	  --model "${model}" \
	  --onGpu "${onGpu}" \
	  --vadFilter "${vadFilter}" \
	  --pageSize "${pageSize}" \
	  --sceneTitle "${sceneTitle}" \
	  --sceneDirName "${sceneDirName}"
		rm_and_mkdir \
			"${DOWNLOAD_DIR_PATH}"
	TIMES=$((${TIMES} + 1))
done
