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
setVariableTypes="model:CB=tiny!base!large-v3-turbo!ko"
# setVariableTypes="outDirPath:DIR="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=kamisibai_android.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
srcMp4Path=/storage/emulated/0/Documents/kami/mp4/キレかわ清楚の女子●生を我慢できずにメチャクチャ痴●してやったら…彼氏よりも俺のテクの虜に_浅野こころ_0000_today_022500_20260421070551_20260421_070551.mp4
outDirPath=/storage/emulated/0/Documents/kami/out
width=384
prompt="ああ、んっ、はぁ、はぁ、っ、……、アダルトビデオ。声なき喘ぎ声が多い。表題はキレかわ清楚の女子●生を我慢できずにメチャクチャ痴●してやったら…彼氏より も俺のテクの虜に_浅野こころ"
lang=ja
model=base
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


set -ue
echo  "mp4: $(basename "${srcMp4Path}")"
echo  "outDirPath: ${outDirPath}"
echo  "prompt: ${prompt}"
echo   "width: ${width}"
echo   "lang: ${lang}"

rm -rf "${outDirPath}"
mkdir -p "${outDirPath}"
readonly KAMISIBAI_DIR_PATH="$(dirname $0)/kamisibai_androidDir"
readonly PY_SCRIPT_PATH="${KAMISIBAI_DIR_PATH}/kamisibai.py"

taskset -c 0,1 nice -n 19 \
	python3 \
	"${PY_SCRIPT_PATH}" \
	--src "${srcMp4Path}" \
	--out "${outDirPath}" \
	--width "${width}" \
	--prompt "${prompt}" \
	--lang "${lang}" \
	--model "${model}" 

readonly HTML_PATH="${outDirPath}/index.html"

echo "HTML_PATH: ${HTML_PATH}"