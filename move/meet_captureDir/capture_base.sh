#!/bin/bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=f1_capture.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script


    
# --- 設定項目 ---
readonly PARENT_DIR_PATH=$(dirname "${0}")
readonly CAPTURE_SHELL_DIR_PATH="${PARENT_DIR_PATH}/capture"
readonly CAPTURE_BASE_SHELL_PATH="${CAPTURE_SHELL_DIR_PATH}/capture_base.sh"
readonly CAPTURE_TMP_DIR_PATH="${CAPTURE_SHELL_DIR_PATH}/tmp"
readonly SAVE_DIR="CAPTURE_SAVE_DIR_PATH"
# "/home/haumi/デスクトップ/share/haumi-gp/erma-haumi/Public/娯楽/move/fujinext"
readonly FILE_NAME="CAPTURE_FILE_NAME_$(date +%Y%m%d_%H%M%S).mp4"
readonly DURATION="CAPTURE_DURATION"
# "01:00:00"
case "$(echo "${DURATION}" | grep -E "^[0-9][0-9]:[0-9][0-9]:[0-9][0-9]$")" in
    "") echo "DURATION is not correct :${DURATION}"
        exit 1
    ;;
esac
readonly RESOLUTION="$(xrandr | grep '*' | awk '{print $1}')"
# "1920x1080"
# ----------------
# 1. デフォルトの出力先(Sink)を取得
readonly DEFAULT_SINK=$(pactl get-default-sink)

# 2. その出力先の「モニター」名を音声入力として指定
# PipeWire環境でもPulseAudio環境でも動作する指定方法
readonly AUDIO_INPUT="${DEFAULT_SINK}.monitor"

# Firefoxをバックグラウンドで起動（もし既に開いているならこの行は不要）
# firefox &
# sleep 5 # 起動待ち

write_log(){
    local inputMp4_arg="${1}"
    local state="${2}"
    local duration="${3:-}"
    local date="$(date '+%Y-%m-%d_%H:%M:%S')"
    local finish_date="-"
    if [ -n "${duration}" ];then
        local seconds=$(echo "$duration" | awk -F: '{print $1*3600 + $2*60 + $3}')
        finish_date="$(date -d "now + ${seconds} seconds" '+%H:%M:%S')"
    fi
    local machin_name="$(hostnamectl hostname)"
    local ctrl_dir_path="${HOME}/デスクトップ/bigshare/娯楽/move/ctrl"
    mkdir -p "${ctrl_dir_path}"
    local capture_log_path="${ctrl_dir_path}/capture_log.txt"
    echo -e "${date}\t${state}\t${machin_name}\t${finish_date}\t${inputMp4_arg}" \
        >> "${capture_log_path}"
}
readonly OUTPUT_MP4_PATH="$SAVE_DIR/$FILE_NAME"
write_log \
    "${OUTPUT_MP4_PATH}" \
    START \
    "${DURATION}"

cleanup() {
    echo -e "\n[INFO] 割り込み信号を検知しました。"
    write_log \
        "${OUTPUT_MP4_PATH}" \
        "EXIT"

}
trap cleanup EXIT
# シグナル（Ctrl+Cやkill）を受け取ったときは、明示的に exit を呼ぶことで
# 上記の EXIT トラップへと流し込む
trap 'exit 1' INT TERM HUP

# ffmpeg 実行
# -f x11grab: 画面キャプチャ
# -f pulse -i default: システム音声をキャプチャ
readonly WEBCAM_MIC="$(\
    pactl list short sources \
    | awk '($2 ~ "_WEBCAM_"){print $2}'\
)"

ffmpeg \
 -thread_queue_size "1024" \
 -f "x11grab" \
 -r "25" \
 -video_size "${RESOLUTION}" \
 -i ":0.0" \
 -thread_queue_size "1024" \
 -f "pulse" \
 -i "${AUDIO_INPUT}" \
 -thread_queue_size "1024" \
 -f "pulse" \
 -i "${WEBCAM_MIC}" \
 -filter_complex "[1:a][2:a]amix=inputs=2:duration=longest:dropout_transition=0[aout]" \
 -map "0:v" \
 -map "[aout]" \
 -t "${DURATION}" \
 -c:v "libx264" \
 -preset "ultrafast" \
 -crf "25" \
 -c:a "aac" \
 -b:a "128k" \
"$SAVE_DIR/$FILE_NAME"

# ffmpeg \
#     -thread_queue_size 1024 \
#     -f x11grab \
#     -r 25 \
#     -video_size "$RESOLUTION" \
#     -i :0.0 \
#     -thread_queue_size 1024 \
#     -f pulse \
#     -i "${AUDIO_INPUT}" \
#     -t "$DURATION" \
#     -c:v libx264 \
#     -preset ultrafast \
#     -crf 25 \
#     -b:a 128k \
#     "$SAVE_DIR/$FILE_NAME"

trap - EXIT
write_log \
    "${OUTPUT_MP4_PATH}" \
    END
exit 0
