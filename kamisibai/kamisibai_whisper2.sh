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
setVariableTypes="model:CB=tiny!base!large-v3-turbo!large-v3!ko"
setVariableTypes="onGpu:CB=true!false"
setVariableTypes="vadFilter:CB=ON!OFF"
setVariableTypes="pageSize:NUM=!1..100!1"
# setVariableTypes="outDirPath:DIR="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=kamisibai_whisper2.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=ALL
srcMp4Path=/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/src/過去最大151.7兆円の予算案は「70点」…村上尚己「国債はあと10兆円、20兆円増やしても問題ない.mp4
outDirPath=/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/kami_whisper_exp/test/murakami_sound_maeshori_ato_check
prompt="民間の提言で政治が変わる 皇室典範改正・減税が実現 外国人政策も前進 柳ヶ瀬裕文 倉山満 渡瀬裕哉 小川清史 救国シンクタンク"
lang=ja
model=large-v3
onGpu=false
vadFilter=ON
pageSize=50
sceneTitle=
sceneDirName=
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue

usage() {
	cat <<EOF >&2
使い方: $0 [オプション]

CMD_VARIABLE_SECTION の変数を上書きできます:
  --mode <ALL|SRC|HTML>
  --srcMp4Path <PATH>
  --outDirPath <PATH>
  --prompt <TEXT>
  --lang <ja|en|ko|...>
  --model <MODEL>
  --onGpu <true|false>
  --vadFilter <ON|OFF>
  --pageSize <NUM>
  --sceneTitle <TEXT>
  --sceneDirName <NAME>
  -h, --help
EOF
}

while [ $# -gt 0 ]; do
	case "$1" in
		--mode)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			mode="$2"
			shift 2
			;;
		--mode=*)
			mode="${1#*=}"
			shift
			;;
		--srcMp4Path)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			srcMp4Path="$2"
			shift 2
			;;
		--srcMp4Path=*)
			srcMp4Path="${1#*=}"
			shift
			;;
		--outDirPath)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			outDirPath="$2"
			shift 2
			;;
		--outDirPath=*)
			outDirPath="${1#*=}"
			shift
			;;
		--prompt)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			prompt="$2"
			shift 2
			;;
		--prompt=*)
			prompt="${1#*=}"
			shift
			;;
		--lang)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			lang="$2"
			shift 2
			;;
		--lang=*)
			lang="${1#*=}"
			shift
			;;
		--model)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			model="$2"
			shift 2
			;;
		--model=*)
			model="${1#*=}"
			shift
			;;
		--onGpu)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			onGpu="$2"
			shift 2
			;;
		--onGpu=*)
			onGpu="${1#*=}"
			shift
			;;
		--vadFilter)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			vadFilter="$2"
			shift 2
			;;
		--vadFilter=*)
			vadFilter="${1#*=}"
			shift
			;;
		--pageSize)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			pageSize="$2"
			shift 2
			;;
		--pageSize=*)
			pageSize="${1#*=}"
			shift
			;;
		--sceneTitle)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			sceneTitle="$2"
			shift 2
			;;
		--sceneTitle=*)
			sceneTitle="${1#*=}"
			shift
			;;
		--sceneDirName)
			[ $# -ge 2 ] || { echo "エラー: $1 に値が必要です" >&2; exit 1; }
			sceneDirName="$2"
			shift 2
			;;
		--sceneDirName=*)
			sceneDirName="${1#*=}"
			shift
			;;
		-h|--help)
			usage
			exit 0
			;;
		--)
			shift
			break
			;;
		*)
			echo "不明なオプションです: $1" >&2
			usage
			exit 1
			;;
	esac
done

prompt=$(
	basename "${srcMp4Path}" \
	| sed 's/_end_trim_.*\.mp4$//g' \
	| sed 's/\.mp4$//g' \
	| sed -E "s/([%'])|[[:punct:]]/\1 /g" \
	| sed -E "s/([%']) /\1/g"
)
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
		--num-speakers 0 \
		--speaker-threshold	0.65 \
		"${extraOptions[@]}"
}

make_html(){
	local py_script_path="${KAMISIBAI_DIR_PATH}/site_maker/make_site.py"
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
