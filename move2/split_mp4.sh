#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
setVariableTypes="mode:CB=GPU!CPU!animeCpu"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=split_mp4.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
inputMp4=/mnt/bigvol/bigshare/娯楽/move/tokusatu/ウルトラセブン/ウルトラセブン1999最終章6部作_01sp1t_today_503500_20260704174813_20260704_174813.mp4
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


set -ue

# 指定の定数はそのまま維持
readonly ACHIVE_DIR_PATH="/mnt/bigvol/bigshare/娯楽/move/achive"
readonly COMPRESS_EXTEND="_pressss.mp4"
readonly SPLIT_MARK="sp1t"
readonly THRESHOLD=10800
e=""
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
if [ -n "$(echo "${inputMp4}" | grep -E "_[0-9]{2}${SPLIT_MARK}_")" ];then
	echo "already split inputMp4: ${inputMp4}" \
	| aku iro "color:blue"
	exit 0
fi
if [ -n "$(echo "${inputMp4}" | grep -E "${COMPRESS_EXTEND}$")" ];then
	echo "already exist inputMp4: ${inputMp4}" \
	| aku iro "color:blue"
	exit 0
fi
mode=CPU
readonly second_arg="${2:-}"
case "${second_arg}" in
	"");;
	*)
		mode="${second_arg}"
		;;
esac


# -----------------------------------------------------------------------------
# 関数名: check_and_prepare_compress
# -----------------------------------------------------------------------------

# check_and_prepare_compress() {

#     # 2. 既に圧縮済みの拡張子が含まれているかチェック
#     if [ -n "$(echo "${inputMp4}" | grep -E "${COMPRESS_EXTEND}$")" ]; then
#         echo "already exist inputMp4: ${inputMp4}" | aku iro "color:blue"
#         exit 0
#     fi

#     # 内部判定関数 A: 録画ビデオ判定
#     is_vaapi_recorded_video() {
#         local target_file="$1"
#         local v_codec a_codec v_level
#         v_codec=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$target_file")
#         a_codec=$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$target_file")
#         v_level=$(ffprobe -v error -select_streams v:0 -show_entries stream=level -of default=noprint_wrappers=1:nokey=1 "$target_file")

#         echo "# ${FUNCNAME[0]}"
#         echo "v_codec: ${v_codec}"
#         echo "a_codec: ${a_codec}"
#         echo "v_level: ${v_level}"
#         if [ "$v_codec" = "h264" ] && [ "$a_codec" = "aac" ] && [ "$v_level" = "40" ]; then
#             return 1
#         fi
#         return 0
#     }

#     # 内部判定関数 B: i965 VAAPIビデオ判定
#     is_i965_vaapi_video() {
#         local target_file="$1"
#         [ ! -s "$target_file" ] && return 1
#         local v_codec a_codec v_profile a_bitrate
#         v_codec=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$target_file")
#         a_codec=$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$target_file")
#         v_profile=$(ffprobe -v error -select_streams v:0 -show_entries stream=profile -of default=noprint_wrappers=1:nokey=1 "$target_file")
#         a_bitrate=$(ffprobe -v error -select_streams a:0 -show_entries stream=bit_rate -of default=noprint_wrappers=1:nokey=1 "$target_file" 2>/dev/null)

#         echo "# ${FUNCNAME[0]}"
#         echo "v_codec: ${v_codec}"
#         echo "a_codec: ${a_codec}"
#         echo "v_profile: ${v_profile}"
#         echo "a_bitrate: ${a_bitrate}"
#         if [ "$v_codec" = "h264" ] && [ "$a_codec" = "aac" ]; then
#             if [ -n "$a_bitrate" ] && [ "$a_bitrate" -ge 120000 ] && [ "$a_bitrate" -le 135000 ]; then
#                 if [ "$v_profile" = "Main" ] || [ "$v_profile" = "High" ] || [ "$v_profile" = "Constrained Baseline" ]; then
#                     return 1
#                 fi
#             fi
#         fi
#         return 0
#     }

#     # 3. モード・動画エンコード特性によるスキップ判定
#     case "${mode}" in
#         animeCpu);;
#         *)
#             if is_vaapi_recorded_video "${inputMp4}" \
#                     && is_i965_vaapi_video "${inputMp4}"; then
#                 echo "[${mode}] no require compress: ${inputMp4}" | aku iro "color:blue"
#                 exit 0
#             fi
#             ;;
#     esac

