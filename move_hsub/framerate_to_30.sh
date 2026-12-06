#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="mode:CB=GPU!CPU!animeCpu"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=framerate_to_30.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
mode=animeCpu
inputMp4=/home/haumi/デスクトップ/share/temp/move/anime/aa/BANANA-FISH_0000_today_505000_20260527235039_20260527_235039_pressss_end_trim.mp4
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -ue

e=""
readonly ACHIVE_DIR_PATH="/mnt/bigvol/bigshare/娯楽/move/achive"
readonly COMPRESS_EXTEND="_pressss.mp4"

readonly first_arg="${1:-}"
case "${first_arg}" in
	"");;
	*)
		inputMp4="${first_arg}"
		;;
esac
if [ ! -f "${inputMp4}" ];then
	echo "not found ${inputMp4}"
	exit 0
fi
if [ -n "$(echo "${inputMp4}" | grep -E "${COMPRESS_EXTEND}$")" ];then
	echo "already exist inputMp4: ${inputMp4}" \
	| aku iro "color:blue"
	exit 0
fi
readonly second_arg="${2:-}"
case "${second_arg}" in
	"");;
	*)
		mode="${second_arg}"
		;;
esac
# is_vaapi_recorded_video() {
#     local target_file="$1"
    
#     # 各種情報を抽出 (nokey=1 で値だけを取得)
#     local v_codec a_codec v_level
#     v_codec=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$target_file")
#     a_codec=$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$target_file")
    
#     # 映像ストリームの「レベル」を取得（level 40 の場合、ffprobeは「40」を返します）
#     v_level=$(ffprobe -v error -select_streams v:0 -show_entries stream=level -of default=noprint_wrappers=1:nokey=1 "$target_file")

#     # 判定条件：
#     # 映像が h264 且つ 音声が aac 且つ 映像レベルが 40 (Level 4.0) であること
#     echo "# ${FUNCNAME[0]}"
#     echo "v_codec: ${v_codec}"
#     echo "a_codec: ${a_codec}"
#     echo "v_level: ${v_level}"
#     if [ "$v_codec" = "h264" ] && [ "$a_codec" = "aac" ] && [ "$v_level" = "40" ]; then
#         return 1
#     fi
#     return 0
# }
# is_i965_vaapi_video() {
#     local target_file="$1"
#     # ファイルが存在しない、または空の場合は偽(1)を返す
#     [ ! -s "$target_file" ] && return 1
#     # 各種情報の抽出
#     local v_codec a_codec v_profile a_bitrate
#     v_codec=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$target_file")
#     a_codec=$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$target_file")
#     # 映像のプロファイルを取得（Constrained Baseline や Main など）
#     v_profile=$(ffprobe -v error -select_streams v:0 -show_entries stream=profile -of default=noprint_wrappers=1:nokey=1 "$target_file")
#     # 音声のビットレートを取得（128k指定なので、およそ 128000 前後の数値になる）
#     a_bitrate=$(ffprobe -v error -select_streams a:0 -show_entries stream=bit_rate -of default=noprint_wrappers=1:nokey=1 "$target_file" 2>/dev/null)
#     # 判定条件：
#     # 1. 映像が h264
#     # 2. 音声が aac
#     # 3. 音声のビットレートが 120k〜135k の間（-b:a 128k の範囲内）
#     # 4. VAAPI(i965)のH.264書き出し特有のプロファイル（通常 "Main" または "High"）
#     echo "# ${FUNCNAME[0]}"
#     echo "v_codec: ${v_codec}"
#     echo "a_codec: ${a_codec}"
#     echo "v_profile: ${v_profile}"
#     echo "a_bitrate: ${a_bitrate}"
#     if [ "$v_codec" = "h264" ] && [ "$a_codec" = "aac" ]; then
#         # 音声ビットレートの範囲チェック（空でなければ、120000〜135000の間か判定）
#         if [ -n "$a_bitrate" ] && [ "$a_bitrate" -ge 120000 ] && [ "$a_bitrate" -le 135000 ]; then
#             # i965のデフォルト挙動に合わせ、プロファイルが空でなく、一般的な値であるか
#             if [ "$v_profile" = "Main" ] || [ "$v_profile" = "High" ] || [ "$v_profile" = "Constrained Baseline" ]; then
#                 return 1 # 一致（真）
#             fi
#         fi
#     fi
#     return 0 # 不一致（偽）
# }
# case "${mode}" in
# 	animeCpu);;
# 	*)
# 		if is_vaapi_recorded_video "${inputMp4}" \
# 				&& is_i965_vaapi_video "${inputMp4}"; then
# 			echo "[${mode}] no require compress: ${inputMp4}" \
# 			| aku iro "color:blue"
# 			exit 0
# 		fi
# 		;;
# esac

