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
setVariableTypes="model:CB=tiny!base!large-v3-turbo!large-v3"
setVariableTypes="llm_model:CB=off!Qwen/Qwen2-Audio-7B-Instruct"
setVariableTypes="onGpu:CB=true!false"
setVariableTypes="vadFilter:CB=ON!OFF"
setVariableTypes="pageSize:NUM=!1..100!1"
setVariableTypes="prompt:MTXT="
setVariableTypes="qwenPrompt:MTXT="
# setVariableTypes="outDirPath:DIR="
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=kamisibai_q.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=ALL
srcMp4Path=/home/xbabu/デスクトップ/bigshare/娯楽/move/ero_move/キレかわ清楚の女子●生を我慢できずにメチャクチャ痴●してやったら…彼氏よりも俺のテクの虜に_浅野こころ/キレかわ清楚の女子●生を我慢できずにメチャクチャ痴●してやったら…彼氏よりも俺のテクの虜に_浅野こころ_0000_today_022500_20260421070551_20260421_070551_end_trim_pressss.mp4
outDirPath=/home/xbabu/デスクトップ/bigshare/娯楽/move/ero_move/キレかわ清楚の女子●生を我慢できずにメチャクチャ痴●してやったら…彼氏よりも俺のテクの虜に_浅野こころ/浅野こころ痴漢紙芝居_30minbaseq
prompt=44Kt44Os44GL44KP5riF5qWa44Gu5aWz5a2Q4peP55Sf44KS5oiR5oWi44Gn44GN44Ga44Gr44Oh44OB44Oj44Kv44OB44Oj55e04peP44GX44Gm44KE44Gj44Gf44KJ4oCm5b285rCP44KI44KK44KC5L+644Gu44OG44Kv44Gu6Jmc44GrX+a1hemHjuOBk+OBk+OCjQ==
qwenPrompt=5piO56K644Gq5pel5pys6Kqe44Gu6KiA6JGJ44Gv44CB44OV44Kj44Op44O844KS5ZCr44KB5LiA5a2X5LiA5Y+l44Gd44Gu44G+44G+5pu444GN6LW344GT44GZ44GT44Go44CCCueEoemfs+OChOeSsOWig+mfs+OBruOBv+OBruWgtOWQiOOBr+OAjO+8iOOBquOBl++8ieOAjeOBqOOBoOOBkeWHuuWKm+OBmeOCi+OBk+OBqOOAggrliY3nva7jgY3jgoToqqzmmI7jga/kuIDliIfmm7jjgYvjgZrjgIHntZDmnpzjga7jgb/jgpLlh7rlipvjgZnjgovjgZPjgajjgII=
lang=ja
model=base
llm_model=Qwen/Qwen2-Audio-7B-Instruct
onGpu=false
vadFilter=OFF
pageSize=30
sceneTitle="first 5 minite"
sceneDirName="scene_01"
ACHIVE_DIR_PATH="/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/log"
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

prompt="$(printf "${prompt}" | base64 -d)"
qwenPrompt="$(printf "${qwenPrompt}" | base64 -d)"

set -ue
aku iro "bold,green" -i "mp4: $(basename "${srcMp4Path}")"
aku iro  "blue" -i "outDirPath: ${outDirPath}"
aku iro "color:green,bold" -i "prompt: ${prompt}"
aku iro "color:green,bold" -i "qwenPrompt: ${qwenPrompt}"
aku iro "color:green" -i "model: ${model}"
aku iro "color:green" -i "lang: ${lang}"
aku iro "color:green" -i "onGpu: ${onGpu}"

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

readonly KAMISIBAI_DIR_PATH="$(dirname $0)/kamisibaiDir2"

make_image_with_capture(){
	write_log \
		"$srcMp4Path" \
		"${outDirPath}" \
		"MAKE_IMAGE_START"
	rm -rf "${outDirPath}"
	mkdir -p "${outDirPath}"
	local py_script_path="${KAMISIBAI_DIR_PATH}/image_capture/make_image_capture.py"
	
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
	if [ -n "${prompt}" ]; then
		extraOptions+=(--prompt "${prompt}")
	fi
	if [ -n "${sceneDirName}" ]; then
		extraOptions+=(--qwen-prompt "${qwenPrompt}")
	fi

	time \
		"${HOME}/venv/bin/python" \
		"${py_script_path}" \
		--src "${srcMp4Path}" \
		--out "${outDirPath}" \
		--lang "${lang}" \
		--model "${model}" \
		--llm-model "${llm_model}" \
		"${extraOptions[@]}"

	write_log \
		"$srcMp4Path" \
		"${outDirPath}" \
		"MAKE_IMAGE_END"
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