# }
# 4. ディレクトリ作成およびアーカイブ重複チェック
readonly outputMp4DirPath="$(dirname "${inputMp4}")"
mkdir -p "${outputMp4DirPath}"
readonly inputMp4Name="$(basename "${inputMp4}")"
readonly mvMp4path="${ACHIVE_DIR_PATH}/${inputMp4Name}"
if [ -f "${mvMp4path}" ]; then
    echo "already compress inputMp4 ${inputMp4}" | aku iro "color:blue"
    exit 0
fi

# 5. 出力ファイル名の定義と書き込み中（競合）チェック
readonly outputMp4Name="${inputMp4Name%.mp4}${COMPRESS_EXTEND}"
readonly outputMp4="${outputMp4DirPath}/${outputMp4Name}"

detect_compressing(){
    local output_mp4_path_arg="${1}"
    local prev_size="$(stat -c %s "${output_mp4_path_arg}" 2>/dev/null || echo 0)"
    sleep 20 | pv
    local cur_size="$(stat -c %s "${output_mp4_path_arg}" 2>/dev/null || echo 0)"
    case "${cur_size}" in
        "${prev_size}") return 1 ;;
    esac
    return 0
}

if [ -f "${outputMp4}" ]; then
    if detect_compressing "${outputMp4}"; then
        echo "this mp4 compressing: ${outputMp4}" | aku iro "color:blue"
        exit 0
    else
        e=$?
    fi
    rm -rf "${outputMp4}"
fi

# check_and_prepare_compress

exit_4hour_bellow(){
    local inputMp4_arg="${1}"
    local duration=$(\
        ffprobe \
        -v error \
        -show_entries format=duration \
        -of default=noprint_wrappers=1:nokey=1 \
        "$inputMp4_arg" \
        | cut -d. -f1\
    )

    # 4時間未満なら、このファイルは処理せずに次のファイルへ
    if [ "$duration" -lt "$THRESHOLD" ]; then
        echo "【スキップ】$inputMp4_arg は3時間未満です (${duration}秒)" \
        | aku iro "color:blue"
        exit 0
    fi
}
exit_4hour_bellow \
    "${inputMp4}"