readonly outputMp4DirPath="$(dirname "${inputMp4}")"
mkdir -p "${outputMp4DirPath}"
readonly inputMp4Name="$(basename "${inputMp4}")"
readonly mvMp4path="${ACHIVE_DIR_PATH}/${inputMp4Name}"
if [ -f "${mvMp4path}" ];then
	echo "already compress inputMp4 ${inputMp4}" \
	| aku iro "color:blue"
	exit 0
fi
readonly outputMp4Name="${inputMp4Name%.mp4}${COMPRESS_EXTEND}"
readonly outputMp4="${outputMp4DirPath}/${outputMp4Name}"
detect_compressing(){
	local output_mp4_path_arg="${1}"
	local prev_size="$(stat -c %s "${output_mp4_path_arg}" 2>/dev/null || echo 0)"
	sleep 20 | pv
	local cur_size="$(stat -c %s "${output_mp4_path_arg}"  2>/dev/null || echo 0)"
	case "${cur_size}" in
		"${prev_size}") return 1
		;; 
	esac
	return 0
}
if [ -f "${outputMp4}" ];then
	detect_compressing "${outputMp4}" \
		&& echo "this mp4 compressing: ${outputMp4}" \
			| aku iro "color:blue" \
		&& exit 0 \
		|| e=$?
	rm -rf "${outputMp4}"
fi
output_size(){
    local target_file_path="${1}"
    local size
    size=$(stat -c %s "${target_file_path}" 2>/dev/null) \
	    || { echo "-"; return 0; }
    echo "${size}" | numfmt --to=iec-i --suffix=B
}
write_log(){
	local inputMp4_arg="${1}"
	local outputMp4_arg="${2}"
	local state="${3}"
	local date="$(date '+%Y-%m-%d_%H:%M:%S')"
	local src_size="$(output_size "${inputMp4_arg}")"
	local press_size="$(output_size "${outputMp4_arg}")"
	local press_log_path="${ACHIVE_DIR_PATH}/press_log.txt"
	local machin_name="$(hostnamectl hostname)"

	echo -e "${date}\t${state}\t${machin_name}\t${src_size}\t${press_size}\t${inputMp4_arg}" \
		>> "${press_log_path}"
}
write_log \
	"${inputMp4}" \
	"" \
	"START"
readonly ffmpeg_cmd="${HOME}/d_pkg/ffmpeg/ffmpeg"

cleanup() {
    echo -e "\n[INFO] 割り込み信号を検知しました。一時ファイルを削除します..."
    rm -f "${outputMp4}"
    echo "[INFO] 削除完了: ${outputMp4}"
    write_log "${inputMp4}" "" "EXIT"
}
# 信号（シグナル）をキャッチして cleanup 関数を実行する
# INT: Ctrl+C
# TERM: kill, pkill (デフォルト)
# HUP: ターミナルが閉じられたとき
# スクリプトが「いかなる理由」で終了するときも、必ず cleanup を実行する
trap cleanup EXIT
# シグナル（Ctrl+Cやkill）を受け取ったときは、明示的に exit を呼ぶことで
# 上記の EXIT トラップへと流し込む
trap 'exit 1' INT TERM HUP

