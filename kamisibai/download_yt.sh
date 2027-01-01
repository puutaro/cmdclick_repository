#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="ON_LIMIT:CB=ON!OFF"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=download_yt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
URL=https://www.youtube.com/watch?v=7nz2YXnyfnQ
OUTPUT_DIR=/home/xbabu/デスクトップ/bigshare/娯楽/move/move2image/kamisibai/src
ON_LIMIT=OFF
MAX_TIME=05:00
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -euo pipefail


readonly first_arg="${1:-}"
case "${first_arg}" in
  "");;
  *)
    URL="${first_arg}"
    ;;
esac
if [ -z "${URL}" ];then
  echo "not found: ${URL}"
  exit 1
fi
readonly second_arg="${2:-}"
case "${second_arg}" in
  "");;
  *)
    OUTPUT_DIR="${second_arg}"
    ;;
esac
if [ -z "${OUTPUT_DIR}" ];then
  echo "not found: ${OUTPUT_DIR}"
  exit 1
fi
mkdir -p "${OUTPUT_DIR}"
section_args=()
if [ "${ON_LIMIT}" = ON ] \
  && [ -n "${MAX_TIME:-}" ]; then
  section_args+=(--download-sections "*00:00-${MAX_TIME}")
  # 必要に応じて有効化:
  # section_args+=(--force-keyframes-at-cuts)
fi

source "${HOME}/venv/bin/activate"
# yt-dlp と ffmpeg の存在確認
if ! command -v yt-dlp >/dev/null 2>&1; then
  echo "エラー: yt-dlp が見つかりません。インストールしてください。" >&2
  exit 1
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "エラー: ffmpeg が見つかりません（高画質動画の結合に必要です）。" >&2
  exit 1
fi

# 保存先ディレクトリを作成
mkdir -p "$OUTPUT_DIR"

echo "ダウンロード開始: $URL"
echo "保存先: $OUTPUT_DIR"

# 最高画質（MP4優先）＋最高音質をダウンロードし、MP4に統合
max_retries=3
retry_count=0
sleep_sec=3

until yt-dlp \
  "${section_args[@]}" \
  -f "bv*[vcodec^=avc1][ext=mp4]+ba[ext=m4a]/bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/b" \
  --merge-output-format mp4 \
  --trim-filenames 220 \
  -P "$OUTPUT_DIR" \
  -o "%(title)s.%(ext)s" \
  "$URL"
do
  retry_count=$((retry_count + 1))
  if [ "$retry_count" -ge "$max_retries" ]; then
    echo "エラー: ${max_retries} 回試行しましたがダウンロードに失敗しました。" >&2
    exit 1
  fi
  echo "ダウンロードに失敗しました。${sleep_sec}秒後に再試行します（${retry_count}/${max_retries}）..." >&2
  sleep "$sleep_sec"
done
# yt-dlp \
#   -f "bv*[vcodec^=avc1][ext=mp4]+ba[ext=m4a]/bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/b" \
#   --merge-output-format mp4 \
#   -P "$OUTPUT_DIR" \
#   -o "%(title)s.%(ext)s" \
#   "$URL"

# yt-dlp \
#   -f "bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]/bv*+ba/b" \
#   --merge-output-format mp4 \
#   --embed-thumbnail \
#   --add-metadata \
#   -P "$OUTPUT_DIR" \
#   -o "%(title)s.%(ext)s" \
#   "$URL"
  # -o "%(title)s [%(id)s].%(ext)s" \

echo "完了しました。"
