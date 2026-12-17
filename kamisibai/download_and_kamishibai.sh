#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="YT_URL:STXT="
setVariableTypes="DOWNLOAD_DIR_PATH:STXT="
setVariableTypes="outDirPath:STXT="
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
scriptFileName=download_and_kamishibai.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
YT_URL=https://www.youtube.com/watch?v=oFLVhH0A0gA
DOWNLOAD_DIR_PATH=/home/xbabu/デスクトップ/bigshare/娯楽/move/story_neta/movie/東京一極集中は日本を救うのか_都税5000億円の地方配分案_佐藤孝弘山形市長「一極集中は政策がつくった」
mode=ALL
outDirPath=/home/xbabu/デスクトップ/bigshare/娯楽/move/story_neta/movie/東京一極集中は日本を救うのか_都税5000億円の地方配分案_佐藤孝弘山形市長「一極集中は政策がつくった」kami_whisper_v3
prompt=ハッキングの練習動画
lang=ja
model=large-v3
onGpu=false
vadFilter=ON
pageSize=30
sceneTitle="first"
sceneDirName="scene_01"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue
readonly CUR_DIR_PATH="$(dirname "$0")"
readonly YT_DOWNLOAD_SHELL_PATH="${CUR_DIR_PATH}/download_yt.sh"
readonly KAMISIBAI_SHELL_PATH="${CUR_DIR_PATH}/kamisibai_whisper.sh"


bash "${YT_DOWNLOAD_SHELL_PATH}" \
	"${YT_URL}" \
	"${DOWNLOAD_DIR_PATH}"

readonly latest_mp4_path=$(
	find "${DOWNLOAD_DIR_PATH}" \
		-maxdepth 1 \
		-type f \
		-name '*.mp4' \
		-printf '%T@ %p\n' \
		| sort -nr \
		| head -n 1 \
		| cut -d' ' -f2-\
)
if [ -z "${latest_mp4_path}" ]; then
  echo "エラー: mp4 ファイルが見つかりません: ${DOWNLOAD_DIR_PATH}" >&2
  exit 1
fi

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


rm "${latest_mp4_path}"
readonly latest_parent="$(dirname "${latest_mp4_path}")"

if [ -z "$(find "${latest_parent}" -maxdepth 1 -type f -name '*.mp4')" ]; then
  rm -rf "${latest_parent}"
fi
