#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="width:CB=1080!768!384!200"
setVariableTypes="lang:CB=ja!en!ko"
setVariableTypes="model:CB=base!large-v3-turbo!ko"
setVariableTypes="interval:NUM=!1..100!1"
setVariableTypes="vadFilter:CB=ON!OFF"
# setVariableTypes="outDirPath:DIR="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=real_kamisibai.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
title=無防備にパンチラ誘惑してくる小悪魔JK_橋本ありな
outDirPath=/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/橋本ありな/無防備にパンチラ誘惑してくる小悪魔JK_橋本ありな
width=384
prompt=
lang=ja
model=large-v3-turbo
interval=10
duration="02:35:00"
vadFilter=ON
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script


set -ue
# aku iro "bold,green" -i "mp4: $(basename "${srcMp4Path}")"
aku iro  "blue" -i "outDirPath: ${outDirPath}"
aku iro "color:green,bold" -i "prompt: ${prompt}"
aku iro "color:blue" -i "width: ${width}"
aku iro "color:green" -i "lang: ${lang}"

rm -rf "${outDirPath}"
mkdir -p "${outDirPath}"
readonly KAMISIBAI_DIR_PATH="$(dirname $0)/real_kamisibai"
readonly PY_SCRIPT_PATH="${KAMISIBAI_DIR_PATH}/real_kamisibai4.py"
readonly PULSE_SOURCE_ANAROG="$(\
	pactl list sources short \
	| grep analog \
	| grep monitor \
	| awk '{print $2}'\
)"
echo ${PULSE_SOURCE_ANAROG}
vadFilterOption=""
case "${vadFilter}" in
	"ON")
		vadFilterOption="--vad-filter"
		;;
esac
time \
PULSE_SOURCE="${PULSE_SOURCE_ANAROG}" \
${HOME}/venv/bin/python \
	"${PY_SCRIPT_PATH}" \
	--out "${outDirPath}" \
	--width "${width}" \
	--prompt "${prompt:-}" \
	--lang "${lang}" \
	--model "${model}" \
	--duration "${duration}" \
	--interval "${interval}" \
	--title "${title}" \
	--audio-src "${PULSE_SOURCE_ANAROG}" \
	${vadFilterOption}

readonly HTML_PATH="${outDirPath}/index.html"
brave-browser \
	"${HTML_PATH}"
