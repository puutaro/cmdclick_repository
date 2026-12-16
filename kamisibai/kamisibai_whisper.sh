#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=SRC!HTML!ALL"
setVariableTypes="width:CB=1080!768!384!200"
setVariableTypes="lang:CB=ja!en!ko"
setVariableTypes="model:CB=tiny!base!large-v3-turbo!ko"
setVariableTypes="onGpu:CB=true!false"
setVariableTypes="vadFilter:CB=ON!OFF"
setVariableTypes="pageSize:NUM=!1..100!1"
# setVariableTypes="outDirPath:DIR="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=kamisibai_whisper.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=ALL
srcMp4Path=/home/xbabu/デスクトップ/bigshare/娯楽/move/story_neta/hack_wirus/3hhack/3時間でハッキング実践入門_5min_0000_today_040000_20260512150845_20260512_150845_end_trim.mp4
outDirPath=/home/xbabu/デスクトップ/bigshare/娯楽/move/story_neta/hack_wirus/3hhack/kami5minwhisper
prompt=ハッキングの練習動画
lang=ja
model=large-v3-turbo
onGpu=false
vadFilter=ON
pageSize=30
sceneTitle="first 5 minite"
sceneDirName="scene_02"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue
aku iro "bold,green" -i "mp4: $(basename "${srcMp4Path}")"
aku iro  "blue" -i "outDirPath: ${outDirPath}"
aku iro "color:green,bold" -i "prompt: ${prompt}"
aku iro "color:green" -i "model: ${model}"
aku iro "color:green" -i "lang: ${lang}"
aku iro "color:green" -i "onGpu: ${onGpu}"

readonly KAMISIBAI_DIR_PATH="$(dirname $0)/kamisibaiDir2"

make_image_with_capture(){
	rm -rf "${outDirPath}"
	mkdir -p "${outDirPath}"
	local py_script_path="${KAMISIBAI_DIR_PATH}/image_capture/make_image_capture_whisper.py"
	
	# オプションを格納する配列を定義
	local extraOptions=()

	case "${vadFilter}" in
		"ON")
			extraOptions+=(--vad-filter)
			;;
	esac

	if [ -n "${sceneTitle}" ]; then
		extraOptions+=(--scene-title "${sceneTitle}")
	fi

	if [ -n "${sceneDirName}" ]; then
		extraOptions+=(--scene-dir-name "${sceneDirName}")
	fi

	time \
		"${HOME}/venv/bin/python" \
		"${py_script_path}" \
		--src "${srcMp4Path}" \
		--out "${outDirPath}" \
		--prompt "${prompt}" \
		--lang "${lang}" \
		--model "${model}" \
		"${extraOptions[@]}"
}

make_html(){
	local py_script_path="${KAMISIBAI_DIR_PATH}/html_builder/make_html.py"
	time \
		${HOME}/venv/bin/python \
		"${py_script_path}" \
		--out "${outDirPath}" \
		--page-size "${pageSize}"
	local html_path="${outDirPath}/index.html"
	brave-browser \
		"${html_path}"
}

case "${mode}" in
	ALL)
		make_image_with_capture
		make_html
		;;
	SRC)
		make_image_with_capture
		;;
	HTML)
		make_html
		;;
esac