readonly prefix_splitOutputMp4Name=${inputMp4Name%%_0000_*}
readonly suffix_splitOutputMp4Name=${inputMp4Name#*_0000_}
readonly splitOutputPutMp4Name="${prefix_splitOutputMp4Name}_%02d${SPLIT_MARK}_${suffix_splitOutputMp4Name}"
cd "${outputMp4DirPath}"
readonly grep_splitOutputPutMp4Name="${prefix_splitOutputMp4Name}_[0-9]{2}${SPLIT_MARK}_${suffix_splitOutputMp4Name}$"

if find "${outputMp4DirPath}" \
	-mindepth 1 \
	-maxdepth 1 \
	-type f \
	-name '*.mp4' \
| grep -qE "${grep_splitOutputPutMp4Name}" ;then
	echo "doubt compressed: ${inputMp4}" \
	| aku iro "color:red,bold"
	exit 0
fi
readonly splitOutputPutMp4Path="${outputMp4DirPath}/${splitOutputPutMp4Name}"

echo "## spilt...: ${inputMp4}" \
| aku iro

readonly ffmpeg_cmd="${HOME}/d_pkg/ryzen_ffmpeg/bin/ffmpeg"

# 他のエンコーダーとの競合を防ぐ（念のため）
export LD_LIBRARY_PATH="/home/haumi/d_pkg/ryzen_ffmpeg/ffmpeg_build/lib:${LD_LIBRARY_PATH:-}"

export AMD_DEBUG=nonoct
export LIBVA_DRIVER_NAME=radeonsi

# 今回ビルドした ./bin/ffmpeg を直接指定

${ffmpeg_cmd} \
    -init_hw_device vaapi=amd_gpu:/dev/dri/renderD128 \
    -i "${inputMp4}" \
    -f segment \
    -segment_time ${THRESHOLD} \
    -segment_start_number 1 \
    -reset_timestamps 1 \
    -filter_hw_device amd_gpu \
    -vf "format=nv12,hwupload" \
    -c:v h264_vaapi \
    -rc_mode CQP \
    -global_quality 20 \
    -c:a copy \
    "${splitOutputPutMp4Path}"


# -----------------------------------------------------------------------------
# 分割結果の安全性チェック（ffprobe による破損検出）
# -----------------------------------------------------------------------------

split_files_list=$(\
    find "${outputMp4DirPath}" \
    -mindepth 1 \
    -maxdepth 1 \
    -type f \
    -name '*.mp4' \
    | grep -E "${grep_splitOutputPutMp4Name}" \
    || true)

if [ -z "${split_files_list}" ]; then
    echo "エラー: 分割ファイルが1つも生成されませんでした。元ファイルは保持します。" \
    | aku iro "color:red,bold"
    exit 1
fi

# 2. 生成されたすべての分割ファイルに対して破損チェックを実行
while IFS= read -r file; do
    [ -z "${file}" ] && continue

    # 0バイトチェック
    if [ ! -s "${file}" ]; then
        echo "エラー: 空のファイルが見つかりました (${file})。元ファイルは保持します。" \
        | aku iro "color:red,bold"
        exit 1
    fi

    # ffprobe でストリームとコンテナの破損・デコードエラーを走査
# -------------------------------------------------------------------------
    # 検証: 1. ヘッダー破損 2. 音声の有無 3. 映像と音声の長さズレ（音消え・音ズレ）
    # -------------------------------------------------------------------------
    echo "検証中: ${file}" | aku iro

    # ① 基本構造チェック（ヘッダー/再生時間が正常に取得できるか）
    if ! ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "${file}" >/dev/null 2>&1; then
        echo "エラー: ファイル構造が破損しています (${file})。" | aku iro "color:red,bold"
        exit 1
    fi

# ② ストリーム長比較による「音消え・音ズレ」チェック
    v_duration=$(ffprobe -v error -select_streams v:0 -show_entries stream=duration -of default=noprint_wrappers=1:nokey=1 "${file}" 2>/dev/null || echo 0)
    a_duration=$(ffprobe -v error -select_streams a:0 -show_entries stream=duration -of default=noprint_wrappers=1:nokey=1 "${file}" 2>/dev/null || echo 0)

    # 音声ストリームの存在・長さチェック (awk で 0 以下の数値判定を完結)
    is_a_zero=$(awk -v a="${a_duration}" 'BEGIN { print (a == "" || a <= 0) ? 1 : 0 }')
    if [ "${is_a_zero}" -eq 1 ]; then
        echo "エラー: 音声ストリームが見つからないか、長さが0です (${file})。" | aku iro "color:red,bold"
        exit 1
    fi

    # 映像と音声の長さの差分を計算（絶対値）
    diff=$(awk -v v="${v_duration}" -v a="${a_duration}" 'BEGIN { d = v - a; print (d < 0) ? -d : d }')

    # 差が 0.5 秒以上あれば「途中で音が切れている / 音ズレ」とみなしてエラーにする
    # （-c:a copy のキーフレーム位置ズレによるコンマ数秒の誤差は許容）
    is_ng=$(awk -v d="${diff}" 'BEGIN { print (d > 0.5) ? 1 : 0 }')
    if [ "${is_ng}" -eq 1 ]; then
        echo "エラー: 映像と音声の長さにズレ（${diff}秒）があります。音が途中で消えている可能性があります (${file})。" | aku iro "color:red,bold"
        echo "  - 映像長: ${v_duration}秒 / 音声長: ${a_duration}秒" | aku iro "color:yellow"
        exit 1
    fi
done < <(printf '%s\n' "${split_files_list}")

echo "すべての分割ファイルの正常性を確認しました。" | aku iro "color:green"

rm -f "${inputMp4}"

exit 0
# --- 退避・削除処理 ---
# readonly BEFORE_DIR_PATH="/mnt/bigvol/bigshare/娯楽/move/before"
# mkdir -p "${BEFORE_DIR_PATH}"
# readonly mv_mp4_path="${BEFORE_DIR_PATH}/$(basename "${inputMp4}")"

# sleep 1
# mv "${inputMp4}" "${mv_mp4_path}"
# # rm -f "${inputMp4}" # 完全削除にしたい場合はこちらを有効化


# readonly BEFORE_DIR_PATH="/mnt/bigvol/bigshare/娯楽/move/before"
# mkdir -p "${BEFORE_DIR_PATH}"
# readonly mv_mp4_path="${BEFORE_DIR_PATH}/$(basename "${inputMp4}")"
# sleep 1
# mv \
# 	"${inputMp4}" \
# 	"${mv_mp4_path}"