case "${mode}" in
	GPU)
		${ffmpeg_cmd} \
			-vaapi_device /dev/dri/renderD128 \
			-i "${inputMp4}" \
			-r 30 \
			-vf "format=nv12,hwupload" \
			-c:v hevc_vaapi \
			-b:v 1.8M \
			-maxrate 2.5M \
			-bufsize 5M \
			-c:a copy \
			"${outputMp4}"
	    # ffmpeg \
		# 	-vaapi_device /dev/dri/renderD128 \
		# 	-i "${inputMp4}" \
		#     -r 30 \
		#     -vf "format=nv12,hwupload" \
		#     -c:v hevc_vaapi \
		#     -qp 24 \
		#     -c:a copy \
		#     "${outputMp4}"
	;;
	animeCpu)
		echo "inputMp4 ${inputMp4}"
		${ffmpeg_cmd} \
		    -i "${inputMp4}" \
		    -c:v libx265 \
		    -preset medium \
		    -crf 25 \
		    -pix_fmt yuv420p10le \
		    -tune animation \
		    -x265-params keyint=360:min-keyint=1:bframes=6:aq-mode=3 \
		    -c:a copy \
		    "${outputMp4}"

		# ${ffmpeg_cmd} \
		#     -i "${inputMp4}" \
		#     -c:v libx265 \
		#     -preset medium \
		#     -crf 23 \
		#     -pix_fmt yuv420p10le \
		#     -tune animation \
		#     -x265-params keyint=360:min-keyint=1:bframes=6:aq-mode=3 \
		#     -c:a copy \
		#     "${outputMp4}"

		# ${ffmpeg_cmd} \
		#     -i "${inputMp4}" \
		#     -r 30 \
		#     -fps_mode cfr \
		#     -c:v libx265 \
		#     -preset slow \
		#     -crf 23 \
		#     -pix_fmt yuv420p10le \
		#     -tune animation \
		#     -c:a copy \
		#     "${outputMp4}"
    # ffmpeg \
	# 		-i "${inputMp4}" \
	# 	    -r 30 \
	# 	    -c:v libx265 \
	# 	    -preset slow \
	# 	    -crf 26 \
	# 	    -tune animation \
	# 	    -c:a copy \
	# 	    "${outputMp4}"
	    ;;
	CPU)
		${ffmpeg_cmd} \
		    -i "${inputMp4}" \
		    -threads 2 \
		    -vf "scale=trunc(iw/2)*2:trunc(ih/2)*2" \
		    -c:v libx265 \
		    -preset medium \
		    -crf 24 \
		    -x265-params qcomp=0.70:pools=2 \
		    -c:a copy \
		    "${outputMp4}"
		# ${ffmpeg_cmd} \
		#     -i "${inputMp4}" \
		#     -vf "scale=trunc(iw/2)*2:trunc(ih/2)*2" \
		#     -c:v libx265 \
		#     -preset medium \
		#     -crf 24 \
		#     -x265-params qcomp=0.70 \
		#     -c:a copy \
		#     "${outputMp4}"
	;;
esac

trap - EXIT HUP INT TERM
# サイズ比較の例 (Bash)
readonly size_in=$(stat -c%s "${inputMp4}")
readonly size_out=$(stat -c%s "${outputMp4}")

if [ "$size_out" -ge "$size_in" ]; then
    echo "サイズが増加したため、元のファイルを維持します。" \
    | aku iro "color:red"
    rm -f "${outputMp4}"
    write_log \
		"${inputMp4}" \
		"${inputMp4}" \
		"RENAME"
    mv "${inputMp4}" "${outputMp4}"
	exit 0
fi

echo "mv ${inputMp4}" \
| aku iro
mkdir -p "${ACHIVE_DIR_PATH}"
mv \
	"${inputMp4}" \
	"${mvMp4path}"
write_log \
	"${mvMp4path}" \
	"${outputMp4}" \
	"END"

exit 0
