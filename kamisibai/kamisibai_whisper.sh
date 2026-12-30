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
scriptFileName=kamisibai_whisper.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=HTML
srcMp4Path="/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/src/民間の提言で政治が変わる！ 皇室典範改正・減税が実現 外国人政策も前進｜柳ヶ瀬裕文 倉山満 渡瀬裕哉 小川清史【救国シンクタンクLIVE】_end_trim_30min.mp4"
outDirPath=/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/kami_whisper/なぜ日本が30年停滞したのか？真の原因は「過剰な規制」だった【経済学者・蔵研也】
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
ACHIVE_DIR_PATH="/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/log"

readonly ID=$(date +"%Y%H%M%S")

calc_log_duration() {
  local mp4_path_arg="${1}"

  # ffprobeで動画の長さ（秒）を取得
  local duration=$(
    ffprobe \
      -v error \
      -show_entries format=duration \
      -of default=noprint_wrappers=1:nokey=1 \
      "$mp4_path_arg" \
      2>/dev/null
  )

  if [ -z "$duration" ] || [ "$duration" = "N/A" ]; then
    echo "${mp4_path_arg}: 長さを取得できませんでした" >&2
    return 1
  fi

  # 整数秒に変換（切り捨て）
  local total_sec=$(echo "$duration" | awk '{print int($1)}')

  local hours=$((total_sec / 3600))
  local minutes=$(((total_sec % 3600) / 60))
  local seconds=$((total_sec % 60))

  # 0より大きい単位だけを文字列に結合する
  local result=""
  if [ "$hours" -gt 0 ]; then
    result="${result}${hours}h"
  fi
  if [ "$minutes" -gt 0 ]; then
    result="${result}${minutes}min"
  fi
  result="${result}${seconds}s"
  echo "$result"
}

output_size(){
    local target_file_path="${1}"
    local size
    size=$(stat -c %s "${target_file_path}" 2>/dev/null) \
	    || { echo "-"; return 0; }
    echo "${size}" | numfmt --to=iec-i --suffix=B
}
output_dir_size() {
    local target_dir_path="${1}"
    local size

    # 存在しないパスが渡された場合は "-" を返す
    if [ ! -e "${target_dir_path}" ]; then
        echo "-"
        return 0
    fi

    # ディレクトリの合計バイト数を取得（ファイルが渡された場合も動作します）
    size=$(du -sb "${target_dir_path}" 2>/dev/null | cut -f1) \
        || { echo "-"; return 0; }

    # 取得値が空でないか確認
    if [ -z "${size}" ]; then
        echo "-"
        return 0
    fi

    echo "${size}" | numfmt --to=iec-i --suffix=B
}




write_log(){
	local inputMp4_arg="${1}"
	local output_dir="${2}"
	local state="${3}"
	local date="$(date '+%Y-%m-%d_%H:%M:%S')"
	local src_mp4_size="$(output_size "${inputMp4_arg}")"
	local press_dir_size="$(output_dir_size "${output_dir}")"
	local press_log_path="${ACHIVE_DIR_PATH}/move2image.json"
	local machin_name="$(hostnamectl hostname)"

	# ファイルが存在しない、または空の場合は初期構造 {"log": []} を作成
	if [ ! -s "${press_log_path}" ]; then
	  echo '{"log": []}' > "${press_log_path}"
	fi

	# 一時ファイルを作成
	tmp_file=$(mktemp)

	# 既存のJSONの .log 配列に新しいオブジェクトを追加して一時ファイルへ出力
	jq \
	  --arg id "$ID" \
	  --arg date "$date" \
	  --arg state "$state" \
	  --arg machin_name "$machin_name" \
	  --arg input_mp4 "$inputMp4_arg" \
	  --arg input_mp4_size "$src_mp4_size" \
	  --arg output_dir "$output_dir" \
	  --arg output_dir_size "$press_dir_size" \
	  '.log += [{
	    id: $id,
	    date: $date,
	    state: $state,
	    machin_name: $machin_name,
	    input_mp4: $input_mp4,
	    input_mp4_size: $input_mp4_size,
	    output_dir: $output_dir,
	    output_dir_size: $output_dir_size
	  }]' "${press_log_path}" > "$tmp_file" && mv "$tmp_file" "${press_log_path}"
}


make_image_with_capture(){
		write_log \
		"$srcMp4Path" \
		"${outDirPath}" \
		"MAKE_IMAGE_START"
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

		write_log \
		"$srcMp4Path" \
		"${outDirPath}" \
		"MAKE_IMAGE_END"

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
